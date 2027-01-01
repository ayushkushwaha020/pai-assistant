// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:pai_client/pai_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import '../client.dart';

class PaiHomeShell extends StatefulWidget {
  const PaiHomeShell({super.key, this.initialBundle});

  final PaiDashboardBundle? initialBundle;

  @override
  State<PaiHomeShell> createState() => _PaiHomeShellState();
}

class _PaiHomeShellState extends State<PaiHomeShell> {
  int _tabIndex = 0;
  bool _loading = false;
  bool _ghSyncing = false;
  String? _error;
  PaiDashboardBundle? _bundle;

  final TextEditingController _chatCtrl = TextEditingController();
  final TextEditingController _urlCtrl = TextEditingController();
  final TextEditingController _ghUserCtrl = TextEditingController();
  final TextEditingController _ghPatCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bundle = widget.initialBundle;
    _urlCtrl.text = client.host;
    if (_bundle?.githubConnection != null) {
      _ghUserCtrl.text = _bundle!.githubConnection!.githubUsername;
    }
    if (_bundle == null) {
      _refresh();
    }
  }

  @override
  void dispose() {
    _chatCtrl.dispose();
    _urlCtrl.dispose();
    _ghUserCtrl.dispose();
    _ghPatCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final b = await client.governance.getDashboardBundle();
      if (!mounted) return;
      setState(() {
        _bundle = b;
        if (b.githubConnection != null && _ghUserCtrl.text.trim().isEmpty) {
          _ghUserCtrl.text = b.githubConnection!.githubUsername;
        }
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = 'Connection error: $err');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _connectGitHub() async {
    final username = _ghUserCtrl.text.trim();
    final pat = _ghPatCtrl.text.trim();
    if (username.isEmpty && pat.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a GitHub username or Personal Access Token.'),
        ),
      );
      return;
    }
    setState(() {
      _ghSyncing = true;
      _error = null;
    });
    try {
      final conn = await client.gitHub.connectAndSync(
        username,
        pat.isEmpty ? null : pat,
      );
      _ghPatCtrl.clear();
      _ghUserCtrl.text = conn.githubUsername;
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Synced ${conn.repoCount} GitHub repos for @${conn.githubUsername} (${conn.securityFindingsCount} security findings).',
          ),
        ),
      );
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = 'GitHub sync failed: $err');
    } finally {
      if (mounted) setState(() => _ghSyncing = false);
    }
  }

  Future<void> _refreshGitHub() async {
    setState(() {
      _ghSyncing = true;
      _error = null;
    });
    try {
      final conn = await client.gitHub.refreshGitHub();
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Refreshed ${conn.repoCount} repositories.')),
      );
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = 'GitHub refresh failed: $err');
    } finally {
      if (mounted) setState(() => _ghSyncing = false);
    }
  }

  Future<void> _disconnectGitHub() async {
    setState(() => _ghSyncing = true);
    try {
      await client.gitHub.disconnectGitHub();
      _ghPatCtrl.clear();
      await _refresh();
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = 'Disconnect failed: $err');
    } finally {
      if (mounted) setState(() => _ghSyncing = false);
    }
  }

  Future<void> _decideApproval(String externalId, String decision) async {
    try {
      final updated = await client.governance.decideApprovalFromMobile(
        externalId,
        decision,
      );
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Action ${updated.status}')),
      );
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $err')),
      );
    }
  }

  Future<void> _sendInstruction([String? overrideText]) async {
    final text = (overrideText ?? _chatCtrl.text).trim();
    if (text.isEmpty) return;
    if (overrideText == null) _chatCtrl.clear();
    try {
      await client.command.submitMobileInstruction(text);
      await _refresh();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Command failed: $err')),
      );
    }
  }

  Future<void> _togglePause() async {
    final paused = !(_bundle?.snapshot?.emergencyPaused ?? false);
    try {
      await client.command.toggleEmergencyPause(paused);
      await _refresh();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kill switch failed: $err')),
      );
    }
  }

  Future<void> _signOut() async {
    try {
      await client.auth.signOutDevice();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sign out failed: $err')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final snap = _bundle?.snapshot;
    final ghConn = _bundle?.githubConnection;
    final repos = _bundle?.githubRepos ?? [];
    final approvals = _bundle?.approvals ?? [];
    final pendingCount = approvals.where((a) => a.status == 'PENDING').length;

    final pages = [
      _buildHome(snap, ghConn, repos, approvals),
      _buildGitHubTab(ghConn, repos),
      _buildChat(),
      _buildSecurity(snap),
      _buildEffectProof(snap),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('PAI ASSISTANT'),
        actions: [
          if (_loading || _ghSyncing)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              tooltip: 'Sync Workspace',
              onPressed: _refresh,
              icon: const Icon(Icons.sync),
            ),
          IconButton(
            tooltip: 'Sign Out',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_error != null)
            Container(
              width: double.infinity,
              color: const Color(0xFF3F1D28),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                _error!,
                style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
              ),
            ),
          Expanded(child: pages[_tabIndex]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.home_outlined),
            ),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.code),
            label: 'GitHub',
          ),
          const NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'AI Chat',
          ),
          const NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            label: 'Security',
          ),
          const NavigationDestination(
            icon: Icon(Icons.verified_user_outlined),
            label: 'EffectProof',
          ),
        ],
      ),
    );
  }

  Widget _buildHome(
    PaiWorkspaceSnapshot? snap,
    PaiGitHubConnection? ghConn,
    List<PaiGitHubRepo> repos,
    List<PaiApprovalItem> approvals,
  ) {
    final hasAnyRealData = ghConn != null || snap != null || approvals.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!hasAnyRealData)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Private Workspace Ready',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'No sample or random data is loaded. Connect your GitHub account (or pair PAI Desktop) so PAI ASSISTANT can monitor your real repositories, CI progress, and security posture.',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () => setState(() => _tabIndex = 1),
                    icon: const Icon(Icons.code),
                    label: const Text('Connect GitHub Repositories'),
                  ),
                ],
              ),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          ghConn != null
                              ? 'GitHub • @${ghConn.githubUsername}'
                              : (snap?.organizationName ?? 'Private Workspace'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (ghConn != null)
                        Chip(label: Text('${ghConn.repoCount} repos')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (ghConn != null) ...[
                    Text(
                      'Repos: ${ghConn.publicRepoCount} public • ${ghConn.privateRepoCount} private • Failing CI: ${ghConn.failingCiCount}',
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Open PRs: ${ghConn.totalOpenPrs} • Open Issues: ${ghConn.totalOpenIssues} • Security Findings: ${ghConn.securityFindingsCount}',
                    ),
                  ] else if (snap != null) ...[
                    Text(
                      'Security Findings: ${snap.openSecurityFindings} • Verified Receipts: ${snap.verifiedReceiptsCount}',
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'Last Sync: ${ghConn?.lastSyncedAtIso ?? snap?.lastSyncedAtIso ?? 'Not synced yet'}',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 14),
        const Text(
          'Approval Queue (Human-Authorized Actions)',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (approvals.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No pending actions yet. Sync GitHub to generate security/issue proposals, or sync from PAI Desktop.',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          ),
        ...approvals.map(
          (ap) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          ap.reason,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Chip(label: Text(ap.status)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${ap.requestingAgent} • ${ap.targetResource} • ${ap.riskLevel}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                  ),
                  if (ap.status == 'PENDING') ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        FilledButton(
                          onPressed: () => _decideApproval(ap.externalId, 'APPROVE'),
                          child: const Text('Approve'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => _decideApproval(ap.externalId, 'REJECT'),
                          child: const Text('Reject'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (repos.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text(
            'Top Repositories Needing Attention',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ...repos.take(3).map(_buildRepoCard),
        ],
      ],
    );
  }

  Widget _buildGitHubTab(
    PaiGitHubConnection? conn,
    List<PaiGitHubRepo> repos,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Connect Your GitHub Account',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Enter your GitHub username for public repos, plus an optional Personal Access Token (stored server-side only) for private repos, Dependabot alerts, secret scanning, and approved issue creation.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _ghUserCtrl,
                  decoration: const InputDecoration(
                    labelText: 'GitHub Username (e.g. ayushkushwaha020)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _ghPatCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: conn?.hasToken == true
                        ? 'Personal Access Token (saved: ${conn!.tokenPreview})'
                        : 'Personal Access Token (optional, stored server-side)',
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _ghSyncing ? null : _connectGitHub,
                      icon: const Icon(Icons.link),
                      label: Text(conn == null ? 'Connect & Scan' : 'Update & Scan'),
                    ),
                    if (conn != null)
                      OutlinedButton.icon(
                        onPressed: _ghSyncing ? null : _refreshGitHub,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Rescan'),
                      ),
                    if (conn != null)
                      TextButton(
                        onPressed: _ghSyncing ? null : _disconnectGitHub,
                        child: const Text('Disconnect'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (conn != null) ...[
          Text(
            'Synced Repositories (${repos.length}) • ${conn.securityFindingsCount} security findings',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
        ],
        if (repos.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No GitHub repositories synced yet. Connect your GitHub account above to view progress, commits, CI workflows, and security checks.',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          ),
        ...repos.map(_buildRepoCard),
      ],
    );
  }

  Widget _buildRepoCard(PaiGitHubRepo r) {
    final scoreColor = r.securityScore >= 85
        ? const Color(0xFF10B981)
        : r.securityScore >= 65
            ? const Color(0xFFF59E0B)
            : const Color(0xFFEF4444);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    r.fullName,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: scoreColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: scoreColor),
                  ),
                  child: Text(
                    'Score ${r.securityScore}/100',
                    style: TextStyle(fontSize: 11, color: scoreColor, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${r.isPrivate ? 'Private' : 'Public'} • ${r.primaryLanguage} • Branch: ${r.defaultBranch} • CI: ${r.latestCiStatus}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 4),
            Text(
              'Open PRs: ${r.openPrsCount} • Open Issues: ${r.openIssuesCount} • Stars: ${r.starsCount}',
              style: const TextStyle(fontSize: 12),
            ),
            if (r.latestCommitMessage.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Latest (${r.latestCommitSha}): ${r.latestCommitMessage}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              'Security: ${r.securitySummary}',
              style: const TextStyle(fontSize: 12, color: Color(0xFFFBBF24)),
            ),
            if (r.dependabotOpenCount > 0 ||
                r.secretAlertCount > 0 ||
                r.exposedSensitiveFiles.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Dependabot: ${r.dependabotOpenCount} • Secret alerts: ${r.secretAlertCount}${r.exposedSensitiveFiles.isNotEmpty ? ' • Exposed: ${r.exposedSensitiveFiles}' : ''}',
                style: const TextStyle(fontSize: 11, color: Color(0xFFF87171)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChat() {
    final cmds = _bundle?.commands ?? [];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ActionChip(
                label: const Text('Audit repo security'),
                onPressed: () => _sendInstruction('Check security of my GitHub repositories'),
              ),
              ActionChip(
                label: const Text('Check progress & CI'),
                onPressed: () => _sendInstruction('Summarize GitHub repo progress and CI status'),
              ),
              ActionChip(
                label: const Text('Executive overview'),
                onPressed: () => _sendInstruction('Give me an overview of what needs attention'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (cmds.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'Ask PAI ASSISTANT about your connected repositories, open PRs, CI failures, or security vulnerabilities.',
                      style: TextStyle(color: Color(0xFF94A3B8)),
                    ),
                  ),
                ),
              ...cmds.map(
                (c) => Card(
                  child: ListTile(
                    title: Text(c.instruction),
                    subtitle: Text(
                      c.responseSummary ?? '${c.commandType} • ${c.status}',
                    ),
                    trailing: Chip(label: Text(c.status)),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Ask about your repos, progress, or security...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => _sendInstruction(),
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSecurity(PaiWorkspaceSnapshot? snap) {
    final alerts = _bundle?.securityAlerts ?? [];
    final paused = snap?.emergencyPaused ?? false;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: paused ? const Color(0xFF451A25) : const Color(0xFF131C31),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Emergency Autonomy Kill Switch',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        paused
                            ? 'AUTONOMOUS ACTIONS PAUSED'
                            : 'Controlled Automation Active',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                  ),
                  onPressed: _togglePause,
                  child: Text(paused ? 'Resume' : 'Pause All'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (alerts.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No active security findings yet. Connect and scan your GitHub repositories to inspect branch protection, exposed secrets, Dependabot alerts, and CI risks.',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          ),
        ...alerts.map(
          (s) => Card(
            child: ListTile(
              leading: const Icon(Icons.security, color: Color(0xFFEF4444)),
              title: Text('${s.eventType} (${s.severity})'),
              subtitle: Text('${s.summary}\nFix: ${s.recommendedRemediation}'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEffectProof(PaiWorkspaceSnapshot? snap) {
    final receipts = _bundle?.receipts ?? [];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'EffectProof Cryptographic Receipts',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (receipts.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Approve an action (or push from PAI Desktop) to generate independently verified SHA-256 / Ed25519 EffectProof receipts.',
              ),
            ),
          ),
        ...receipts.map(
          (r) => Card(
            child: ListTile(
              leading: Icon(
                r.verificationStatus == 'VERIFIED'
                    ? Icons.verified_user
                    : Icons.gpp_maybe,
                color: r.verificationStatus == 'VERIFIED'
                    ? const Color(0xFF10B981)
                    : const Color(0xFFF59E0B),
              ),
              title: Text(
                'Seq #${r.sequenceNumber} • ${r.targetResource} (${r.verificationStatus})',
              ),
              subtitle: Text(
                '${r.verificationNotes}\nChain: ${r.chainHash}',
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Private Workspace & Serverpod Host',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  'Workspace ID: ${snap?.organizationId ?? "authenticated-user"}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Connected host: ${_urlCtrl.text}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _signOut,
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign Out'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
