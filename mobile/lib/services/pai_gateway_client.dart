import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pai_models.dart';

class PaiGatewayClient {
  PairedSession? session;

  bool get isPaired => session != null && session!.accessToken.isNotEmpty;

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        if (session != null) 'Authorization': 'Bearer ${session!.accessToken}',
      };

  Future<PairedSession> pairWithDesktop({
    required String gatewayUrl,
    required String pairingCode,
    required String nonce,
    required String deviceName,
    String connectionMode = 'LOCAL_NETWORK',
  }) async {
    final uri = Uri.parse('$gatewayUrl/devices/pair');
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'pairing_code': pairingCode,
        'nonce': nonce,
        'device_name': deviceName,
        'platform': 'android',
        'connection_mode': connectionMode,
      }),
    );
    if (resp.statusCode >= 400) {
      throw Exception('Pairing failed (${resp.statusCode}): ${resp.body}');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    session = PairedSession(
      deviceId: data['device_id'] as String,
      deviceSecret: data['device_secret'] as String,
      accessToken: data['access_token'] as String,
      gatewayUrl: gatewayUrl,
      scopes: List<String>.from(data['granted_scopes'] ?? []),
    );
    return session!;
  }

  Future<void> refreshToken() async {
    final s = session;
    if (s == null) throw Exception('Not paired');
    s.replayCounter += 1;
    final resp = await http.post(
      Uri.parse('${s.gatewayUrl}/devices/refresh'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'device_id': s.deviceId,
        'device_secret': s.deviceSecret,
        'replay_counter': s.replayCounter,
      }),
    );
    if (resp.statusCode >= 400) {
      throw Exception('Token refresh denied: ${resp.body}');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    session = PairedSession(
      deviceId: s.deviceId,
      deviceSecret: s.deviceSecret,
      accessToken: data['access_token'] as String,
      gatewayUrl: s.gatewayUrl,
      scopes: List<String>.from(data['granted_scopes'] ?? s.scopes),
      replayCounter: s.replayCounter,
    );
  }

  Future<Map<String, dynamic>> getReportsSummary() async => _get('/reports/summary');
  Future<Map<String, dynamic>> getSecurityEvents() async => _get('/security/events');
  Future<Map<String, dynamic>> getMarketAlerts() async => _get('/market/alerts');
  Future<Map<String, dynamic>> getSyncStatus() async => _get('/sync/status');
  Future<Map<String, dynamic>> getEffectProof() async => _get('/effectproof/receipts');
  Future<List<dynamic>> getApprovals() async => _getList('/approvals');
  Future<List<dynamic>> getAgentRuns() async => _getList('/agent-runs');

  Future<Map<String, dynamic>> sendInstruction(String instruction) async =>
      _post('/chat', {'instruction': instruction, 'workspace_scope': 'BUSINESS'});

  Future<Map<String, dynamic>> decideApproval(String id, bool approve) async =>
      _post('/approvals/$id/${approve ? 'approve' : 'reject'}', {'comment': 'Decided via PAI MOBILE'});

  Future<Map<String, dynamic>> toggleEmergencyPause(bool paused) async =>
      _patch('/settings', {'emergency_paused': paused});

  Future<Map<String, dynamic>> _get(String path) async {
    final s = session;
    if (s == null) throw Exception('Desktop not paired');
    final resp = await http.get(Uri.parse('${s.gatewayUrl}$path'), headers: _headers());
    if (resp.statusCode == 401) throw Exception('SESSION_REVOKED_OR_EXPIRED');
    if (resp.statusCode >= 400) throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> _getList(String path) async {
    final s = session;
    if (s == null) throw Exception('Desktop not paired');
    final resp = await http.get(Uri.parse('${s.gatewayUrl}$path'), headers: _headers());
    if (resp.statusCode == 401) throw Exception('SESSION_REVOKED_OR_EXPIRED');
    if (resp.statusCode >= 400) throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
    return jsonDecode(resp.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final s = session;
    if (s == null) throw Exception('Desktop not paired');
    final resp = await http.post(
      Uri.parse('${s.gatewayUrl}$path'),
      headers: _headers(),
      body: jsonEncode(body),
    );
    if (resp.statusCode == 401) throw Exception('SESSION_REVOKED_OR_EXPIRED');
    if (resp.statusCode >= 400) throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _patch(String path, Map<String, dynamic> body) async {
    final s = session;
    if (s == null) throw Exception('Desktop not paired');
    final resp = await http.patch(
      Uri.parse('${s.gatewayUrl}$path'),
      headers: _headers(),
      body: jsonEncode(body),
    );
    if (resp.statusCode == 401) throw Exception('SESSION_REVOKED_OR_EXPIRED');
    if (resp.statusCode >= 400) throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }
}
