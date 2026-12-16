import 'package:flutter_test/flutter_test.dart';
import 'package:pai/client.dart';
import 'package:pai/main.dart';
import 'package:pai_client/pai_client.dart';

void main() {
  testWidgets('PAI ASSISTANT Flutter shell renders Nova Commerce bundle', (tester) async {
    client = Client('http://127.0.0.1:8080/');
    final bundle = PaiDashboardBundle(
      snapshot: PaiWorkspaceSnapshot(
        organizationId: 'org-nova-commerce',
        organizationName: 'Nova Commerce',
        delayedOrdersCount: 2,
        overdueInvoicesCount: 1,
        revenueAtRiskUsd: 49335.0,
        openSecurityFindings: 2,
        activeMarketAlerts: 3,
        verifiedReceiptsCount: 1,
        effectProofChainIntact: true,
        emergencyPaused: false,
        lastSyncedAtIso: '2026-12-16T14:30:00Z',
      ),
      approvals: [],
      receipts: [],
      securityAlerts: [],
      marketAlerts: [],
      commands: [],
    );

    await tester.pumpWidget(PaiApp(initialBundle: bundle));
    await tester.pumpAndSettle();

    expect(find.text('PAI ASSISTANT • Mobile'), findsOneWidget);
    expect(find.text('Nova Commerce'), findsOneWidget);
    expect(find.text('EffectProof'), findsOneWidget);
  });
}
