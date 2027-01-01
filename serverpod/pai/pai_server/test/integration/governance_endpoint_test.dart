import 'dart:convert';
import 'package:pai_server/src/pai/github_endpoint.dart';
import 'package:pai_server/src/pai/github_scanner.dart';
import 'package:test/test.dart';
import 'test_tools/serverpod_test_tools.dart';

class _FakeGitHubApiClient implements GitHubApiClient {
  @override
  Future<GitHubApiResponse> getJson(String path, {String? token}) async {
    if (path == '/user') {
      return const GitHubApiResponse(200, {'login': 'ayushkushwaha020'});
    }
    if (path.startsWith('/user/repos') || path.startsWith('/users/')) {
      return const GitHubApiResponse(200, [
        {
          'full_name': 'ayushkushwaha020/pai-assistant',
          'name': 'pai-assistant',
          'private': false,
          'default_branch': 'main',
          'language': 'Dart',
          'stargazers_count': 12,
          'open_issues_count': 3,
          'html_url': 'https://github.com/ayushkushwaha020/pai-assistant',
          'pushed_at': '2027-01-01T12:00:00Z',
        }
      ]);
    }
    if (path.endsWith('/commits?per_page=1')) {
      return const GitHubApiResponse(200, [
        {
          'sha': 'abcdef123456',
          'commit': {
            'message': 'feat: add live github security audit',
            'author': {'date': '2027-01-01T11:55:00Z'},
          },
        }
      ]);
    }
    if (path.endsWith('/pulls?state=open&per_page=10')) {
      return const GitHubApiResponse(200, [
        {'number': 7, 'title': 'Harden auth'},
      ]);
    }
    if (path.endsWith('/actions/runs?per_page=1')) {
      return const GitHubApiResponse(200, {
        'workflow_runs': [
          {'status': 'completed', 'conclusion': 'failure'}
        ]
      });
    }
    if (path.endsWith('/contents/')) {
      return const GitHubApiResponse(200, [
        {'name': 'README.md'},
        {'name': '.env'},
      ]);
    }
    if (path.contains('/branches/')) {
      return const GitHubApiResponse(200, {'protected': false});
    }
    if (path.contains('/dependabot/alerts')) {
      return const GitHubApiResponse(200, [
        {'number': 1},
      ]);
    }
    if (path.contains('/secret-scanning/alerts')) {
      return const GitHubApiResponse(200, []);
    }
    return const GitHubApiResponse(404, {'message': 'Not Found'});
  }

  @override
  Future<GitHubApiResponse> postJson(
    String path,
    Map<String, dynamic> payload, {
    String? token,
  }) async {
    if (path.endsWith('/issues') && (token ?? '').isNotEmpty) {
      return const GitHubApiResponse(201, {
        'number': 42,
        'html_url': 'https://github.com/ayushkushwaha020/pai-assistant/issues/42',
      });
    }
    return const GitHubApiResponse(403, {'message': 'Forbidden'});
  }
}

void main() {
  withServerpod('Given authenticated PAI Governance, GitHub & Command endpoints',
      (sessionBuilder, endpoints) {
    final userASession = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        'user-a-id',
        {},
      ),
    );
    final userBSession = sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        'user-b-id',
        {},
      ),
    );

    setUp(() {
      GitHubEndpoint.apiClient = _FakeGitHubApiClient();
    });

    test('blocks unauthenticated access and returns clean empty workspace after login',
        () async {
      await expectLater(
        endpoints.governance.getDashboardBundle(sessionBuilder),
        throwsException,
      );
      await expectLater(
        endpoints.gitHub.connectAndSync(sessionBuilder, 'ayushkushwaha020', null),
        throwsException,
      );

      final bundle = await endpoints.governance.getDashboardBundle(userASession);
      expect(bundle.snapshot, isNull);
      expect(bundle.approvals, isEmpty);
      expect(bundle.securityAlerts, isEmpty);
      expect(bundle.marketAlerts, isEmpty);
      expect(bundle.githubRepos, isEmpty);
    });

    test('connects GitHub, detects repo security issues, isolates users, and executes approved issue with EffectProof',
        () async {
      final conn = await endpoints.gitHub.connectAndSync(
        userASession,
        'ayushkushwaha020',
        'ghp_test_token_1234567890',
      );
      expect(conn.githubUsername, 'ayushkushwaha020');
      expect(conn.repoCount, 1);
      expect(conn.failingCiCount, 1);
      expect(conn.securityFindingsCount, greaterThanOrEqualTo(3));

      final bundleA = await endpoints.governance.getDashboardBundle(userASession);
      expect(bundleA.githubRepos.length, 1);
      expect(bundleA.githubRepos.first.exposedSensitiveFiles, '.env');
      expect(bundleA.approvals.isNotEmpty, isTrue);

      // Tenant isolation: User B sees empty workspace
      final bundleB = await endpoints.governance.getDashboardBundle(userBSession);
      expect(bundleB.githubRepos, isEmpty);
      expect(bundleB.approvals, isEmpty);

      // Grounded AI Chat answers directly from GitHub data
      final cmd = await endpoints.command.submitMobileInstruction(
        userASession,
        'check security of my repos',
      );
      expect(cmd.status, 'ANALYZED');
      expect(cmd.responseSummary, contains('ayushkushwaha020/pai-assistant'));

      // Approve issue creation -> verified via GitHub API -> creates EffectProof receipt
      final apId = bundleA.approvals.first.externalId;
      final decided = await endpoints.governance.decideApprovalFromMobile(
        userASession,
        apId,
        'APPROVE',
      );
      expect(decided.status, 'EXECUTED_VERIFIED');

      final after = await endpoints.governance.getDashboardBundle(userASession);
      expect(after.receipts.isNotEmpty, isTrue);
      expect(after.receipts.first.verificationStatus, 'VERIFIED');
      expect(after.receipts.first.verificationNotes, contains('issues/42'));
    });

    test('syncs desktop bundle with relaySecret and roundtrips mobile decision',
        () async {
      const secret = 'pai_sp_test_secret_123456';
      const targetUserOrg = 'user-user-a-id';
      final bundleJson = jsonEncode({
        'snapshot': {
          'organizationId': targetUserOrg,
          'organizationName': 'Desktop Linked Org',
          'delayedOrdersCount': 1,
          'overdueInvoicesCount': 0,
          'revenueAtRiskUsd': 0.0,
          'openSecurityFindings': 1,
          'activeMarketAlerts': 0,
          'verifiedReceiptsCount': 0,
          'effectProofChainIntact': true,
          'lastSyncedAtIso': '2027-01-01T14:30:00Z',
        },
        'approvals': [
          {
            'externalId': 'app-test-9041',
            'organizationId': targetUserOrg,
            'requestingAgent': 'autonomous_operations',
            'actionType': 'NOTIFY_DELAYED_ORDER',
            'targetResource': 'ORD-9041',
            'reason': 'Notify customer about ORD-9041',
            'riskLevel': 'MEDIUM',
            'potentialImpact': 'Sends notification',
            'status': 'PENDING',
            'createdAtIso': '2027-01-01T14:30:00Z',
          }
        ],
        'receipts': [],
        'securityAlerts': [],
        'marketAlerts': [],
      });

      await expectLater(
        endpoints.governance.syncFromDesktop(sessionBuilder, 'short', bundleJson),
        throwsException,
      );

      final res = await endpoints.governance.syncFromDesktop(
        sessionBuilder,
        secret,
        bundleJson,
      );
      expect(res['synced'], isTrue);

      final decided = await endpoints.governance.decideApprovalFromMobile(
        userASession,
        'app-test-9041',
        'APPROVE',
      );
      expect(decided.status, 'MOBILE_APPROVED');

      final pulled = await endpoints.governance.pullPendingMobileDecisions(
        sessionBuilder,
        secret,
        targetUserOrg,
      );
      expect(
        pulled.any((d) => d.externalId == 'app-test-9041' && d.decision == 'APPROVE'),
        isTrue,
      );

      final pulledAgain = await endpoints.governance.pullPendingMobileDecisions(
        sessionBuilder,
        secret,
        targetUserOrg,
      );
      expect(pulledAgain.any((d) => d.externalId == 'app-test-9041'), isFalse);
    });
  });
}
