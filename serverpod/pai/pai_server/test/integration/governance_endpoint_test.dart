import 'dart:convert';
import 'package:test/test.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given PAI Governance & Command endpoints', (sessionBuilder, endpoints) {
    test('seeds Nova Commerce dashboard bundle on first read', () async {
      final bundle = await endpoints.governance.getDashboardBundle(
        sessionBuilder,
        'org-nova-commerce',
      );
      expect(bundle.snapshot, isNotNull);
      expect(bundle.snapshot!.organizationId, 'org-nova-commerce');
      expect(bundle.approvals.isNotEmpty, isTrue);
      expect(bundle.securityAlerts.isNotEmpty, isTrue);
      expect(bundle.marketAlerts.isNotEmpty, isTrue);
    });

    test('syncs desktop bundle, rejects invalid secret, and roundtrips mobile decision', () async {
      const secret = 'pai_sp_test_secret_123456';
      final bundleJson = jsonEncode({
        'snapshot': {
          'organizationId': 'org-nova-commerce',
          'organizationName': 'Nova Commerce',
          'delayedOrdersCount': 2,
          'overdueInvoicesCount': 1,
          'revenueAtRiskUsd': 49335.0,
          'openSecurityFindings': 2,
          'activeMarketAlerts': 3,
          'verifiedReceiptsCount': 1,
          'effectProofChainIntact': true,
          'lastSyncedAtIso': '2026-12-16T14:30:00Z',
        },
        'approvals': [
          {
            'externalId': 'app-test-9041',
            'organizationId': 'org-nova-commerce',
            'requestingAgent': 'autonomous_operations',
            'actionType': 'NOTIFY_DELAYED_ORDER',
            'targetResource': 'ORD-9041',
            'reason': 'Notify Horizon Retail about ORD-9041',
            'riskLevel': 'MEDIUM',
            'potentialImpact': 'Sends external customer ETA notice',
            'status': 'PENDING',
            'createdAtIso': '2026-12-16T14:30:00Z',
          }
        ],
        'receipts': [
          {
            'externalId': 'rcpt-test-1',
            'sequenceNumber': 1,
            'organizationId': 'org-nova-commerce',
            'requestingAgent': 'autonomous_operations',
            'targetResource': 'SUP-001',
            'verificationStatus': 'VERIFIED',
            'verificationNotes': 'Verified authoritative DB post-state.',
            'evidenceHash': 'abc123',
            'chainHash': 'def456',
            'signatureB64': 'sig789',
            'timestampIso': '2026-12-16T14:30:00Z',
          }
        ],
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
        sessionBuilder,
        'app-test-9041',
        'APPROVE',
        'mobile:owner',
      );
      expect(decided.status, 'MOBILE_APPROVED');

      final pulled = await endpoints.governance.pullPendingMobileDecisions(
        sessionBuilder,
        secret,
        'org-nova-commerce',
      );
      expect(pulled.any((d) => d.externalId == 'app-test-9041' && d.decision == 'APPROVE'), isTrue);

      // Second pull should not replay already synced decision
      final pulledAgain = await endpoints.governance.pullPendingMobileDecisions(
        sessionBuilder,
        secret,
        'org-nova-commerce',
      );
      expect(pulledAgain.any((d) => d.externalId == 'app-test-9041'), isFalse);
    });

    test('queues mobile instructions and toggles emergency pause', () async {
      await endpoints.governance.getDashboardBundle(sessionBuilder, 'org-nova-commerce');
      final cmd = await endpoints.command.submitMobileInstruction(
        sessionBuilder,
        'org-nova-commerce',
        'Check supplier apex precision status',
      );
      expect(cmd.status, 'QUEUED');

      final snap = await endpoints.command.toggleEmergencyPause(
        sessionBuilder,
        'org-nova-commerce',
        true,
      );
      expect(snap.emergencyPaused, isTrue);
    });
  });
}
