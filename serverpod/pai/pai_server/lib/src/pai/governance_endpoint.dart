import 'dart:convert';
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'auth_helper.dart';
import 'github_endpoint.dart';

class GovernanceEndpoint extends Endpoint {
  Future<Map<String, dynamic>> syncFromDesktop(
    Session session,
    String relaySecret,
    String bundleJson,
  ) async {
    verifyRelaySecret(session, relaySecret);
    final decoded = jsonDecode(bundleJson) as Map<String, dynamic>;
    final snapMap = decoded['snapshot'] as Map<String, dynamic>?;
    final orgId = (snapMap?['organizationId'] as String?) ?? 'org-nova-commerce';

    var syncedApprovals = 0;
    var syncedReceipts = 0;

    await session.db.transaction((transaction) async {
      if (snapMap != null) {
        final existingSnap = await PaiWorkspaceSnapshot.db.findFirstRow(
          session,
          where: (t) => t.organizationId.equals(orgId),
          transaction: transaction,
        );
        final nextSnap = PaiWorkspaceSnapshot(
          id: existingSnap?.id,
          organizationId: orgId,
          organizationName:
              (snapMap['organizationName'] as String?) ?? 'Synced Workspace',
          delayedOrdersCount: (snapMap['delayedOrdersCount'] as num?)?.toInt() ?? 0,
          overdueInvoicesCount:
              (snapMap['overdueInvoicesCount'] as num?)?.toInt() ?? 0,
          revenueAtRiskUsd:
              (snapMap['revenueAtRiskUsd'] as num?)?.toDouble() ?? 0.0,
          openSecurityFindings:
              (snapMap['openSecurityFindings'] as num?)?.toInt() ?? 0,
          activeMarketAlerts:
              (snapMap['activeMarketAlerts'] as num?)?.toInt() ?? 0,
          verifiedReceiptsCount:
              (snapMap['verifiedReceiptsCount'] as num?)?.toInt() ?? 0,
          effectProofChainIntact:
              (snapMap['effectProofChainIntact'] as bool?) ?? true,
          emergencyPaused: existingSnap?.emergencyPaused ?? false,
          lastSyncedAtIso: (snapMap['lastSyncedAtIso'] as String?) ??
              DateTime.now().toUtc().toIso8601String(),
        );
        if (existingSnap == null) {
          await PaiWorkspaceSnapshot.db.insertRow(
            session,
            nextSnap,
            transaction: transaction,
          );
        } else {
          await PaiWorkspaceSnapshot.db.updateRow(
            session,
            nextSnap,
            transaction: transaction,
          );
        }
      }

      for (final item in (decoded['approvals'] as List<dynamic>? ?? [])) {
        final m = item as Map<String, dynamic>;
        final extId = m['externalId'] as String;
        final existing = await PaiApprovalItem.db.findFirstRow(
          session,
          where: (t) => t.externalId.equals(extId),
          transaction: transaction,
        );
        final row = PaiApprovalItem(
          id: existing?.id,
          externalId: extId,
          organizationId: (m['organizationId'] as String?) ?? orgId,
          requestingAgent: (m['requestingAgent'] as String?) ?? 'agent',
          actionType: (m['actionType'] as String?) ?? 'ACTION',
          targetResource: (m['targetResource'] as String?) ?? '',
          reason: (m['reason'] as String?) ?? '',
          riskLevel: (m['riskLevel'] as String?) ?? 'MEDIUM',
          potentialImpact: (m['potentialImpact'] as String?) ?? '',
          status: existing?.mobileDecision != null &&
                  (m['status'] == 'PENDING')
              ? existing!.status
              : ((m['status'] as String?) ?? 'PENDING'),
          mobileDecision: existing?.mobileDecision,
          decidedBy: existing?.decidedBy,
          syncedBackToDesktop: existing?.syncedBackToDesktop ?? false,
          createdAtIso: (m['createdAtIso'] as String?) ??
              DateTime.now().toUtc().toIso8601String(),
        );
        if (existing == null) {
          await PaiApprovalItem.db.insertRow(session, row, transaction: transaction);
        } else {
          await PaiApprovalItem.db.updateRow(session, row, transaction: transaction);
        }
        syncedApprovals++;
      }

      for (final item in (decoded['receipts'] as List<dynamic>? ?? [])) {
        final m = item as Map<String, dynamic>;
        final extId = m['externalId'] as String;
        final existing = await PaiEffectProofReceipt.db.findFirstRow(
          session,
          where: (t) => t.externalId.equals(extId),
          transaction: transaction,
        );
        final row = PaiEffectProofReceipt(
          id: existing?.id,
          externalId: extId,
          sequenceNumber: (m['sequenceNumber'] as num?)?.toInt() ?? 0,
          organizationId: (m['organizationId'] as String?) ?? orgId,
          requestingAgent: (m['requestingAgent'] as String?) ?? '',
          targetResource: (m['targetResource'] as String?) ?? '',
          verificationStatus: (m['verificationStatus'] as String?) ?? 'UNKNOWN',
          verificationNotes: (m['verificationNotes'] as String?) ?? '',
          evidenceHash: (m['evidenceHash'] as String?) ?? '',
          chainHash: (m['chainHash'] as String?) ?? '',
          signatureB64: (m['signatureB64'] as String?) ?? '',
          timestampIso: (m['timestampIso'] as String?) ?? '',
        );
        if (existing == null) {
          await PaiEffectProofReceipt.db.insertRow(session, row, transaction: transaction);
        } else {
          await PaiEffectProofReceipt.db.updateRow(session, row, transaction: transaction);
        }
        syncedReceipts++;
      }

      for (final item in (decoded['securityAlerts'] as List<dynamic>? ?? [])) {
        final m = item as Map<String, dynamic>;
        final extId = m['externalId'] as String;
        final existing = await PaiSecurityAlert.db.findFirstRow(
          session,
          where: (t) => t.externalId.equals(extId),
          transaction: transaction,
        );
        final row = PaiSecurityAlert(
          id: existing?.id,
          externalId: extId,
          organizationId: (m['organizationId'] as String?) ?? orgId,
          eventType: (m['eventType'] as String?) ?? '',
          severity: (m['severity'] as String?) ?? 'INFO',
          summary: (m['summary'] as String?) ?? '',
          recommendedRemediation: (m['recommendedRemediation'] as String?) ?? '',
          timestampIso: (m['timestampIso'] as String?) ?? '',
        );
        if (existing == null) {
          await PaiSecurityAlert.db.insertRow(session, row, transaction: transaction);
        } else {
          await PaiSecurityAlert.db.updateRow(session, row, transaction: transaction);
        }
      }

      for (final item in (decoded['marketAlerts'] as List<dynamic>? ?? [])) {
        final m = item as Map<String, dynamic>;
        final extId = m['externalId'] as String;
        final existing = await PaiMarketAlert.db.findFirstRow(
          session,
          where: (t) => t.externalId.equals(extId),
          transaction: transaction,
        );
        final row = PaiMarketAlert(
          id: existing?.id,
          externalId: extId,
          organizationId: (m['organizationId'] as String?) ?? orgId,
          competitorName: (m['competitorName'] as String?) ?? '',
          detectedChange: (m['detectedChange'] as String?) ?? '',
          confidenceLevel: (m['confidenceLevel'] as String?) ?? '',
          uncertainty: (m['uncertainty'] as String?) ?? '',
          suggestedAction: (m['suggestedAction'] as String?) ?? '',
          sourceUrl: (m['sourceUrl'] as String?) ?? '',
        );
        if (existing == null) {
          await PaiMarketAlert.db.insertRow(session, row, transaction: transaction);
        } else {
          await PaiMarketAlert.db.updateRow(session, row, transaction: transaction);
        }
      }
    });

    return {
      'synced': true,
      'organizationId': orgId,
      'approvalsCount': syncedApprovals,
      'receiptsCount': syncedReceipts,
    };
  }

  Future<List<PaiMobileDecision>> pullPendingMobileDecisions(
    Session session,
    String relaySecret,
    String organizationId,
  ) async {
    verifyRelaySecret(session, relaySecret);
    final pending = await PaiApprovalItem.db.find(
      session,
      where: (t) =>
          t.organizationId.equals(organizationId) &
          t.syncedBackToDesktop.equals(false) &
          t.mobileDecision.notEquals(null),
    );
    final out = <PaiMobileDecision>[];
    for (final item in pending) {
      out.add(
        PaiMobileDecision(
          externalId: item.externalId,
          decision: item.mobileDecision!,
          decidedBy: item.decidedBy ?? 'mobile:serverpod',
        ),
      );
      item.syncedBackToDesktop = true;
      await PaiApprovalItem.db.updateRow(session, item);
    }
    return out;
  }

  /// Returns strictly the signed-in user's workspace bundle (zero auto-seeded fake data).
  Future<PaiDashboardBundle> getDashboardBundle(Session session) async {
    final orgId = requireAuthenticatedOrgId(session);

    final snapshot = await PaiWorkspaceSnapshot.db.findFirstRow(
      session,
      where: (t) => t.organizationId.equals(orgId),
    );
    final approvals = await PaiApprovalItem.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
      orderBy: (t) => t.id.desc(),
      limit: 30,
    );
    final receipts = await PaiEffectProofReceipt.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
      orderBy: (t) => t.sequenceNumber.desc(),
      limit: 30,
    );
    final securityAlerts = await PaiSecurityAlert.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
      orderBy: (t) => t.id.desc(),
      limit: 30,
    );
    final marketAlerts = await PaiMarketAlert.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
      limit: 20,
    );
    final commands = await PaiMobileCommand.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
      orderBy: (t) => t.id.desc(),
      limit: 20,
    );
    final githubConnection = await PaiGitHubConnection.db.findFirstRow(
      session,
      where: (t) => t.organizationId.equals(orgId),
    );
    final githubRepos = await PaiGitHubRepo.db.find(
      session,
      where: (t) => t.organizationId.equals(orgId),
      orderBy: (t) => t.securityScore,
      limit: 30,
    );

    return PaiDashboardBundle(
      snapshot: snapshot,
      approvals: approvals,
      receipts: receipts,
      securityAlerts: securityAlerts,
      marketAlerts: marketAlerts,
      commands: commands,
      githubConnection: githubConnection,
      githubRepos: githubRepos,
    );
  }

  Future<PaiApprovalItem> decideApprovalFromMobile(
    Session session,
    String externalId,
    String decision,
  ) async {
    final orgId = requireAuthenticatedOrgId(session);
    final normalized = decision.toUpperCase().trim();
    if (normalized != 'APPROVE' && normalized != 'REJECT') {
      throw Exception('Decision must be APPROVE or REJECT.');
    }
    final existing = await PaiApprovalItem.db.findFirstRow(
      session,
      where: (t) =>
          t.organizationId.equals(orgId) & t.externalId.equals(externalId),
    );
    if (existing == null) {
      throw Exception('Approval item $externalId not found in your workspace.');
    }
    if (existing.status != 'PENDING') {
      throw Exception('Approval $externalId already finalized (${existing.status}).');
    }

    existing.mobileDecision = normalized;
    existing.decidedBy = orgId;
    existing.syncedBackToDesktop = false;

    if (normalized == 'APPROVE' &&
        existing.actionType == 'GITHUB_CREATE_SECURITY_ISSUE') {
      await _executeGitHubSecurityIssueWithEffectProof(session, orgId, existing);
    } else {
      existing.status =
          normalized == 'APPROVE' ? 'MOBILE_APPROVED' : 'MOBILE_REJECTED';
    }

    return await PaiApprovalItem.db.updateRow(session, existing);
  }

  Future<void> _executeGitHubSecurityIssueWithEffectProof(
    Session session,
    String orgId,
    PaiApprovalItem item,
  ) async {
    final cred = await PaiGitHubCredential.db.findFirstRow(
      session,
      where: (t) => t.organizationId.equals(orgId),
    );
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final latestReceipt = await PaiEffectProofReceipt.db.findFirstRow(
      session,
      where: (t) => t.organizationId.equals(orgId),
      orderBy: (t) => t.sequenceNumber.desc(),
    );
    final nextSeq = (latestReceipt?.sequenceNumber ?? 0) + 1;
    final prevChain = latestReceipt?.chainHash ?? 'GENESIS';

    if (cred == null || cred.personalAccessToken.trim().isEmpty) {
      item.status = 'MOBILE_APPROVED';
      final notes =
          'Approved, but GitHub Personal Access Token with issue-write permission is required to open issue on ${item.targetResource}.';
      final evHash = sha256Hex('$orgId|${item.externalId}|UNAVAILABLE|$nowIso');
      final chHash = sha256Hex('$prevChain|$nextSeq|$evHash');
      await PaiEffectProofReceipt.db.insertRow(
        session,
        PaiEffectProofReceipt(
          externalId: 'rcpt-gh-$nextSeq-${DateTime.now().millisecondsSinceEpoch}',
          sequenceNumber: nextSeq,
          organizationId: orgId,
          requestingAgent: item.requestingAgent,
          targetResource: item.targetResource,
          verificationStatus: 'VERIFICATION_UNAVAILABLE',
          verificationNotes: notes,
          evidenceHash: evHash,
          chainHash: chHash,
          signatureB64: 'serverpod-sha256-attestation',
          timestampIso: nowIso,
        ),
      );
      return;
    }

    final res = await GitHubEndpoint.apiClient.postJson(
      '/repos/${item.targetResource}/issues',
      {
        'title': '[PAI ASSISTANT Security Audit] Remediate repository security posture',
        'body':
            'Automated remediation task approved by workspace owner via PAI ASSISTANT.\n\n'
            '**Finding:** ${item.reason}\n'
            '**Action Type:** ${item.actionType}\n'
            '**Timestamp:** $nowIso\n',
      },
      token: cred.personalAccessToken,
    );

    if (res.statusCode == 201 && res.body is Map) {
      final issueMap = res.body as Map;
      final issueUrl = (issueMap['html_url'] as String?) ?? item.targetResource;
      final issueNum = issueMap['number'];
      item.status = 'EXECUTED_VERIFIED';
      item.syncedBackToDesktop = true;

      final notes = 'Verified GitHub Issue #$issueNum created at $issueUrl';
      final evHash = sha256Hex('$orgId|${item.externalId}|$issueUrl|$nowIso');
      final chHash = sha256Hex('$prevChain|$nextSeq|$evHash');
      await PaiEffectProofReceipt.db.insertRow(
        session,
        PaiEffectProofReceipt(
          externalId: 'rcpt-gh-$nextSeq-${DateTime.now().millisecondsSinceEpoch}',
          sequenceNumber: nextSeq,
          organizationId: orgId,
          requestingAgent: item.requestingAgent,
          targetResource: item.targetResource,
          verificationStatus: 'VERIFIED',
          verificationNotes: notes,
          evidenceHash: evHash,
          chainHash: chHash,
          signatureB64: 'serverpod-sha256-attestation',
          timestampIso: nowIso,
        ),
      );

      final snap = await PaiWorkspaceSnapshot.db.findFirstRow(
        session,
        where: (t) => t.organizationId.equals(orgId),
      );
      if (snap != null) {
        snap.verifiedReceiptsCount = snap.verifiedReceiptsCount + 1;
        snap.lastSyncedAtIso = nowIso;
        await PaiWorkspaceSnapshot.db.updateRow(session, snap);
      }
    } else {
      item.status = 'MOBILE_APPROVED';
      final notes =
          'GitHub API rejected issue creation (HTTP ${res.statusCode}). Ensure PAT has repo/issues write access.';
      final evHash = sha256Hex('$orgId|${item.externalId}|HTTP_${res.statusCode}|$nowIso');
      final chHash = sha256Hex('$prevChain|$nextSeq|$evHash');
      await PaiEffectProofReceipt.db.insertRow(
        session,
        PaiEffectProofReceipt(
          externalId: 'rcpt-gh-$nextSeq-${DateTime.now().millisecondsSinceEpoch}',
          sequenceNumber: nextSeq,
          organizationId: orgId,
          requestingAgent: item.requestingAgent,
          targetResource: item.targetResource,
          verificationStatus: 'VERIFICATION_UNAVAILABLE',
          verificationNotes: notes,
          evidenceHash: evHash,
          chainHash: chHash,
          signatureB64: 'serverpod-sha256-attestation',
          timestampIso: nowIso,
        ),
      );
    }
  }
}
