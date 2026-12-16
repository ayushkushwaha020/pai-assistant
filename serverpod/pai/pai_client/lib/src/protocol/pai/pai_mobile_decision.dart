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

abstract class PaiMobileDecision
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaiMobileDecision._({
    required this.externalId,
    required this.decision,
    required this.decidedBy,
  });

  factory PaiMobileDecision({
    required String externalId,
    required String decision,
    required String decidedBy,
  }) = _PaiMobileDecisionImpl;

  factory PaiMobileDecision.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaiMobileDecision(
      externalId: jsonSerialization['externalId'] as String,
      decision: jsonSerialization['decision'] as String,
      decidedBy: jsonSerialization['decidedBy'] as String,
    );
  }

  String externalId;

  String decision;

  String decidedBy;

  /// Returns a shallow copy of this [PaiMobileDecision]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaiMobileDecision copyWith({
    String? externalId,
    String? decision,
    String? decidedBy,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiMobileDecision',
      'externalId': externalId,
      'decision': decision,
      'decidedBy': decidedBy,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiMobileDecision',
      'externalId': externalId,
      'decision': decision,
      'decidedBy': decidedBy,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _PaiMobileDecisionImpl extends PaiMobileDecision {
  _PaiMobileDecisionImpl({
    required String externalId,
    required String decision,
    required String decidedBy,
  }) : super._(
         externalId: externalId,
         decision: decision,
         decidedBy: decidedBy,
       );

  /// Returns a shallow copy of this [PaiMobileDecision]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaiMobileDecision copyWith({
    String? externalId,
    String? decision,
    String? decidedBy,
  }) {
    return PaiMobileDecision(
      externalId: externalId ?? this.externalId,
      decision: decision ?? this.decision,
      decidedBy: decidedBy ?? this.decidedBy,
    );
  }
}
