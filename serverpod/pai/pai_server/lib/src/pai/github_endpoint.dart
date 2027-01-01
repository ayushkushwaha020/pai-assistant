import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'auth_helper.dart';
import 'github_scanner.dart';

class GitHubEndpoint extends Endpoint {
  static GitHubApiClient apiClient = HttpGitHubApiClient();

  Future<PaiGitHubConnection> connectAndSync(
    Session session,
    String githubUsername,
    String? personalAccessToken,
  ) async {
    final orgId = requireAuthenticatedOrgId(session);
    final trimmedToken = (personalAccessToken ?? '').trim();

    // Preserve stored PAT if user clicks sync without retyping token.
    final existingCred = await PaiGitHubCredential.db.findFirstRow(
      session,
      where: (t) => t.organizationId.equals(orgId),
    );
    final effectiveToken =
        trimmedToken.isNotEmpty ? trimmedToken : (existingCred?.personalAccessToken ?? '');

    final bundle = await scanGitHubWorkspace(
      client: apiClient,
      organizationId: orgId,
      usernameInput: githubUsername,
      personalAccessToken: effectiveToken,
    );

    final nowIso = DateTime.now().toUtc().toIso8601String();

    await session.db.transaction((transaction) async {
      // Save/update server-only PAT (never exposed to pai_client)
      if (effectiveToken.isNotEmpty) {
        final credRow = PaiGitHubCredential(
          id: existingCred?.id,
          organizationId: orgId,
          githubUsername: bundle.connection.githubUsername,
          personalAccessToken: effectiveToken,
          updatedAtIso: nowIso,
        );
        if (existingCred == null) {
          await PaiGitHubCredential.db.insertRow(session, credRow, transaction: transaction);
        } else {
          await PaiGitHubCredential.db.updateRow(session, credRow, transaction: transaction);
        }
      }

      // Upsert public/masked connection metadata
      final existingConn = await PaiGitHubConnection.db.findFirstRow(
        session,
        where: (t) => t.organizationId.equals(orgId),
        transaction: transaction,
      );
      final connRow = PaiGitHubConnection(
        id: existingConn?.id,
        organizationId: orgId,
        githubUsername: bundle.connection.githubUsername,
        hasToken: bundle.connection.hasToken,
        tokenPreview: bundle.connection.tokenPreview,
        repoCount: bundle.connection.repoCount,
        publicRepoCount: bundle.connection.publicRepoCount,
        privateRepoCount: bundle.connection.privateRepoCount,
        totalOpenIssues: bundle.connection.totalOpenIssues,
        totalOpenPrs: bundle.connection.totalOpenPrs,
        failingCiCount: bundle.connection.failingCiCount,
        securityFindingsCount: bundle.connection.securityFindingsCount,
        lastSyncedAtIso: nowIso,
      );
      if (existingConn == null) {
        await PaiGitHubConnection.db.insertRow(session, connRow, transaction: transaction);
      } else {
        await PaiGitHubConnection.db.updateRow(session, connRow, transaction: transaction);
      }

      // Replace repo snapshot cleanly for this workspace
      await PaiGitHubRepo.db.deleteWhere(
        session,
        where: (t) => t.organizationId.equals(orgId),
        transaction: transaction,
      );
      for (final repo in bundle.repos) {
        await PaiGitHubRepo.db.insertRow(session, repo, transaction: transaction);
      }

      // Replace GitHub-derived security alerts while keeping desktop/custom alerts
      await PaiSecurityAlert.db.deleteWhere(
        session,
        where: (t) =>
            t.organizationId.equals(orgId) & t.externalId.like('GH-%'),
        transaction: transaction,
      );
      for (final alert in bundle.securityAlerts) {
        await PaiSecurityAlert.db.insertRow(session, alert, transaction: transaction);
      }

      // Upsert pending GitHub security remediation approvals (preserve already decided items)
      for (final prop in bundle.proposedApprovals) {
        final existingAp = await PaiApprovalItem.db.findFirstRow(
          session,
          where: (t) =>
              t.organizationId.equals(orgId) & t.externalId.equals(prop.externalId),
          transaction: transaction,
        );
        if (existingAp == null) {
          await PaiApprovalItem.db.insertRow(session, prop, transaction: transaction);
        } else if (existingAp.status == 'PENDING') {
          existingAp.reason = prop.reason;
          existingAp.riskLevel = prop.riskLevel;
          await PaiApprovalItem.db.updateRow(session, existingAp, transaction: transaction);
        }
      }

      // Sync workspace overview snapshot to real GitHub posture
      final existingSnap = await PaiWorkspaceSnapshot.db.findFirstRow(
        session,
        where: (t) => t.organizationId.equals(orgId),
        transaction: transaction,
      );
      final snap = PaiWorkspaceSnapshot(
        id: existingSnap?.id,
        organizationId: orgId,
        organizationName: 'GitHub • @${bundle.connection.githubUsername}',
        delayedOrdersCount: bundle.connection.failingCiCount,
        overdueInvoicesCount: bundle.connection.totalOpenIssues + bundle.connection.totalOpenPrs,
        revenueAtRiskUsd: 0.0,
        openSecurityFindings: bundle.connection.securityFindingsCount,
        activeMarketAlerts: 0,
        verifiedReceiptsCount: existingSnap?.verifiedReceiptsCount ?? 0,
        effectProofChainIntact: existingSnap?.effectProofChainIntact ?? true,
        emergencyPaused: existingSnap?.emergencyPaused ?? false,
        lastSyncedAtIso: nowIso,
      );
      if (existingSnap == null) {
        await PaiWorkspaceSnapshot.db.insertRow(session, snap, transaction: transaction);
      } else {
        await PaiWorkspaceSnapshot.db.updateRow(session, snap, transaction: transaction);
      }
    });

    return bundle.connection;
  }

  Future<PaiGitHubConnection> refreshGitHub(Session session) async {
    final orgId = requireAuthenticatedOrgId(session);
    final existing = await PaiGitHubConnection.db.findFirstRow(
      session,
      where: (t) => t.organizationId.equals(orgId),
    );
    if (existing == null) {
      throw Exception('No GitHub account connected yet.');
    }
    return connectAndSync(session, existing.githubUsername, null);
  }

  Future<bool> disconnectGitHub(Session session) async {
    final orgId = requireAuthenticatedOrgId(session);
    await session.db.transaction((transaction) async {
      await PaiGitHubCredential.db.deleteWhere(
        session,
        where: (t) => t.organizationId.equals(orgId),
        transaction: transaction,
      );
      await PaiGitHubConnection.db.deleteWhere(
        session,
        where: (t) => t.organizationId.equals(orgId),
        transaction: transaction,
      );
      await PaiGitHubRepo.db.deleteWhere(
        session,
        where: (t) => t.organizationId.equals(orgId),
        transaction: transaction,
      );
      await PaiSecurityAlert.db.deleteWhere(
        session,
        where: (t) => t.organizationId.equals(orgId) & t.externalId.like('GH-%'),
        transaction: transaction,
      );
      await PaiApprovalItem.db.deleteWhere(
        session,
        where: (t) => t.organizationId.equals(orgId) & t.externalId.like('GH-ACT-%'),
        transaction: transaction,
      );
      final snap = await PaiWorkspaceSnapshot.db.findFirstRow(
        session,
        where: (t) => t.organizationId.equals(orgId),
        transaction: transaction,
      );
      if (snap != null) {
        snap.organizationName = 'Private Workspace';
        snap.openSecurityFindings = 0;
        snap.delayedOrdersCount = 0;
        snap.overdueInvoicesCount = 0;
        await PaiWorkspaceSnapshot.db.updateRow(session, snap, transaction: transaction);
      }
    });
    return true;
  }
}
