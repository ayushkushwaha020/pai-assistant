import 'package:flutter_test/flutter_test.dart';
import 'package:pai/client.dart';
import 'package:pai/main.dart';
import 'package:pai_client/pai_client.dart';

void main() {
  testWidgets('PAI ASSISTANT requires login when unauthenticated', (tester) async {
    await initializeClient();
    await tester.pumpWidget(const PaiApp());
    await tester.pump();

    expect(find.text('PAI ASSISTANT'), findsOneWidget);
    expect(find.textContaining('Sign in to open your private workspace'), findsOneWidget);
    expect(find.textContaining('Nova Commerce'), findsNothing);
  });

  testWidgets('PAI ASSISTANT Flutter shell renders real GitHub bundle cleanly', (tester) async {
    final bundle = PaiDashboardBundle(
      snapshot: PaiWorkspaceSnapshot(
        organizationId: 'user-test-1',
        organizationName: 'GitHub • @ayushkushwaha020',
        delayedOrdersCount: 0,
        overdueInvoicesCount: 2,
        revenueAtRiskUsd: 0.0,
        openSecurityFindings: 1,
        activeMarketAlerts: 0,
        verifiedReceiptsCount: 1,
        effectProofChainIntact: true,
        emergencyPaused: false,
        lastSyncedAtIso: '2027-01-01T14:30:00Z',
      ),
      approvals: [],
      receipts: [],
      securityAlerts: [],
      marketAlerts: [],
      commands: [],
      githubConnection: PaiGitHubConnection(
        organizationId: 'user-test-1',
        githubUsername: 'ayushkushwaha020',
        hasToken: true,
        tokenPreview: 'ghp_...1234',
        repoCount: 1,
        publicRepoCount: 1,
        privateRepoCount: 0,
        totalOpenIssues: 2,
        totalOpenPrs: 1,
        failingCiCount: 0,
        securityFindingsCount: 1,
        lastSyncedAtIso: '2027-01-01T14:30:00Z',
      ),
      githubRepos: [
        PaiGitHubRepo(
          organizationId: 'user-test-1',
          fullName: 'ayushkushwaha020/pai-assistant',
          name: 'pai-assistant',
          isPrivate: false,
          defaultBranch: 'main',
          primaryLanguage: 'Dart',
          starsCount: 5,
          openIssuesCount: 2,
          openPrsCount: 1,
          latestCommitSha: 'c53d7fd',
          latestCommitMessage: 'chore(cp-02): link Serverpod Cloud',
          latestCommitAtIso: '2026-12-16T18:00:00Z',
          latestCiStatus: 'SUCCESS',
          branchProtected: false,
          hasSecurityPolicy: false,
          dependabotOpenCount: 0,
          secretAlertCount: 0,
          exposedSensitiveFiles: '',
          securityScore: 80,
          securitySummary: 'Unprotected main • No SECURITY.md',
          htmlUrl: 'https://github.com/ayushkushwaha020/pai-assistant',
          pushedAtIso: '2026-12-16T18:00:00Z',
        ),
      ],
    );

    await tester.pumpWidget(PaiApp(initialBundle: bundle));
    await tester.pumpAndSettle();

    expect(find.text('PAI ASSISTANT'), findsOneWidget);
    expect(find.text('GitHub • @ayushkushwaha020'), findsOneWidget);
    expect(find.text('ayushkushwaha020/pai-assistant'), findsOneWidget);
    expect(find.textContaining('Nova Commerce'), findsNothing);
  });
}
