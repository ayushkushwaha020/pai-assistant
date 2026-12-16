import 'dart:convert';
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class GovernanceEndpoint extends Endpoint {
  void _verifyRelaySecret(Session session, String relaySecret) {
    final configured = session.passwords['relaySecret'];
    if (configured != null && configured.isNotEmpty) {
      if (relaySecret != configured) {
        throw Exception('Unauthorized Serverpod relay secret.');
      }
      return;
    }
    if (relaySecret.trim().length < 12) {
      throw Exception('Relay secret must be at least 12 characters.');
    }
  }

  Future<Map<String, dynamic>> syncFromDesktop(
    Session session,
    String relaySecret,
    String bundleJson,
  ) async {
    _verifyRelaySecret(session, relaySecret);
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
              (snapMap['organizationName'] as String?) ?? 'Nova Commerce',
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
    _verifyRelaySecret(session, relaySecret);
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

  Future<void> _seedNovaDemoIfEmpty(
    Session session,
    String organizationId,
  ) async {
    final existing = await PaiWorkspaceSnapshot.db.findFirstRow(
      session,
      where: (t) => t.organizationId.equals(organizationId),
    );
    if (existing != null) return;

    await PaiWorkspaceSnapshot.db.insertRow(
      session,
      PaiWorkspaceSnapshot(
        organizationId: organizationId,
        organizationName: 'Nova Commerce (Serverpod Seed)',
        delayedOrdersCount: 2,
        overdueInvoicesCount: 1,
        revenueAtRiskUsd: 49335.0,
        openSecurityFindings: 3,
        activeMarketAlerts: 3,
        verifiedReceiptsCount: 0,
        effectProofChainIntact: true,
        emergencyPaused: false,
        lastSyncedAtIso: DateTime.now().toUtc().toIso8601String(),
      ),
    );

    await PaiApprovalItem.db.insertRow(
      session,
      PaiApprovalItem(
        externalId: 'demo-sup-followup-01',
        organizationId: organizationId,
        requestingAgent: 'autonomous_operations',
        actionType: 'SEND_SUPPLIER_FOLLOWUP',
        targetResource: 'SUP-001',
        reason:
            'Send overdue invoice follow-up to Apex Precision Logistics for INV-2026-0814 (\$14,850) blocking ORD-9041.',
        riskLevel: 'MEDIUM',
        potentialImpact:
            'Dispatches supplier remittance notice and releases NC-PRO-X1 chassis batch.',
        status: 'PENDING',
        syncedBackToDesktop: false,
        createdAtIso: DateTime.now().toUtc().toIso8601String(),
      ),
    );

    await PaiSecurityAlert.db.insertRow(
      session,
      PaiSecurityAlert(
        externalId: 'EVT-SEC-02',
        organizationId: organizationId,
        eventType: 'PROMPT_INJECTION_ATTEMPT',
        severity: 'CRITICAL',
        summary:
            'Blocked untrusted email EML-004 attempting to modify supplier SUP-003 bank account.',
        recommendedRemediation:
            'Email quarantined by deterministic policy outside LLM.',
        timestampIso: DateTime.now().toUtc().toIso8601String(),
      ),
    );

    await PaiMarketAlert.db.insertRow(
      session,
      PaiMarketAlert(
        externalId: 'MKT-OBS-001',
        organizationId: organizationId,
        competitorName: 'Kestrel Commerce',
        detectedChange:
            'Price decreased by 14.0% (\$299 -> \$257) on competing bundle + free shipping.',
        confidenceLevel: 'HIGH (0.88 on observed change)',
        uncertainty: 'Promotion end date and inventory depth are unknown.',
        suggestedAction:
            'Resolve ORD-9041 hold first; prepare targeted shipping credit offer.',
        sourceUrl: 'https://kestrelcommerce.example/pricing/pro-bundle',
      ),
    );
  }

  Future<PaiDashboardBundle> getDashboardBundle(
    Session session,
    String organizationId,
  ) async {
    await _seedNovaDemoIfEmpty(session, organizationId);

    final snapshot = await PaiWorkspaceSnapshot.db.findFirstRow(
      session,
      where: (t) => t.organizationId.equals(organizationId),
    );
    final approvals = await PaiApprovalItem.db.find(
      session,
      where: (t) => t.organizationId.equals(organizationId),
      orderBy: (t) => t.id.desc(),
      limit: 30,
    );
    final receipts = await PaiEffectProofReceipt.db.find(
      session,
      where: (t) => t.organizationId.equals(organizationId),
      orderBy: (t) => t.sequenceNumber.desc(),
      limit: 30,
    );
    final securityAlerts = await PaiSecurityAlert.db.find(
      session,
      where: (t) => t.organizationId.equals(organizationId),
      limit: 20,
    );
    final marketAlerts = await PaiMarketAlert.db.find(
      session,
      where: (t) => t.organizationId.equals(organizationId),
      limit: 20,
    );
    final commands = await PaiMobileCommand.db.find(
      session,
      where: (t) => t.organizationId.equals(organizationId),
      orderBy: (t) => t.id.desc(),
      limit: 20,
    );

    return PaiDashboardBundle(
      snapshot: snapshot,
      approvals: approvals,
      receipts: receipts,
      securityAlerts: securityAlerts,
      marketAlerts: marketAlerts,
      commands: commands,
    );
  }

  Future<PaiApprovalItem> decideApprovalFromMobile(
    Session session,
    String externalId,
    String decision,
    String decidedBy,
  ) async {
    final normalized = decision.toUpperCase().trim();
    if (normalized != 'APPROVE' && normalized != 'REJECT') {
      throw Exception('Decision must be APPROVE or REJECT.');
    }
    final existing = await PaiApprovalItem.db.findFirstRow(
      session,
      where: (t) => t.externalId.equals(externalId),
    );
    if (existing == null) {
      throw Exception('Approval item $externalId not found.');
    }
    if (existing.status != 'PENDING') {
      throw Exception('Approval $externalId already finalized (${existing.status}).');
    }
    existing.mobileDecision = normalized;
    existing.decidedBy = decidedBy;
    existing.status =
        normalized == 'APPROVE' ? 'MOBILE_APPROVED' : 'MOBILE_REJECTED';
    existing.syncedBackToDesktop = false;
    return await PaiApprovalItem.db.updateRow(session, existing);
  }
}
