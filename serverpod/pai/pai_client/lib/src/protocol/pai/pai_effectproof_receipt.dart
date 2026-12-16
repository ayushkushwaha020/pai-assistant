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

abstract class PaiEffectProofReceipt
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaiEffectProofReceipt._({
    this.id,
    required this.externalId,
    required this.sequenceNumber,
    required this.organizationId,
    required this.requestingAgent,
    required this.targetResource,
    required this.verificationStatus,
    required this.verificationNotes,
    required this.evidenceHash,
    required this.chainHash,
    required this.signatureB64,
    required this.timestampIso,
  });

  factory PaiEffectProofReceipt({
    int? id,
    required String externalId,
    required int sequenceNumber,
    required String organizationId,
    required String requestingAgent,
    required String targetResource,
    required String verificationStatus,
    required String verificationNotes,
    required String evidenceHash,
    required String chainHash,
    required String signatureB64,
    required String timestampIso,
  }) = _PaiEffectProofReceiptImpl;

  factory PaiEffectProofReceipt.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PaiEffectProofReceipt(
      id: jsonSerialization['id'] as int?,
      externalId: jsonSerialization['externalId'] as String,
      sequenceNumber: jsonSerialization['sequenceNumber'] as int,
      organizationId: jsonSerialization['organizationId'] as String,
      requestingAgent: jsonSerialization['requestingAgent'] as String,
      targetResource: jsonSerialization['targetResource'] as String,
      verificationStatus: jsonSerialization['verificationStatus'] as String,
      verificationNotes: jsonSerialization['verificationNotes'] as String,
      evidenceHash: jsonSerialization['evidenceHash'] as String,
      chainHash: jsonSerialization['chainHash'] as String,
      signatureB64: jsonSerialization['signatureB64'] as String,
      timestampIso: jsonSerialization['timestampIso'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String externalId;

  int sequenceNumber;

  String organizationId;

  String requestingAgent;

  String targetResource;

  String verificationStatus;

  String verificationNotes;

  String evidenceHash;

  String chainHash;

  String signatureB64;

  String timestampIso;

  /// Returns a shallow copy of this [PaiEffectProofReceipt]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaiEffectProofReceipt copyWith({
    int? id,
    String? externalId,
    int? sequenceNumber,
    String? organizationId,
    String? requestingAgent,
    String? targetResource,
    String? verificationStatus,
    String? verificationNotes,
    String? evidenceHash,
    String? chainHash,
    String? signatureB64,
    String? timestampIso,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiEffectProofReceipt',
      if (id != null) 'id': id,
      'externalId': externalId,
      'sequenceNumber': sequenceNumber,
      'organizationId': organizationId,
      'requestingAgent': requestingAgent,
      'targetResource': targetResource,
      'verificationStatus': verificationStatus,
      'verificationNotes': verificationNotes,
      'evidenceHash': evidenceHash,
      'chainHash': chainHash,
      'signatureB64': signatureB64,
      'timestampIso': timestampIso,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiEffectProofReceipt',
      if (id != null) 'id': id,
      'externalId': externalId,
      'sequenceNumber': sequenceNumber,
      'organizationId': organizationId,
      'requestingAgent': requestingAgent,
      'targetResource': targetResource,
      'verificationStatus': verificationStatus,
      'verificationNotes': verificationNotes,
      'evidenceHash': evidenceHash,
      'chainHash': chainHash,
      'signatureB64': signatureB64,
      'timestampIso': timestampIso,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiEffectProofReceiptImpl extends PaiEffectProofReceipt {
  _PaiEffectProofReceiptImpl({
    int? id,
    required String externalId,
    required int sequenceNumber,
    required String organizationId,
    required String requestingAgent,
    required String targetResource,
    required String verificationStatus,
    required String verificationNotes,
    required String evidenceHash,
    required String chainHash,
    required String signatureB64,
    required String timestampIso,
  }) : super._(
         id: id,
         externalId: externalId,
         sequenceNumber: sequenceNumber,
         organizationId: organizationId,
         requestingAgent: requestingAgent,
         targetResource: targetResource,
         verificationStatus: verificationStatus,
         verificationNotes: verificationNotes,
         evidenceHash: evidenceHash,
         chainHash: chainHash,
         signatureB64: signatureB64,
         timestampIso: timestampIso,
       );

  /// Returns a shallow copy of this [PaiEffectProofReceipt]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaiEffectProofReceipt copyWith({
    Object? id = _Undefined,
    String? externalId,
    int? sequenceNumber,
    String? organizationId,
    String? requestingAgent,
    String? targetResource,
    String? verificationStatus,
    String? verificationNotes,
    String? evidenceHash,
    String? chainHash,
    String? signatureB64,
    String? timestampIso,
  }) {
    return PaiEffectProofReceipt(
      id: id is int? ? id : this.id,
      externalId: externalId ?? this.externalId,
      sequenceNumber: sequenceNumber ?? this.sequenceNumber,
      organizationId: organizationId ?? this.organizationId,
      requestingAgent: requestingAgent ?? this.requestingAgent,
      targetResource: targetResource ?? this.targetResource,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationNotes: verificationNotes ?? this.verificationNotes,
      evidenceHash: evidenceHash ?? this.evidenceHash,
      chainHash: chainHash ?? this.chainHash,
      signatureB64: signatureB64 ?? this.signatureB64,
      timestampIso: timestampIso ?? this.timestampIso,
    );
  }
}
