import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class CommandEndpoint extends Endpoint {
  Future<PaiMobileCommand> submitMobileInstruction(
    Session session,
    String organizationId,
    String instruction,
  ) async {
    final trimmed = instruction.trim();
    if (trimmed.isEmpty) {
      throw Exception('Instruction cannot be empty.');
    }
    final cmd = PaiMobileCommand(
      organizationId: organizationId,
      commandType: 'CHAT_INSTRUCTION',
      instruction: trimmed,
      status: 'QUEUED',
      createdAtIso: DateTime.now().toUtc().toIso8601String(),
    );
    return await PaiMobileCommand.db.insertRow(session, cmd);
  }

  Future<PaiWorkspaceSnapshot> toggleEmergencyPause(
    Session session,
    String organizationId,
    bool paused,
  ) async {
    final snap = await PaiWorkspaceSnapshot.db.findFirstRow(
      session,
      where: (t) => t.organizationId.equals(organizationId),
    );
    if (snap == null) {
      throw Exception('Workspace snapshot not initialized.');
    }
    snap.emergencyPaused = paused;
    snap.lastSyncedAtIso = DateTime.now().toUtc().toIso8601String();
    final updated = await PaiWorkspaceSnapshot.db.updateRow(session, snap);

    await PaiMobileCommand.db.insertRow(
      session,
      PaiMobileCommand(
        organizationId: organizationId,
        commandType: paused ? 'EMERGENCY_PAUSE' : 'RESUME_AUTONOMY',
        instruction: paused
            ? 'Owner triggered emergency autonomy pause from PAI MOBILE'
            : 'Owner resumed controlled autonomy from PAI MOBILE',
        status: 'QUEUED',
        createdAtIso: DateTime.now().toUtc().toIso8601String(),
      ),
    );
    return updated;
  }

  Future<List<PaiMobileCommand>> pollPendingCommands(
    Session session,
    String relaySecret,
    String organizationId,
  ) async {
    final configured = session.passwords['relaySecret'];
    if (configured != null && configured.isNotEmpty && relaySecret != configured) {
      throw Exception('Unauthorized Serverpod relay secret.');
    }
    return await PaiMobileCommand.db.find(
      session,
      where: (t) =>
          t.organizationId.equals(organizationId) & t.status.equals('QUEUED'),
      orderBy: (t) => t.id,
    );
  }

  Future<PaiMobileCommand> completeCommandFromDesktop(
    Session session,
    String relaySecret,
    int commandId,
    String responseSummary,
  ) async {
    final configured = session.passwords['relaySecret'];
    if (configured != null && configured.isNotEmpty && relaySecret != configured) {
      throw Exception('Unauthorized Serverpod relay secret.');
    }
    final cmd = await PaiMobileCommand.db.findById(session, commandId);
    if (cmd == null) {
      throw Exception('Command $commandId not found.');
    }
    cmd.status = 'COMPLETED';
    cmd.responseSummary = responseSummary;
    return await PaiMobileCommand.db.updateRow(session, cmd);
  }
}
