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

abstract class PaiApprovalItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaiApprovalItem._({
    this.id,
    required this.externalId,
    required this.organizationId,
    required this.requestingAgent,
    required this.actionType,
    required this.targetResource,
    required this.reason,
    required this.riskLevel,
    required this.potentialImpact,
    required this.status,
    this.mobileDecision,
    this.decidedBy,
    required this.syncedBackToDesktop,
    required this.createdAtIso,
  });

  factory PaiApprovalItem({
    int? id,
    required String externalId,
    required String organizationId,
    required String requestingAgent,
    required String actionType,
    required String targetResource,
    required String reason,
    required String riskLevel,
    required String potentialImpact,
    required String status,
    String? mobileDecision,
    String? decidedBy,
    required bool syncedBackToDesktop,
    required String createdAtIso,
  }) = _PaiApprovalItemImpl;

  factory PaiApprovalItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaiApprovalItem(
      id: jsonSerialization['id'] as int?,
      externalId: jsonSerialization['externalId'] as String,
      organizationId: jsonSerialization['organizationId'] as String,
      requestingAgent: jsonSerialization['requestingAgent'] as String,
      actionType: jsonSerialization['actionType'] as String,
      targetResource: jsonSerialization['targetResource'] as String,
      reason: jsonSerialization['reason'] as String,
      riskLevel: jsonSerialization['riskLevel'] as String,
      potentialImpact: jsonSerialization['potentialImpact'] as String,
      status: jsonSerialization['status'] as String,
      mobileDecision: jsonSerialization['mobileDecision'] as String?,
      decidedBy: jsonSerialization['decidedBy'] as String?,
      syncedBackToDesktop: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['syncedBackToDesktop'],
      ),
      createdAtIso: jsonSerialization['createdAtIso'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String externalId;

  String organizationId;

  String requestingAgent;

  String actionType;

  String targetResource;

  String reason;

  String riskLevel;

  String potentialImpact;

  String status;

  String? mobileDecision;

  String? decidedBy;

  bool syncedBackToDesktop;

  String createdAtIso;

  /// Returns a shallow copy of this [PaiApprovalItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaiApprovalItem copyWith({
    int? id,
    String? externalId,
    String? organizationId,
    String? requestingAgent,
    String? actionType,
    String? targetResource,
    String? reason,
    String? riskLevel,
    String? potentialImpact,
    String? status,
    String? mobileDecision,
    String? decidedBy,
    bool? syncedBackToDesktop,
    String? createdAtIso,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiApprovalItem',
      if (id != null) 'id': id,
      'externalId': externalId,
      'organizationId': organizationId,
      'requestingAgent': requestingAgent,
      'actionType': actionType,
      'targetResource': targetResource,
      'reason': reason,
      'riskLevel': riskLevel,
      'potentialImpact': potentialImpact,
      'status': status,
      if (mobileDecision != null) 'mobileDecision': mobileDecision,
      if (decidedBy != null) 'decidedBy': decidedBy,
      'syncedBackToDesktop': syncedBackToDesktop,
      'createdAtIso': createdAtIso,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiApprovalItem',
      if (id != null) 'id': id,
      'externalId': externalId,
      'organizationId': organizationId,
      'requestingAgent': requestingAgent,
      'actionType': actionType,
      'targetResource': targetResource,
      'reason': reason,
      'riskLevel': riskLevel,
      'potentialImpact': potentialImpact,
      'status': status,
      if (mobileDecision != null) 'mobileDecision': mobileDecision,
      if (decidedBy != null) 'decidedBy': decidedBy,
      'syncedBackToDesktop': syncedBackToDesktop,
      'createdAtIso': createdAtIso,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiApprovalItemImpl extends PaiApprovalItem {
  _PaiApprovalItemImpl({
    int? id,
    required String externalId,
    required String organizationId,
    required String requestingAgent,
    required String actionType,
    required String targetResource,
    required String reason,
    required String riskLevel,
    required String potentialImpact,
    required String status,
    String? mobileDecision,
    String? decidedBy,
    required bool syncedBackToDesktop,
    required String createdAtIso,
  }) : super._(
         id: id,
         externalId: externalId,
         organizationId: organizationId,
         requestingAgent: requestingAgent,
         actionType: actionType,
         targetResource: targetResource,
         reason: reason,
         riskLevel: riskLevel,
         potentialImpact: potentialImpact,
         status: status,
         mobileDecision: mobileDecision,
         decidedBy: decidedBy,
         syncedBackToDesktop: syncedBackToDesktop,
         createdAtIso: createdAtIso,
       );

  /// Returns a shallow copy of this [PaiApprovalItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaiApprovalItem copyWith({
    Object? id = _Undefined,
    String? externalId,
    String? organizationId,
    String? requestingAgent,
    String? actionType,
    String? targetResource,
    String? reason,
    String? riskLevel,
    String? potentialImpact,
    String? status,
    Object? mobileDecision = _Undefined,
    Object? decidedBy = _Undefined,
    bool? syncedBackToDesktop,
    String? createdAtIso,
  }) {
    return PaiApprovalItem(
      id: id is int? ? id : this.id,
      externalId: externalId ?? this.externalId,
      organizationId: organizationId ?? this.organizationId,
      requestingAgent: requestingAgent ?? this.requestingAgent,
      actionType: actionType ?? this.actionType,
      targetResource: targetResource ?? this.targetResource,
      reason: reason ?? this.reason,
      riskLevel: riskLevel ?? this.riskLevel,
      potentialImpact: potentialImpact ?? this.potentialImpact,
      status: status ?? this.status,
      mobileDecision: mobileDecision is String?
          ? mobileDecision
          : this.mobileDecision,
      decidedBy: decidedBy is String? ? decidedBy : this.decidedBy,
      syncedBackToDesktop: syncedBackToDesktop ?? this.syncedBackToDesktop,
      createdAtIso: createdAtIso ?? this.createdAtIso,
    );
  }
}
