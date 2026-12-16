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

abstract class PaiMarketAlert
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaiMarketAlert._({
    this.id,
    required this.externalId,
    required this.organizationId,
    required this.competitorName,
    required this.detectedChange,
    required this.confidenceLevel,
    required this.uncertainty,
    required this.suggestedAction,
    required this.sourceUrl,
  });

  factory PaiMarketAlert({
    int? id,
    required String externalId,
    required String organizationId,
    required String competitorName,
    required String detectedChange,
    required String confidenceLevel,
    required String uncertainty,
    required String suggestedAction,
    required String sourceUrl,
  }) = _PaiMarketAlertImpl;

  factory PaiMarketAlert.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaiMarketAlert(
      id: jsonSerialization['id'] as int?,
      externalId: jsonSerialization['externalId'] as String,
      organizationId: jsonSerialization['organizationId'] as String,
      competitorName: jsonSerialization['competitorName'] as String,
      detectedChange: jsonSerialization['detectedChange'] as String,
      confidenceLevel: jsonSerialization['confidenceLevel'] as String,
      uncertainty: jsonSerialization['uncertainty'] as String,
      suggestedAction: jsonSerialization['suggestedAction'] as String,
      sourceUrl: jsonSerialization['sourceUrl'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String externalId;

  String organizationId;

  String competitorName;

  String detectedChange;

  String confidenceLevel;

  String uncertainty;

  String suggestedAction;

  String sourceUrl;

  /// Returns a shallow copy of this [PaiMarketAlert]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaiMarketAlert copyWith({
    int? id,
    String? externalId,
    String? organizationId,
    String? competitorName,
    String? detectedChange,
    String? confidenceLevel,
    String? uncertainty,
    String? suggestedAction,
    String? sourceUrl,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiMarketAlert',
      if (id != null) 'id': id,
      'externalId': externalId,
      'organizationId': organizationId,
      'competitorName': competitorName,
      'detectedChange': detectedChange,
      'confidenceLevel': confidenceLevel,
      'uncertainty': uncertainty,
      'suggestedAction': suggestedAction,
      'sourceUrl': sourceUrl,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiMarketAlert',
      if (id != null) 'id': id,
      'externalId': externalId,
      'organizationId': organizationId,
      'competitorName': competitorName,
      'detectedChange': detectedChange,
      'confidenceLevel': confidenceLevel,
      'uncertainty': uncertainty,
      'suggestedAction': suggestedAction,
      'sourceUrl': sourceUrl,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiMarketAlertImpl extends PaiMarketAlert {
  _PaiMarketAlertImpl({
    int? id,
    required String externalId,
    required String organizationId,
    required String competitorName,
    required String detectedChange,
    required String confidenceLevel,
    required String uncertainty,
    required String suggestedAction,
    required String sourceUrl,
  }) : super._(
         id: id,
         externalId: externalId,
         organizationId: organizationId,
         competitorName: competitorName,
         detectedChange: detectedChange,
         confidenceLevel: confidenceLevel,
         uncertainty: uncertainty,
         suggestedAction: suggestedAction,
         sourceUrl: sourceUrl,
       );

  /// Returns a shallow copy of this [PaiMarketAlert]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaiMarketAlert copyWith({
    Object? id = _Undefined,
    String? externalId,
    String? organizationId,
    String? competitorName,
    String? detectedChange,
    String? confidenceLevel,
    String? uncertainty,
    String? suggestedAction,
    String? sourceUrl,
  }) {
    return PaiMarketAlert(
      id: id is int? ? id : this.id,
      externalId: externalId ?? this.externalId,
      organizationId: organizationId ?? this.organizationId,
      competitorName: competitorName ?? this.competitorName,
      detectedChange: detectedChange ?? this.detectedChange,
      confidenceLevel: confidenceLevel ?? this.confidenceLevel,
      uncertainty: uncertainty ?? this.uncertainty,
      suggestedAction: suggestedAction ?? this.suggestedAction,
      sourceUrl: sourceUrl ?? this.sourceUrl,
    );
  }
}
