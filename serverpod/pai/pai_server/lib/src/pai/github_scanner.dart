import 'dart:convert';
import 'dart:io';

import '../generated/protocol.dart';

class GitHubApiResponse {
  final int statusCode;
  final dynamic body;

  const GitHubApiResponse(this.statusCode, this.body);
}

/// Abstract REST client so GitHub scanning logic is cleanly unit-testable.
abstract class GitHubApiClient {
  Future<GitHubApiResponse> getJson(String path, {String? token});
  Future<GitHubApiResponse> postJson(
    String path,
    Map<String, dynamic> payload, {
    String? token,
  });
}

class HttpGitHubApiClient implements GitHubApiClient {
  final HttpClient _http = HttpClient()..connectionTimeout = const Duration(seconds: 10);

  @override
  Future<GitHubApiResponse> getJson(String path, {String? token}) async {
    return _send('GET', path, token: token);
  }

  @override
  Future<GitHubApiResponse> postJson(
    String path,
    Map<String, dynamic> payload, {
    String? token,
  }) async {
    return _send('POST', path, token: token, payload: payload);
  }

  Future<GitHubApiResponse> _send(
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? payload,
  }) async {
    final uri = Uri.parse('https://api.github.com$path');
    final req = await _http.openUrl(method, uri);
    req.headers.set(HttpHeaders.userAgentHeader, 'PAI-ASSISTANT-Serverpod/2.0');
    req.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
    req.headers.set('X-GitHub-Api-Version', '2022-11-28');
    if (token != null && token.trim().isNotEmpty) {
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer ${token.trim()}');
    }
    if (payload != null) {
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(payload));
    }
    final res = await req.close().timeout(const Duration(seconds: 12));
    final text = await utf8.decodeStream(res);
    dynamic parsed;
    if (text.isNotEmpty) {
      try {
        parsed = jsonDecode(text);
      } catch (_) {
        parsed = text;
      }
    }
    return GitHubApiResponse(res.statusCode, parsed);
  }
}

class GitHubScanBundle {
  final PaiGitHubConnection connection;
  final List<PaiGitHubRepo> repos;
  final List<PaiSecurityAlert> securityAlerts;
  final List<PaiApprovalItem> proposedApprovals;

  const GitHubScanBundle({
    required this.connection,
    required this.repos,
    required this.securityAlerts,
    required this.proposedApprovals,
  });
}

bool isSensitiveRepoFile(String fileName) {
  final lower = fileName.trim().toLowerCase();
  if (lower.endsWith('.example') ||
      lower.endsWith('.sample') ||
      lower.endsWith('.template')) {
    return false;
  }
  const exactSensitive = {
    '.env',
    '.env.local',
    '.env.production',
    '.env.development',
    'passwords.yaml',
    'id_rsa',
    'id_ed25519',
    'vault.key',
    'firebase_service_account_key.json',
    'google_client_secret.json',
  };
  if (exactSensitive.contains(lower)) return true;
  if (lower.endsWith('.pem') || lower.endsWith('.p12') || lower.endsWith('.pfx')) {
    return true;
  }
  if (lower.contains('service_account') && lower.endsWith('.json')) {
    return true;
  }
  return false;
}

String maskGitHubToken(String? token) {
  final trimmed = token?.trim() ?? '';
  if (trimmed.isEmpty) return 'public-only';
  if (trimmed.length <= 8) return '****';
  return '${trimmed.substring(0, 4)}...${trimmed.substring(trimmed.length - 4)}';
}

Future<GitHubScanBundle> scanGitHubWorkspace({
  required GitHubApiClient client,
  required String organizationId,
  required String usernameInput,
  String? personalAccessToken,
  int maxDeepScanRepos = 12,
}) async {
  final token = (personalAccessToken ?? '').trim();
  final hasToken = token.isNotEmpty;
  var resolvedUser = usernameInput.trim();

  if (resolvedUser.isEmpty && !hasToken) {
    throw Exception('Provide a GitHub username or a Personal Access Token.');
  }
  if (resolvedUser.isNotEmpty &&
      !RegExp(r'^[A-Za-z0-9-]{1,39}$').hasMatch(resolvedUser)) {
    throw Exception('Invalid GitHub username format.');
  }

  if (hasToken) {
    final meRes = await client.getJson('/user', token: token);
    if (meRes.statusCode == 401) {
      throw Exception('GitHub Personal Access Token was rejected (401 Unauthorized).');
    }
    if (meRes.statusCode == 200 && meRes.body is Map) {
      final login = (meRes.body as Map)['login'] as String?;
      if (resolvedUser.isEmpty && login != null && login.isNotEmpty) {
        resolvedUser = login;
      }
    }
  }

  final reposPath = hasToken
      ? '/user/repos?per_page=30&sort=updated&affiliation=owner,collaborator'
      : '/users/$resolvedUser/repos?per_page=30&sort=updated';
  final reposRes = await client.getJson(reposPath, token: hasToken ? token : null);
  if (reposRes.statusCode == 404) {
    throw Exception('GitHub user "$resolvedUser" not found.');
  }
  if (reposRes.statusCode != 200 || reposRes.body is! List) {
    final msg = (reposRes.body is Map)
        ? ((reposRes.body as Map)['message'] ?? 'HTTP ${reposRes.statusCode}')
        : 'HTTP ${reposRes.statusCode}';
    throw Exception('GitHub API error listing repositories: $msg');
  }

  final rawRepos = (reposRes.body as List).whereType<Map<String, dynamic>>().toList();
  final nowIso = DateTime.now().toUtc().toIso8601String();

  final scannedRepos = <PaiGitHubRepo>[];
  final securityAlerts = <PaiSecurityAlert>[];
  final proposals = <PaiApprovalItem>[];

  var publicCount = 0;
  var privateCount = 0;
  var totalOpenIssues = 0;
  var totalOpenPrs = 0;
  var failingCiCount = 0;

  // Deep scan up to maxDeepScanRepos cleanly in batches of 4 to stay fast.
  final deepTargets = rawRepos.take(maxDeepScanRepos).toList();
  final deepResults = <PaiGitHubRepo>[];

  for (var i = 0; i < deepTargets.length; i += 4) {
    final chunk = deepTargets.skip(i).take(4).toList();
    final batch = await Future.wait(
      chunk.map((repo) => _inspectSingleRepo(
            client: client,
            organizationId: organizationId,
            repo: repo,
            token: hasToken ? token : null,
            nowIso: nowIso,
            alertsOut: securityAlerts,
            proposalsOut: proposals,
          )),
    );
    deepResults.addAll(batch);
  }
  scannedRepos.addAll(deepResults);

  for (final r in rawRepos.skip(maxDeepScanRepos)) {
    final isPriv = r['private'] == true;
    scannedRepos.add(
      PaiGitHubRepo(
        organizationId: organizationId,
        fullName: (r['full_name'] as String?) ?? '',
        name: (r['name'] as String?) ?? '',
        isPrivate: isPriv,
        defaultBranch: (r['default_branch'] as String?) ?? 'main',
        primaryLanguage: (r['language'] as String?) ?? 'Unknown',
        starsCount: (r['stargazers_count'] as num?)?.toInt() ?? 0,
        openIssuesCount: (r['open_issues_count'] as num?)?.toInt() ?? 0,
        openPrsCount: 0,
        latestCommitSha: '',
        latestCommitMessage: 'Metadata synced (beyond deep-scan batch of $maxDeepScanRepos)',
        latestCommitAtIso: (r['pushed_at'] as String?) ?? nowIso,
        latestCiStatus: 'NONE',
        branchProtected: false,
        hasSecurityPolicy: false,
        dependabotOpenCount: 0,
        secretAlertCount: 0,
        exposedSensitiveFiles: '',
        securityScore: 100,
        securitySummary: 'Not deep-scanned (metadata only).',
        htmlUrl: (r['html_url'] as String?) ?? '',
        pushedAtIso: (r['pushed_at'] as String?) ?? nowIso,
      ),
    );
  }

  for (final repo in scannedRepos) {
    if (repo.isPrivate) {
      privateCount++;
    } else {
      publicCount++;
    }
    totalOpenIssues += repo.openIssuesCount;
    totalOpenPrs += repo.openPrsCount;
    if (repo.latestCiStatus == 'FAILURE') failingCiCount++;
  }

  final conn = PaiGitHubConnection(
    organizationId: organizationId,
    githubUsername: resolvedUser,
    hasToken: hasToken,
    tokenPreview: maskGitHubToken(token),
    repoCount: scannedRepos.length,
    publicRepoCount: publicCount,
    privateRepoCount: privateCount,
    totalOpenIssues: totalOpenIssues,
    totalOpenPrs: totalOpenPrs,
    failingCiCount: failingCiCount,
    securityFindingsCount: securityAlerts.length,
    lastSyncedAtIso: nowIso,
  );

  return GitHubScanBundle(
    connection: conn,
    repos: scannedRepos,
    securityAlerts: securityAlerts,
    proposedApprovals: proposals.take(5).toList(),
  );
}

Future<PaiGitHubRepo> _inspectSingleRepo({
  required GitHubApiClient client,
  required String organizationId,
  required Map<String, dynamic> repo,
  required String? token,
  required String nowIso,
  required List<PaiSecurityAlert> alertsOut,
  required List<PaiApprovalItem> proposalsOut,
}) async {
  final fullName = (repo['full_name'] as String?) ?? '';
  final name = (repo['name'] as String?) ?? fullName;
  final isPrivate = repo['private'] == true;
  final defaultBranch = (repo['default_branch'] as String?) ?? 'main';
  final primaryLanguage = (repo['language'] as String?) ?? 'Unknown';
  final starsCount = (repo['stargazers_count'] as num?)?.toInt() ?? 0;
  final openIssuesAndPrs = (repo['open_issues_count'] as num?)?.toInt() ?? 0;
  final htmlUrl = (repo['html_url'] as String?) ?? '';
  final pushedAtIso = (repo['pushed_at'] as String?) ?? nowIso;

  final commitsFut = client.getJson('/repos/$fullName/commits?per_page=1', token: token);
  final pullsFut = client.getJson('/repos/$fullName/pulls?state=open&per_page=10', token: token);
  final runsFut = client.getJson('/repos/$fullName/actions/runs?per_page=1', token: token);
  final contentsFut = client.getJson('/repos/$fullName/contents/', token: token);
  final branchFut = client.getJson('/repos/$fullName/branches/$defaultBranch', token: token);
  final dependabotFut = token != null
      ? client.getJson('/repos/$fullName/dependabot/alerts?state=open&per_page=10', token: token)
      : Future.value(const GitHubApiResponse(404, null));
  final secretScanFut = token != null
      ? client.getJson('/repos/$fullName/secret-scanning/alerts?state=open&per_page=10', token: token)
      : Future.value(const GitHubApiResponse(404, null));

  final results = await Future.wait([
    commitsFut,
    pullsFut,
    runsFut,
    contentsFut,
    branchFut,
    dependabotFut,
    secretScanFut,
  ]);

  final commitsRes = results[0];
  final pullsRes = results[1];
  final runsRes = results[2];
  final contentsRes = results[3];
  final branchRes = results[4];
  final depRes = results[5];
  final secRes = results[6];

  var commitSha = '';
  var commitMsg = 'No commits found';
  var commitAt = pushedAtIso;
  if (commitsRes.statusCode == 200 && commitsRes.body is List && (commitsRes.body as List).isNotEmpty) {
    final c = (commitsRes.body as List).first as Map<String, dynamic>;
    commitSha = ((c['sha'] as String?) ?? '').padRight(7).substring(0, 7).trim();
    final commitObj = (c['commit'] as Map<String, dynamic>?) ?? {};
    final rawMsg = (commitObj['message'] as String?) ?? '';
    commitMsg = rawMsg.split('\n').first.trim();
    final author = commitObj['author'] as Map<String, dynamic>?;
    commitAt = (author?['date'] as String?) ?? pushedAtIso;
  }

  final openPrsCount = (pullsRes.statusCode == 200 && pullsRes.body is List)
      ? (pullsRes.body as List).length
      : 0;
  final openIssuesCount = (openIssuesAndPrs - openPrsCount) < 0
      ? openIssuesAndPrs
      : (openIssuesAndPrs - openPrsCount);

  var ciStatus = 'NONE';
  if (runsRes.statusCode == 200 && runsRes.body is Map) {
    final runs = (runsRes.body as Map)['workflow_runs'];
    if (runs is List && runs.isNotEmpty) {
      final latest = runs.first as Map<String, dynamic>;
      final conclusion = ((latest['conclusion'] as String?) ?? '').toUpperCase();
      final status = ((latest['status'] as String?) ?? '').toUpperCase();
      if (conclusion == 'SUCCESS') {
        ciStatus = 'SUCCESS';
      } else if (conclusion == 'FAILURE' || conclusion == 'TIMED_OUT') {
        ciStatus = 'FAILURE';
      } else if (status == 'IN_PROGRESS' || status == 'QUEUED') {
        ciStatus = 'IN_PROGRESS';
      }
    }
  }

  var hasSecurityPolicy = false;
  final sensitiveFiles = <String>[];
  if (contentsRes.statusCode == 200 && contentsRes.body is List) {
    for (final entry in (contentsRes.body as List).whereType<Map<String, dynamic>>()) {
      final fname = (entry['name'] as String?) ?? '';
      if (fname.toUpperCase() == 'SECURITY.MD') {
        hasSecurityPolicy = true;
      }
      if (isSensitiveRepoFile(fname)) {
        sensitiveFiles.add(fname);
      }
    }
  }

  var branchProtected = false;
  if (branchRes.statusCode == 200 && branchRes.body is Map) {
    branchProtected = (branchRes.body as Map)['protected'] == true;
  }

  final depCount = (depRes.statusCode == 200 && depRes.body is List)
      ? (depRes.body as List).length
      : 0;
  final secretCount = (secRes.statusCode == 200 && secRes.body is List)
      ? (secRes.body as List).length
      : 0;

  var score = 100;
  final issueTags = <String>[];

  if (sensitiveFiles.isNotEmpty) {
    score -= 35;
    issueTags.add('Exposed files: ${sensitiveFiles.join(', ')}');
    alertsOut.add(
      PaiSecurityAlert(
        externalId: 'GH-SENS-${fullName.replaceAll('/', '_')}',
        organizationId: organizationId,
        eventType: 'SENSITIVE_FILE_EXPOSURE',
        severity: 'CRITICAL',
        summary: '$fullName exposes sensitive root file(s): ${sensitiveFiles.join(', ')}.',
        recommendedRemediation: 'Remove secrets from git history, rotate credentials, and add them to .gitignore.',
        timestampIso: nowIso,
      ),
    );
  }

  if (secretCount > 0) {
    score -= 25;
    issueTags.add('$secretCount secret alert(s)');
    alertsOut.add(
      PaiSecurityAlert(
        externalId: 'GH-SEC-${fullName.replaceAll('/', '_')}',
        organizationId: organizationId,
        eventType: 'GITHUB_SECRET_SCANNING',
        severity: 'CRITICAL',
        summary: '$fullName has $secretCount open GitHub Secret Scanning alert(s).',
        recommendedRemediation: 'Revoke exposed tokens immediately and resolve alerts in GitHub Security.',
        timestampIso: nowIso,
      ),
    );
  }

  if (depCount > 0) {
    score -= 15;
    issueTags.add('$depCount Dependabot alert(s)');
    alertsOut.add(
      PaiSecurityAlert(
        externalId: 'GH-DEP-${fullName.replaceAll('/', '_')}',
        organizationId: organizationId,
        eventType: 'DEPENDABOT_VULNERABILITIES',
        severity: 'HIGH',
        summary: '$fullName has $depCount open Dependabot vulnerability alert(s).',
        recommendedRemediation: 'Review and merge Dependabot dependency security updates.',
        timestampIso: nowIso,
      ),
    );
  }

  if (!branchProtected) {
    score -= 15;
    issueTags.add('Unprotected $defaultBranch');
    alertsOut.add(
      PaiSecurityAlert(
        externalId: 'GH-BR-${fullName.replaceAll('/', '_')}',
        organizationId: organizationId,
        eventType: 'UNPROTECTED_DEFAULT_BRANCH',
        severity: 'MEDIUM',
        summary: '$fullName default branch "$defaultBranch" has no branch protection rules.',
        recommendedRemediation: 'Enable branch protection requiring PR reviews and status checks on $defaultBranch.',
        timestampIso: nowIso,
      ),
    );
  }

  if (ciStatus == 'FAILURE') {
    score -= 10;
    issueTags.add('CI failing');
    alertsOut.add(
      PaiSecurityAlert(
        externalId: 'GH-CI-${fullName.replaceAll('/', '_')}',
        organizationId: organizationId,
        eventType: 'CI_WORKFLOW_FAILURE',
        severity: 'MEDIUM',
        summary: '$fullName latest GitHub Actions workflow run failed.',
        recommendedRemediation: 'Inspect failing workflow logs before merging PRs.',
        timestampIso: nowIso,
      ),
    );
  }

  if (!hasSecurityPolicy) {
    score -= 5;
    issueTags.add('No SECURITY.md');
  }

  if (score < 0) score = 0;

  if (sensitiveFiles.isNotEmpty || depCount > 0 || !branchProtected || ciStatus == 'FAILURE') {
    final topIssue = issueTags.isNotEmpty ? issueTags.join(' • ') : 'Hardening review';
    proposalsOut.add(
      PaiApprovalItem(
        externalId: 'GH-ACT-${fullName.replaceAll('/', '_')}',
        organizationId: organizationId,
        requestingAgent: 'cyber_defense',
        actionType: 'GITHUB_CREATE_SECURITY_ISSUE',
        targetResource: fullName,
        reason: 'Open GitHub security remediation issue on $fullName ($topIssue).',
        riskLevel: (sensitiveFiles.isNotEmpty || secretCount > 0) ? 'HIGH' : 'MEDIUM',
        potentialImpact: 'Creates a tracked GitHub issue on $fullName via authenticated PAT.',
        status: 'PENDING',
        syncedBackToDesktop: false,
        createdAtIso: nowIso,
      ),
    );
  }

  final securitySummary = issueTags.isEmpty
      ? 'Clean baseline: protected $defaultBranch, SECURITY.md present, no detected leaks.'
      : issueTags.join(' • ');

  return PaiGitHubRepo(
    organizationId: organizationId,
    fullName: fullName,
    name: name,
    isPrivate: isPrivate,
    defaultBranch: defaultBranch,
    primaryLanguage: primaryLanguage,
    starsCount: starsCount,
    openIssuesCount: openIssuesCount,
    openPrsCount: openPrsCount,
    latestCommitSha: commitSha,
    latestCommitMessage: commitMsg,
    latestCommitAtIso: commitAt,
    latestCiStatus: ciStatus,
    branchProtected: branchProtected,
    hasSecurityPolicy: hasSecurityPolicy,
    dependabotOpenCount: depCount,
    secretAlertCount: secretCount,
    exposedSensitiveFiles: sensitiveFiles.join(', '),
    securityScore: score,
    securitySummary: securitySummary,
    htmlUrl: htmlUrl,
    pushedAtIso: pushedAtIso,
  );
}
