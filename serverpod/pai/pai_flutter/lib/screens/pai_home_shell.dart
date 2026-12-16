// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:pai_client/pai_client.dart';
import '../client.dart';

class PaiHomeShell extends StatefulWidget {
  const PaiHomeShell({super.key, this.initialBundle});

  final PaiDashboardBundle? initialBundle;

  @override
  State<PaiHomeShell> createState() => _PaiHomeShellState();
}

class _PaiHomeShellState extends State<PaiHomeShell> {
  static const String _orgId = 'org-nova-commerce';

  int _tabIndex = 0;
  bool _loading = false;
  String? _error;
  PaiDashboardBundle? _bundle;
  final TextEditingController _chatCtrl = TextEditingController();
  final TextEditingController _urlCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bundle = widget.initialBundle;
    _urlCtrl.text = client.host;
    if (_bundle == null) {
      _refresh();
    }
  }

  @override
  void dispose() {
    _chatCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final b = await client.governance.getDashboardBundle(_orgId);
      if (!mounted) return;
      setState(() => _bundle = b);
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = 'Serverpod connection unavailable: $err');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _decideApproval(String externalId, String decision) async {
    try {
      await client.governance.decideApprovalFromMobile(
        externalId,
        decision,
        'mobile:pai_flutter',
      );
      await _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Submitted $decision to Serverpod relay')),
      );
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $err')),
      );
    }
  }

  Future<void> _sendInstruction() async {
    final text = _chatCtrl.text.trim();
    if (text.isEmpty) return;
    _chatCtrl.clear();
    try {
      await client.command.submitMobileInstruction(_orgId, text);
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
      await client.command.toggleEmergencyPause(_orgId, paused);
      await _refresh();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kill switch failed: $err')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final snap = _bundle?.snapshot;
    final approvals = _bundle?.approvals ?? [];
    final pendingCount = approvals.where((a) => a.status == 'PENDING').length;

    final pages = [
      _buildHome(snap, approvals),
      _buildChat(),
      _buildInsights(),
      _buildSecurity(snap),
      _buildProfile(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('PAI ASSISTANT • Mobile'),
        actions: [
          if (_loading)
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
              tooltip: 'Sync with Serverpod',
              onPressed: _refresh,
              icon: const Icon(Icons.sync),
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
            icon: Icon(Icons.chat_bubble_outline),
            label: 'AI Chat',
          ),
          const NavigationDestination(
            icon: Icon(Icons.trending_up),
            label: 'Insights',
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
    List<PaiApprovalItem> approvals,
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
                Text(
                  snap?.organizationName ?? 'Nova Commerce',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Delayed Orders: ${snap?.delayedOrdersCount ?? 0}  •  Overdue Invoices: ${snap?.overdueInvoicesCount ?? 0}',
                ),
                const SizedBox(height: 4),
                Text(
                  'Revenue at Risk: \$${(snap?.revenueAtRiskUsd ?? 0).toStringAsFixed(0)}  •  Verified Receipts: ${snap?.verifiedReceiptsCount ?? 0}',
                ),
                const SizedBox(height: 8),
                Text(
                  'Last Sync: ${snap?.lastSyncedAtIso ?? 'Awaiting Serverpod connection'}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Approval Queue (Serverpod Relay)',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (approvals.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No pending approvals synced yet.'),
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
      ],
    );
  }

  Widget _buildChat() {
    final cmds = _bundle?.commands ?? [];
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Remote Instructions (Executed on Desktop Ollama)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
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
                    hintText: 'Send instruction via Serverpod...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _sendInstruction,
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInsights() {
    final alerts = _bundle?.marketAlerts ?? [];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Market Intelligence Alerts',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        ...alerts.map(
          (m) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.competitorName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(m.detectedChange),
                  const SizedBox(height: 6),
                  Text(
                    'Uncertainty: ${m.uncertainty}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFFF59E0B)),
                  ),
                ],
              ),
            ),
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

  Widget _buildProfile() {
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
                'Push from PAI Desktop (Device Sync -> Push Snapshot) to inspect signed receipts.',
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
                  'Serverpod Endpoint Host',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  'Connected host: ${_urlCtrl.text}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Build with --dart-define=SERVER_URL=https://<your-app>.api.serverpod.space/ for Serverpod Cloud.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
