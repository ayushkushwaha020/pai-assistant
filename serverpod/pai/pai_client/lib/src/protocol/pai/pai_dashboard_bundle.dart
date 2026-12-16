/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:pai_client/src/protocol/protocol.dart' as _i2tbdxe9;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../pai/pai_approval_item.dart' as _ikhs81vy;
import '../pai/pai_effectproof_receipt.dart' as _iywwhutm;
import '../pai/pai_market_alert.dart' as _i5v1bj9w;
import '../pai/pai_mobile_command.dart' as _ixmo5hfz;
import '../pai/pai_security_alert.dart' as _i9v9y4ez;
import '../pai/pai_workspace_snapshot.dart' as _inp8b7p7;

abstract class PaiDashboardBundle
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaiDashboardBundle._({
    this.snapshot,
    required this.approvals,
    required this.receipts,
    required this.securityAlerts,
    required this.marketAlerts,
    required this.commands,
  });

  factory PaiDashboardBundle({
    _inp8b7p7.PaiWorkspaceSnapshot? snapshot,
    required List<_ikhs81vy.PaiApprovalItem> approvals,
    required List<_iywwhutm.PaiEffectProofReceipt> receipts,
    required List<_i9v9y4ez.PaiSecurityAlert> securityAlerts,
    required List<_i5v1bj9w.PaiMarketAlert> marketAlerts,
    required List<_ixmo5hfz.PaiMobileCommand> commands,
  }) = _PaiDashboardBundleImpl;

  factory PaiDashboardBundle.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaiDashboardBundle(
      snapshot: jsonSerialization['snapshot'] == null
          ? null
          : _i2tbdxe9.Protocol().deserialize<_inp8b7p7.PaiWorkspaceSnapshot>(
              jsonSerialization['snapshot'],
            ),
      approvals: _i2tbdxe9.Protocol()
          .deserialize<List<_ikhs81vy.PaiApprovalItem>>(
            jsonSerialization['approvals'],
          ),
      receipts: _i2tbdxe9.Protocol()
          .deserialize<List<_iywwhutm.PaiEffectProofReceipt>>(
            jsonSerialization['receipts'],
          ),
      securityAlerts: _i2tbdxe9.Protocol()
          .deserialize<List<_i9v9y4ez.PaiSecurityAlert>>(
            jsonSerialization['securityAlerts'],
          ),
      marketAlerts: _i2tbdxe9.Protocol()
          .deserialize<List<_i5v1bj9w.PaiMarketAlert>>(
            jsonSerialization['marketAlerts'],
          ),
      commands: _i2tbdxe9.Protocol()
          .deserialize<List<_ixmo5hfz.PaiMobileCommand>>(
            jsonSerialization['commands'],
          ),
    );
  }

  _inp8b7p7.PaiWorkspaceSnapshot? snapshot;

  List<_ikhs81vy.PaiApprovalItem> approvals;

  List<_iywwhutm.PaiEffectProofReceipt> receipts;

  List<_i9v9y4ez.PaiSecurityAlert> securityAlerts;

  List<_i5v1bj9w.PaiMarketAlert> marketAlerts;

  List<_ixmo5hfz.PaiMobileCommand> commands;

  /// Returns a shallow copy of this [PaiDashboardBundle]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaiDashboardBundle copyWith({
    _inp8b7p7.PaiWorkspaceSnapshot? snapshot =
        const _UndefinedPaiDashboardBundle$snapshot(),
    List<_ikhs81vy.PaiApprovalItem>? approvals,
    List<_iywwhutm.PaiEffectProofReceipt>? receipts,
    List<_i9v9y4ez.PaiSecurityAlert>? securityAlerts,
    List<_i5v1bj9w.PaiMarketAlert>? marketAlerts,
    List<_ixmo5hfz.PaiMobileCommand>? commands,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiDashboardBundle',
      if (snapshot != null) 'snapshot': snapshot?.toJson(),
      'approvals': approvals.toJson(valueToJson: (v) => v.toJson()),
      'receipts': receipts.toJson(valueToJson: (v) => v.toJson()),
      'securityAlerts': securityAlerts.toJson(valueToJson: (v) => v.toJson()),
      'marketAlerts': marketAlerts.toJson(valueToJson: (v) => v.toJson()),
      'commands': commands.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiDashboardBundle',
      if (snapshot != null) 'snapshot': snapshot?.toJsonForProtocol(),
      'approvals': approvals.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'receipts': receipts.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'securityAlerts': securityAlerts.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'marketAlerts': marketAlerts.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'commands': commands.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedPaiDashboardBundle$snapshot extends _isc.UndefinedSentinel
    implements _inp8b7p7.PaiWorkspaceSnapshot {
  const _UndefinedPaiDashboardBundle$snapshot();
}

class _PaiDashboardBundleImpl extends PaiDashboardBundle {
  _PaiDashboardBundleImpl({
    _inp8b7p7.PaiWorkspaceSnapshot? snapshot,
    required List<_ikhs81vy.PaiApprovalItem> approvals,
    required List<_iywwhutm.PaiEffectProofReceipt> receipts,
    required List<_i9v9y4ez.PaiSecurityAlert> securityAlerts,
    required List<_i5v1bj9w.PaiMarketAlert> marketAlerts,
    required List<_ixmo5hfz.PaiMobileCommand> commands,
  }) : super._(
         snapshot: snapshot,
         approvals: approvals,
         receipts: receipts,
         securityAlerts: securityAlerts,
         marketAlerts: marketAlerts,
         commands: commands,
       );

  /// Returns a shallow copy of this [PaiDashboardBundle]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaiDashboardBundle copyWith({
    _inp8b7p7.PaiWorkspaceSnapshot? snapshot =
        const _UndefinedPaiDashboardBundle$snapshot(),
    List<_ikhs81vy.PaiApprovalItem>? approvals,
    List<_iywwhutm.PaiEffectProofReceipt>? receipts,
    List<_i9v9y4ez.PaiSecurityAlert>? securityAlerts,
    List<_i5v1bj9w.PaiMarketAlert>? marketAlerts,
    List<_ixmo5hfz.PaiMobileCommand>? commands,
  }) {
    return PaiDashboardBundle(
      snapshot: snapshot is _isc.UndefinedSentinel
          ? this.snapshot?.copyWith()
          : snapshot,
      approvals:
          approvals ?? this.approvals.map((e0) => e0.copyWith()).toList(),
      receipts: receipts ?? this.receipts.map((e0) => e0.copyWith()).toList(),
      securityAlerts:
          securityAlerts ??
          this.securityAlerts.map((e0) => e0.copyWith()).toList(),
      marketAlerts:
          marketAlerts ?? this.marketAlerts.map((e0) => e0.copyWith()).toList(),
      commands: commands ?? this.commands.map((e0) => e0.copyWith()).toList(),
    );
  }
}
