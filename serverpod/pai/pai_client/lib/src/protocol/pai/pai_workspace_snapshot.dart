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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class PaiWorkspaceSnapshot
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaiWorkspaceSnapshot._({
    this.id,
    required this.organizationId,
    required this.organizationName,
    required this.delayedOrdersCount,
    required this.overdueInvoicesCount,
    required this.revenueAtRiskUsd,
    required this.openSecurityFindings,
    required this.activeMarketAlerts,
    required this.verifiedReceiptsCount,
    required this.effectProofChainIntact,
    required this.emergencyPaused,
    required this.lastSyncedAtIso,
  });

  factory PaiWorkspaceSnapshot({
    int? id,
    required String organizationId,
    required String organizationName,
    required int delayedOrdersCount,
    required int overdueInvoicesCount,
    required double revenueAtRiskUsd,
    required int openSecurityFindings,
    required int activeMarketAlerts,
    required int verifiedReceiptsCount,
    required bool effectProofChainIntact,
    required bool emergencyPaused,
    required String lastSyncedAtIso,
  }) = _PaiWorkspaceSnapshotImpl;

  factory PaiWorkspaceSnapshot.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PaiWorkspaceSnapshot(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as String,
      organizationName: jsonSerialization['organizationName'] as String,
      delayedOrdersCount: jsonSerialization['delayedOrdersCount'] as int,
      overdueInvoicesCount: jsonSerialization['overdueInvoicesCount'] as int,
      revenueAtRiskUsd: (jsonSerialization['revenueAtRiskUsd'] as num)
          .toDouble(),
      openSecurityFindings: jsonSerialization['openSecurityFindings'] as int,
      activeMarketAlerts: jsonSerialization['activeMarketAlerts'] as int,
      verifiedReceiptsCount: jsonSerialization['verifiedReceiptsCount'] as int,
      effectProofChainIntact: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['effectProofChainIntact'],
      ),
      emergencyPaused: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['emergencyPaused'],
      ),
      lastSyncedAtIso: jsonSerialization['lastSyncedAtIso'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String organizationId;

  String organizationName;

  int delayedOrdersCount;

  int overdueInvoicesCount;

  double revenueAtRiskUsd;

  int openSecurityFindings;

  int activeMarketAlerts;

  int verifiedReceiptsCount;

  bool effectProofChainIntact;

  bool emergencyPaused;

  String lastSyncedAtIso;

  /// Returns a shallow copy of this [PaiWorkspaceSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaiWorkspaceSnapshot copyWith({
    int? id,
    String? organizationId,
    String? organizationName,
    int? delayedOrdersCount,
    int? overdueInvoicesCount,
    double? revenueAtRiskUsd,
    int? openSecurityFindings,
    int? activeMarketAlerts,
    int? verifiedReceiptsCount,
    bool? effectProofChainIntact,
    bool? emergencyPaused,
    String? lastSyncedAtIso,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiWorkspaceSnapshot',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'delayedOrdersCount': delayedOrdersCount,
      'overdueInvoicesCount': overdueInvoicesCount,
      'revenueAtRiskUsd': revenueAtRiskUsd,
      'openSecurityFindings': openSecurityFindings,
      'activeMarketAlerts': activeMarketAlerts,
      'verifiedReceiptsCount': verifiedReceiptsCount,
      'effectProofChainIntact': effectProofChainIntact,
      'emergencyPaused': emergencyPaused,
      'lastSyncedAtIso': lastSyncedAtIso,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiWorkspaceSnapshot',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'delayedOrdersCount': delayedOrdersCount,
      'overdueInvoicesCount': overdueInvoicesCount,
      'revenueAtRiskUsd': revenueAtRiskUsd,
      'openSecurityFindings': openSecurityFindings,
      'activeMarketAlerts': activeMarketAlerts,
      'verifiedReceiptsCount': verifiedReceiptsCount,
      'effectProofChainIntact': effectProofChainIntact,
      'emergencyPaused': emergencyPaused,
      'lastSyncedAtIso': lastSyncedAtIso,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiWorkspaceSnapshotImpl extends PaiWorkspaceSnapshot {
  _PaiWorkspaceSnapshotImpl({
    int? id,
    required String organizationId,
    required String organizationName,
    required int delayedOrdersCount,
    required int overdueInvoicesCount,
    required double revenueAtRiskUsd,
    required int openSecurityFindings,
    required int activeMarketAlerts,
    required int verifiedReceiptsCount,
    required bool effectProofChainIntact,
    required bool emergencyPaused,
    required String lastSyncedAtIso,
  }) : super._(
         id: id,
         organizationId: organizationId,
         organizationName: organizationName,
         delayedOrdersCount: delayedOrdersCount,
         overdueInvoicesCount: overdueInvoicesCount,
         revenueAtRiskUsd: revenueAtRiskUsd,
         openSecurityFindings: openSecurityFindings,
         activeMarketAlerts: activeMarketAlerts,
         verifiedReceiptsCount: verifiedReceiptsCount,
         effectProofChainIntact: effectProofChainIntact,
         emergencyPaused: emergencyPaused,
         lastSyncedAtIso: lastSyncedAtIso,
       );

  /// Returns a shallow copy of this [PaiWorkspaceSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaiWorkspaceSnapshot copyWith({
    Object? id = _Undefined,
    String? organizationId,
    String? organizationName,
    int? delayedOrdersCount,
    int? overdueInvoicesCount,
    double? revenueAtRiskUsd,
    int? openSecurityFindings,
    int? activeMarketAlerts,
    int? verifiedReceiptsCount,
    bool? effectProofChainIntact,
    bool? emergencyPaused,
    String? lastSyncedAtIso,
  }) {
    return PaiWorkspaceSnapshot(
      id: id is int? ? id : this.id,
      organizationId: organizationId ?? this.organizationId,
      organizationName: organizationName ?? this.organizationName,
      delayedOrdersCount: delayedOrdersCount ?? this.delayedOrdersCount,
      overdueInvoicesCount: overdueInvoicesCount ?? this.overdueInvoicesCount,
      revenueAtRiskUsd: revenueAtRiskUsd ?? this.revenueAtRiskUsd,
      openSecurityFindings: openSecurityFindings ?? this.openSecurityFindings,
      activeMarketAlerts: activeMarketAlerts ?? this.activeMarketAlerts,
      verifiedReceiptsCount:
          verifiedReceiptsCount ?? this.verifiedReceiptsCount,
      effectProofChainIntact:
          effectProofChainIntact ?? this.effectProofChainIntact,
      emergencyPaused: emergencyPaused ?? this.emergencyPaused,
      lastSyncedAtIso: lastSyncedAtIso ?? this.lastSyncedAtIso,
    );
  }
}
