import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'auth_helper.dart';

class CommandEndpoint extends Endpoint {
  Future<PaiMobileCommand> submitMobileInstruction(
    Session session,
    String instruction,
  ) async {
    final orgId = requireAuthenticatedOrgId(session);
    final trimmed = instruction.trim();
    if (trimmed.isEmpty) {
      throw Exception('Instruction cannot be empty.');
    }

    final ghConn = await PaiGitHubConnection.db.findFirstRow(
      session,
      where: (t) => t.organizationId.equals(orgId),
    );
    final repos = await PaiGitHubRepo.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
      orderBy: (t) => t.securityScore,
    );
    final secAlerts = await PaiSecurityAlert.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
      limit: 10,
    );
    final approvals = await PaiApprovalItem.db.find(
      session,
      where: (t) =>
          t.organizationId.equals(orgId) & t.status.equals('PENDING'),
    );

    final analysis = _buildGroundedResponse(
      instruction: trimmed,
      conn: ghConn,
      repos: repos,
      alerts: secAlerts,
      pendingApprovals: approvals,
    );

    final cmd = PaiMobileCommand(
      organizationId: orgId,
      commandType: 'CHAT_INSTRUCTION',
      instruction: trimmed,
      status: ghConn != null ? 'ANALYZED' : 'QUEUED',
      responseSummary: analysis,
      createdAtIso: DateTime.now().toUtc().toIso8601String(),
    );
    return await PaiMobileCommand.db.insertRow(session, cmd);
  }

  String _buildGroundedResponse({
    required String instruction,
    required PaiGitHubConnection? conn,
    required List<PaiGitHubRepo> repos,
    required List<PaiSecurityAlert> alerts,
    required List<PaiApprovalItem> pendingApprovals,
  }) {
    if (conn == null && repos.isEmpty) {
      return 'No repositories or data sources are connected to your workspace yet. '
          'Open the GitHub tab to connect your GitHub username or PAT so PAI ASSISTANT can audit your real repositories, CI progress, and security posture.';
    }

    final lower = instruction.toLowerCase();
    final failingRepos = repos.where((r) => r.latestCiStatus == 'FAILURE').toList();
    final weakestRepos = repos.take(3).toList();

    if (lower.contains('security') ||
        lower.contains('vuln') ||
        lower.contains('secret') ||
        lower.contains('leak') ||
        lower.contains('risk')) {
      final topAlerts = alerts.take(3).map((a) => '[${a.severity}] ${a.summary}').join(' | ');
      final weakList = weakestRepos
          .map((r) => '${r.fullName} (Score ${r.securityScore}/100: ${r.securitySummary})')
          .join('; ');
      return 'GitHub Security Audit for @${conn?.githubUsername ?? 'workspace'}: '
          '${alerts.length} finding(s) across ${repos.length} repositories. '
          'Lowest security scores: $weakList. '
          '${topAlerts.isNotEmpty ? "Top alerts: $topAlerts. " : ""}'
          '${pendingApprovals.length} remediation action(s) await your approval in Home.';
    }

    if (lower.contains('progress') ||
        lower.contains('ci') ||
        lower.contains('commit') ||
        lower.contains('status') ||
        lower.contains('pr')) {
      final recent = repos.take(3).map((r) {
        final sha = r.latestCommitSha.isEmpty ? 'n/a' : r.latestCommitSha;
        return '${r.fullName} [CI: ${r.latestCiStatus}, PRs: ${r.openPrsCount}, Issues: ${r.openIssuesCount}, Last commit $sha: "${r.latestCommitMessage}"]';
      }).join(' | ');
      return 'GitHub Progress for @${conn?.githubUsername ?? 'workspace'}: '
          '${repos.length} repos (${conn?.publicRepoCount ?? 0} public, ${conn?.privateRepoCount ?? 0} private), '
          '${conn?.totalOpenPrs ?? 0} open PRs, ${conn?.totalOpenIssues ?? 0} open issues, '
          '${failingRepos.length} failing CI workflow(s). Recent activity: $recent';
    }

    final avgScore = repos.isEmpty
        ? 100
        : (repos.fold<int>(0, (sum, r) => sum + r.securityScore) / repos.length)
            .round();
    return 'Executive Summary (@${conn?.githubUsername ?? 'workspace'}): '
        'Managing ${repos.length} repositories | Avg Security Score: $avgScore/100 | '
        'Security Findings: ${alerts.length} | Failing CI: ${failingRepos.length} | '
        'Open PRs: ${conn?.totalOpenPrs ?? 0} | Pending Approvals: ${pendingApprovals.length}. '
        'Ask about "security" or "progress" for repository-level findings, or review Home to approve GitHub tracking issues.';
  }

  Future<PaiWorkspaceSnapshot> toggleEmergencyPause(
    Session session,
    bool paused,
  ) async {
    final orgId = requireAuthenticatedOrgId(session);
    final nowIso = DateTime.now().toUtc().toIso8601String();

    var snap = await PaiWorkspaceSnapshot.db.findFirstRow(
      session,
      where: (t) => t.organizationId.equals(orgId),
    );
    if (snap == null) {
      snap = await PaiWorkspaceSnapshot.db.insertRow(
        session,
        PaiWorkspaceSnapshot(
          organizationId: orgId,
          organizationName: 'Private Workspace',
          delayedOrdersCount: 0,
          overdueInvoicesCount: 0,
          revenueAtRiskUsd: 0.0,
          openSecurityFindings: 0,
          activeMarketAlerts: 0,
          verifiedReceiptsCount: 0,
          effectProofChainIntact: true,
          emergencyPaused: paused,
          lastSyncedAtIso: nowIso,
        ),
      );
    } else {
      snap.emergencyPaused = paused;
      snap.lastSyncedAtIso = nowIso;
      snap = await PaiWorkspaceSnapshot.db.updateRow(session, snap);
    }

    await PaiMobileCommand.db.insertRow(
      session,
      PaiMobileCommand(
        organizationId: orgId,
        commandType: paused ? 'EMERGENCY_PAUSE' : 'RESUME_AUTONOMY',
        instruction: paused
            ? 'Owner triggered emergency autonomy pause from PAI MOBILE'
            : 'Owner resumed controlled autonomy from PAI MOBILE',
        status: 'EXECUTED',
        responseSummary: paused
            ? 'All autonomous repository/action writes paused.'
            : 'Controlled automation resumed.',
        createdAtIso: nowIso,
      ),
    );
    return snap;
  }

  Future<List<PaiMobileCommand>> pollPendingCommands(
    Session session,
    String relaySecret,
    String organizationId,
  ) async {
    verifyRelaySecret(session, relaySecret);
    return await PaiMobileCommand.db.find(
      session,
      where: (t) =>
          t.organizationId.equals(organizationId) & t.status.equals('QUEUED'),
      orderBy: (t) => t.id,
    );
  }

  Future<PaiMobileCommand> completeCommandFromDesktop(
    Session session,
    String relaySecret,
    int commandId,
    String responseSummary,
  ) async {
    verifyRelaySecret(session, relaySecret);
    final cmd = await PaiMobileCommand.db.findById(session, commandId);
    if (cmd == null) {
      throw Exception('Command $commandId not found.');
    }
    cmd.status = 'COMPLETED';
    cmd.responseSummary = responseSummary;
    return await PaiMobileCommand.db.updateRow(session, cmd);
  }
}
