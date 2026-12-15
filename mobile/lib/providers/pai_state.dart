import 'package:flutter/foundation.dart';
import '../models/pai_models.dart';
import '../services/pai_gateway_client.dart';

class PaiStateProvider extends ChangeNotifier {
  final PaiGatewayClient client = PaiGatewayClient();

  bool desktopOnline = false;
  bool emergencyPaused = false;
  bool isStale = false;
  DateTime? lastSyncAt;
  String? errorMessage;

  Map<String, dynamic> summary = {};
  Map<String, dynamic> security = {};
  Map<String, dynamic> market = {};
  List<ApprovalItem> approvals = [];
  List<EffectProofSummaryItem> receipts = [];
  List<dynamic> agentRuns = [];
  List<dynamic> notifications = [];
  List<Map<String, String>> chatMessages = [];

  Future<void> pair({
    required String gatewayUrl,
    required String pairingCode,
    required String nonce,
    required String deviceName,
  }) async {
    errorMessage = null;
    await client.pairWithDesktop(
      gatewayUrl: gatewayUrl,
      pairingCode: pairingCode,
      nonce: nonce,
      deviceName: deviceName,
    );
    await syncAll();
  }

  Future<void> syncAll() async {
    if (!client.isPaired) return;
    try {
      final results = await Future.wait([
        client.getReportsSummary(),
        client.getSecurityEvents(),
        client.getMarketAlerts(),
        client.getApprovals(),
        client.getEffectProof(),
        client.getAgentRuns(),
        client.getSyncStatus(),
      ]);
      summary = results[0] as Map<String, dynamic>;
      security = results[1] as Map<String, dynamic>;
      market = results[2] as Map<String, dynamic>;
      approvals = (results[3] as List<dynamic>)
          .map((e) => ApprovalItem.fromJson(e as Map<String, dynamic>))
          .toList();
      final epMap = results[4] as Map<String, dynamic>;
      receipts = ((epMap['receipts'] as List<dynamic>?) ?? [])
          .map((e) => EffectProofSummaryItem.fromJson(e as Map<String, dynamic>))
          .toList();
      agentRuns = results[5] as List<dynamic>;
      final syncMap = results[6] as Map<String, dynamic>;
      notifications = (syncMap['notifications'] as List<dynamic>?) ?? [];

      desktopOnline = true;
      isStale = false;
      lastSyncAt = DateTime.now();
      errorMessage = null;
    } catch (err) {
      desktopOnline = false;
      isStale = lastSyncAt != null;
      errorMessage = err.toString();
    }
    notifyListeners();
  }

  Future<void> sendChat(String text) async {
    chatMessages.add({'role': 'user', 'content': text});
    notifyListeners();
    try {
      final resp = await client.sendInstruction(text);
      chatMessages.add({
        'role': 'assistant',
        'content': resp['reply']?.toString() ?? 'Completed',
      });
      await syncAll();
    } catch (err) {
      chatMessages.add({'role': 'error', 'content': err.toString()});
      notifyListeners();
    }
  }

  Future<void> decideApproval(String id, bool approve) async {
    await client.decideApproval(id, approve);
    await syncAll();
  }

  Future<void> togglePause() async {
    emergencyPaused = !emergencyPaused;
    await client.toggleEmergencyPause(emergencyPaused);
    await syncAll();
  }
}
