import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../providers/pai_state.dart';

class HomeScreen extends StatelessWidget {
  final PaiStateProvider state;
  final VoidCallback onOpenApprovals;
  final VoidCallback onOpenPairing;

  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenApprovals,
    required this.onOpenPairing,
  });

  @override
  Widget build(BuildContext context) {
    final biz = (state.summary['business_summary'] as Map<String, dynamic>?) ?? {};
    final pendingCount = state.approvals.where((a) => a.status == 'PENDING').length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!state.client.isPaired)
          Card(
            child: ListTile(
              leading: const Icon(Icons.qr_code_scanner, color: PaiTheme.accentBlue),
              title: const Text('Pair with PAI Desktop'),
              subtitle: const Text('Scan desktop QR code over LAN or VPN to connect.'),
              trailing: ElevatedButton(
                onPressed: onOpenPairing,
                child: const Text('Pair'),
              ),
            ),
          ),
        if (state.isStale && state.lastSyncAt != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PaiTheme.approvalAmber.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: PaiTheme.approvalAmber.withValues(alpha: 0.4)),
            ),
            child: Text(
              'Desktop offline — showing cached data (last sync: ${state.lastSyncAt!.toLocal()}).',
              style: const TextStyle(color: PaiTheme.approvalAmber, fontSize: 12),
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nova Commerce Health', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('Delayed Orders: ${biz['delayed_orders'] ?? 0} • Overdue Invoices: ${biz['overdue_invoices'] ?? 0}'),
                Text('Revenue at Risk: \$${biz['delayed_revenue_at_risk_usd'] ?? 0}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.pending_actions, color: PaiTheme.approvalAmber),
            title: Text('Pending Approvals ($pendingCount)'),
            subtitle: const Text('Authorize or reject Level-2/3 desktop proposals.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: onOpenApprovals,
          ),
        ),
        const SizedBox(height: 12),
        const Text('Notifications', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ...state.notifications.take(5).map(
              (n) => Card(
                child: ListTile(
                  title: Text((n['title'] ?? '').toString(), style: const TextStyle(fontSize: 13)),
                  subtitle: Text((n['body'] ?? '').toString(), style: const TextStyle(fontSize: 12)),
                ),
              ),
            ),
      ],
    );
  }
}

class ChatScreen extends StatefulWidget {
  final PaiStateProvider state;
  const ChatScreen({super.key, required this.state});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: widget.state.chatMessages.length,
            itemBuilder: (_, idx) {
              final m = widget.state.chatMessages[idx];
              final isUser = m['role'] == 'user';
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isUser ? PaiTheme.accentBlue.withValues(alpha: 0.25) : PaiTheme.bgSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: PaiTheme.borderSubtle),
                  ),
                  child: Text(m['content'] ?? '', style: const TextStyle(fontSize: 13)),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  decoration: const InputDecoration(
                    hintText: 'Instruct PAI Desktop...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () {
                  final txt = _ctrl.text.trim();
                  if (txt.isEmpty) return;
                  _ctrl.clear();
                  widget.state.sendChat(txt);
                },
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class InsightsScreen extends StatelessWidget {
  final PaiStateProvider state;
  const InsightsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final obs = (state.market['observations'] as List<dynamic>?) ?? [];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Market & Competitor Alerts', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        ...obs.map(
          (o) => Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text((o['competitor_name'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text((o['detected_change'] ?? '').toString()),
                  const SizedBox(height: 6),
                  Text('Uncertainty: ${o['uncertainty'] ?? ''}', style: const TextStyle(fontSize: 11, color: Colors.amber)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SecurityScreen extends StatelessWidget {
  final PaiStateProvider state;
  const SecurityScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final vulns = (state.security['vulnerabilities'] as List<dynamic>?) ?? [];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: PaiTheme.securityRed.withValues(alpha: 0.14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text('Emergency Autonomy Kill Switch', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: PaiTheme.securityRed),
                  onPressed: state.togglePause,
                  child: Text(state.emergencyPaused ? 'Resume' : 'Pause All'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...vulns.map(
          (v) => Card(
            child: ListTile(
              leading: const Icon(Icons.security, color: PaiTheme.securityRed),
              title: Text((v['vulnerability_name'] ?? '').toString()),
              subtitle: Text('${v['severity']} • ${v['status']}\n${v['evidence']}'),
            ),
          ),
        ),
      ],
    );
  }
}
