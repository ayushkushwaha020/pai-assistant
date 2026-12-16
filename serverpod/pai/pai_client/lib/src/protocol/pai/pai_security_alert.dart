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

abstract class PaiSecurityAlert
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaiSecurityAlert._({
    this.id,
    required this.externalId,
    required this.organizationId,
    required this.eventType,
    required this.severity,
    required this.summary,
    required this.recommendedRemediation,
    required this.timestampIso,
  });

  factory PaiSecurityAlert({
    int? id,
    required String externalId,
    required String organizationId,
    required String eventType,
    required String severity,
    required String summary,
    required String recommendedRemediation,
    required String timestampIso,
  }) = _PaiSecurityAlertImpl;

  factory PaiSecurityAlert.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaiSecurityAlert(
      id: jsonSerialization['id'] as int?,
      externalId: jsonSerialization['externalId'] as String,
      organizationId: jsonSerialization['organizationId'] as String,
      eventType: jsonSerialization['eventType'] as String,
      severity: jsonSerialization['severity'] as String,
      summary: jsonSerialization['summary'] as String,
      recommendedRemediation:
          jsonSerialization['recommendedRemediation'] as String,
      timestampIso: jsonSerialization['timestampIso'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String externalId;

  String organizationId;

  String eventType;

  String severity;

  String summary;

  String recommendedRemediation;

  String timestampIso;

  /// Returns a shallow copy of this [PaiSecurityAlert]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaiSecurityAlert copyWith({
    int? id,
    String? externalId,
    String? organizationId,
    String? eventType,
    String? severity,
    String? summary,
    String? recommendedRemediation,
    String? timestampIso,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiSecurityAlert',
      if (id != null) 'id': id,
      'externalId': externalId,
      'organizationId': organizationId,
      'eventType': eventType,
      'severity': severity,
      'summary': summary,
      'recommendedRemediation': recommendedRemediation,
      'timestampIso': timestampIso,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiSecurityAlert',
      if (id != null) 'id': id,
      'externalId': externalId,
      'organizationId': organizationId,
      'eventType': eventType,
      'severity': severity,
      'summary': summary,
      'recommendedRemediation': recommendedRemediation,
      'timestampIso': timestampIso,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiSecurityAlertImpl extends PaiSecurityAlert {
  _PaiSecurityAlertImpl({
    int? id,
    required String externalId,
    required String organizationId,
    required String eventType,
    required String severity,
    required String summary,
    required String recommendedRemediation,
    required String timestampIso,
  }) : super._(
         id: id,
         externalId: externalId,
         organizationId: organizationId,
         eventType: eventType,
         severity: severity,
         summary: summary,
         recommendedRemediation: recommendedRemediation,
         timestampIso: timestampIso,
       );

  /// Returns a shallow copy of this [PaiSecurityAlert]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaiSecurityAlert copyWith({
    Object? id = _Undefined,
    String? externalId,
    String? organizationId,
    String? eventType,
    String? severity,
    String? summary,
    String? recommendedRemediation,
    String? timestampIso,
  }) {
    return PaiSecurityAlert(
      id: id is int? ? id : this.id,
      externalId: externalId ?? this.externalId,
      organizationId: organizationId ?? this.organizationId,
      eventType: eventType ?? this.eventType,
      severity: severity ?? this.severity,
      summary: summary ?? this.summary,
      recommendedRemediation:
          recommendedRemediation ?? this.recommendedRemediation,
      timestampIso: timestampIso ?? this.timestampIso,
    );
  }
}
