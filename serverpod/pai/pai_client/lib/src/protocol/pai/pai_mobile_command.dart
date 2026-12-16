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

abstract class PaiMobileCommand
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaiMobileCommand._({
    this.id,
    required this.organizationId,
    required this.commandType,
    required this.instruction,
    required this.status,
    this.responseSummary,
    required this.createdAtIso,
  });

  factory PaiMobileCommand({
    int? id,
    required String organizationId,
    required String commandType,
    required String instruction,
    required String status,
    String? responseSummary,
    required String createdAtIso,
  }) = _PaiMobileCommandImpl;

  factory PaiMobileCommand.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaiMobileCommand(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as String,
      commandType: jsonSerialization['commandType'] as String,
      instruction: jsonSerialization['instruction'] as String,
      status: jsonSerialization['status'] as String,
      responseSummary: jsonSerialization['responseSummary'] as String?,
      createdAtIso: jsonSerialization['createdAtIso'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String organizationId;

  String commandType;

  String instruction;

  String status;

  String? responseSummary;

  String createdAtIso;

  /// Returns a shallow copy of this [PaiMobileCommand]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaiMobileCommand copyWith({
    int? id,
    String? organizationId,
    String? commandType,
    String? instruction,
    String? status,
    String? responseSummary,
    String? createdAtIso,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiMobileCommand',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'commandType': commandType,
      'instruction': instruction,
      'status': status,
      if (responseSummary != null) 'responseSummary': responseSummary,
      'createdAtIso': createdAtIso,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiMobileCommand',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'commandType': commandType,
      'instruction': instruction,
      'status': status,
      if (responseSummary != null) 'responseSummary': responseSummary,
      'createdAtIso': createdAtIso,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiMobileCommandImpl extends PaiMobileCommand {
  _PaiMobileCommandImpl({
    int? id,
    required String organizationId,
    required String commandType,
    required String instruction,
    required String status,
    String? responseSummary,
    required String createdAtIso,
  }) : super._(
         id: id,
         organizationId: organizationId,
         commandType: commandType,
         instruction: instruction,
         status: status,
         responseSummary: responseSummary,
         createdAtIso: createdAtIso,
       );

  /// Returns a shallow copy of this [PaiMobileCommand]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaiMobileCommand copyWith({
    Object? id = _Undefined,
    String? organizationId,
    String? commandType,
    String? instruction,
    String? status,
    Object? responseSummary = _Undefined,
    String? createdAtIso,
  }) {
    return PaiMobileCommand(
      id: id is int? ? id : this.id,
      organizationId: organizationId ?? this.organizationId,
      commandType: commandType ?? this.commandType,
      instruction: instruction ?? this.instruction,
      status: status ?? this.status,
      responseSummary: responseSummary is String?
          ? responseSummary
          : this.responseSummary,
      createdAtIso: createdAtIso ?? this.createdAtIso,
    );
  }
}
