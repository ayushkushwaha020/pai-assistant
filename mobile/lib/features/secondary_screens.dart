import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../providers/pai_state.dart';

class ApprovalsScreen extends StatelessWidget {
  final PaiStateProvider state;
  const ApprovalsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pending Approvals')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: state.approvals
            .map(
              (ap) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ap.reason, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('${ap.requestingAgent} • ${ap.targetResource} • ${ap.riskLevel} • ${ap.status}',
                          style: const TextStyle(fontSize: 12)),
                      if (ap.status == 'PENDING') ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: PaiTheme.verifiedGreen),
                              onPressed: () => state.decideApproval(ap.id, true),
                              child: const Text('Approve'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => state.decideApproval(ap.id, false),
                              child: const Text('Reject'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class EffectProofScreen extends StatelessWidget {
  final PaiStateProvider state;
  const EffectProofScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EffectProof Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: state.receipts
            .map(
              (r) => Card(
                child: ListTile(
                  leading: Icon(
                    r.verificationStatus == 'VERIFIED' ? Icons.verified_user : Icons.gpp_maybe,
                    color: r.verificationStatus == 'VERIFIED' ? PaiTheme.verifiedGreen : PaiTheme.approvalAmber,
                  ),
                  title: Text('Seq #${r.sequenceNumber} • ${r.targetResource} (${r.verificationStatus})'),
                  subtitle: Text('${r.verificationNotes}\nChain: ${r.chainHash.substring(0, 16)}...'),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class PairingScreen extends StatefulWidget {
  final PaiStateProvider state;
  const PairingScreen({super.key, required this.state});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  final _urlCtrl = TextEditingController(text: 'http://127.0.0.1:8742/api/v1');
  final _codeCtrl = TextEditingController();
  final _nonceCtrl = TextEditingController();
  final _nameCtrl = TextEditingController(text: 'Owner Android Phone');
  String? _status;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Device Pairing & Sync')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _urlCtrl, decoration: const InputDecoration(labelText: 'Desktop Gateway URL (LAN / VPN)')),
          const SizedBox(height: 10),
          TextField(controller: _codeCtrl, decoration: const InputDecoration(labelText: 'QR Pairing Code (PAI-XXXXXX)')),
          const SizedBox(height: 10),
          TextField(controller: _nonceCtrl, decoration: const InputDecoration(labelText: 'Challenge Nonce')),
          const SizedBox(height: 10),
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Device Name')),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              try {
                await widget.state.pair(
                  gatewayUrl: _urlCtrl.text.trim(),
                  pairingCode: _codeCtrl.text.trim(),
                  nonce: _nonceCtrl.text.trim(),
                  deviceName: _nameCtrl.text.trim(),
                );
                setState(() => _status = 'Paired successfully with scoped mobile credentials.');
              } catch (e) {
                setState(() => _status = 'Pairing error: $e');
              }
            },
            child: const Text('Complete Authenticated Pairing'),
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            Text(_status!),
          ],
        ],
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final PaiStateProvider state;
  final VoidCallback onOpenApprovals;
  final VoidCallback onOpenEffectProof;
  final VoidCallback onOpenPairing;

  const ProfileScreen({
    super.key,
    required this.state,
    required this.onOpenApprovals,
    required this.onOpenEffectProof,
    required this.onOpenPairing,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          leading: const Icon(Icons.verified_user, color: PaiTheme.verifiedGreen),
          title: const Text('EffectProof Assurance Reports'),
          onTap: onOpenEffectProof,
        ),
        ListTile(
          leading: const Icon(Icons.approval, color: PaiTheme.approvalAmber),
          title: const Text('Approval Center'),
          onTap: onOpenApprovals,
        ),
        ListTile(
          leading: const Icon(Icons.devices, color: PaiTheme.accentBlue),
          title: const Text('Paired Desktop Connection'),
          subtitle: Text(state.client.isPaired ? 'Device ID: ${state.client.session!.deviceId}' : 'Not paired'),
          onTap: onOpenPairing,
        ),
      ],
    );
  }
}
