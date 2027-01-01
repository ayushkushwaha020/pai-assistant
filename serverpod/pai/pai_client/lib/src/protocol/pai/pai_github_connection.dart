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

abstract class PaiGitHubConnection
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaiGitHubConnection._({
    this.id,
    required this.organizationId,
    required this.githubUsername,
    required this.hasToken,
    required this.tokenPreview,
    required this.repoCount,
    required this.publicRepoCount,
    required this.privateRepoCount,
    required this.totalOpenIssues,
    required this.totalOpenPrs,
    required this.failingCiCount,
    required this.securityFindingsCount,
    required this.lastSyncedAtIso,
  });

  factory PaiGitHubConnection({
    int? id,
    required String organizationId,
    required String githubUsername,
    required bool hasToken,
    required String tokenPreview,
    required int repoCount,
    required int publicRepoCount,
    required int privateRepoCount,
    required int totalOpenIssues,
    required int totalOpenPrs,
    required int failingCiCount,
    required int securityFindingsCount,
    required String lastSyncedAtIso,
  }) = _PaiGitHubConnectionImpl;

  factory PaiGitHubConnection.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaiGitHubConnection(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as String,
      githubUsername: jsonSerialization['githubUsername'] as String,
      hasToken: _isc.BoolJsonExtension.fromJson(jsonSerialization['hasToken']),
      tokenPreview: jsonSerialization['tokenPreview'] as String,
      repoCount: jsonSerialization['repoCount'] as int,
      publicRepoCount: jsonSerialization['publicRepoCount'] as int,
      privateRepoCount: jsonSerialization['privateRepoCount'] as int,
      totalOpenIssues: jsonSerialization['totalOpenIssues'] as int,
      totalOpenPrs: jsonSerialization['totalOpenPrs'] as int,
      failingCiCount: jsonSerialization['failingCiCount'] as int,
      securityFindingsCount: jsonSerialization['securityFindingsCount'] as int,
      lastSyncedAtIso: jsonSerialization['lastSyncedAtIso'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String organizationId;

  String githubUsername;

  bool hasToken;

  String tokenPreview;

  int repoCount;

  int publicRepoCount;

  int privateRepoCount;

  int totalOpenIssues;

  int totalOpenPrs;

  int failingCiCount;

  int securityFindingsCount;

  String lastSyncedAtIso;

  /// Returns a shallow copy of this [PaiGitHubConnection]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaiGitHubConnection copyWith({
    int? id,
    String? organizationId,
    String? githubUsername,
    bool? hasToken,
    String? tokenPreview,
    int? repoCount,
    int? publicRepoCount,
    int? privateRepoCount,
    int? totalOpenIssues,
    int? totalOpenPrs,
    int? failingCiCount,
    int? securityFindingsCount,
    String? lastSyncedAtIso,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiGitHubConnection',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'githubUsername': githubUsername,
      'hasToken': hasToken,
      'tokenPreview': tokenPreview,
      'repoCount': repoCount,
      'publicRepoCount': publicRepoCount,
      'privateRepoCount': privateRepoCount,
      'totalOpenIssues': totalOpenIssues,
      'totalOpenPrs': totalOpenPrs,
      'failingCiCount': failingCiCount,
      'securityFindingsCount': securityFindingsCount,
      'lastSyncedAtIso': lastSyncedAtIso,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiGitHubConnection',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'githubUsername': githubUsername,
      'hasToken': hasToken,
      'tokenPreview': tokenPreview,
      'repoCount': repoCount,
      'publicRepoCount': publicRepoCount,
      'privateRepoCount': privateRepoCount,
      'totalOpenIssues': totalOpenIssues,
      'totalOpenPrs': totalOpenPrs,
      'failingCiCount': failingCiCount,
      'securityFindingsCount': securityFindingsCount,
      'lastSyncedAtIso': lastSyncedAtIso,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiGitHubConnectionImpl extends PaiGitHubConnection {
  _PaiGitHubConnectionImpl({
    int? id,
    required String organizationId,
    required String githubUsername,
    required bool hasToken,
    required String tokenPreview,
    required int repoCount,
    required int publicRepoCount,
    required int privateRepoCount,
    required int totalOpenIssues,
    required int totalOpenPrs,
    required int failingCiCount,
    required int securityFindingsCount,
    required String lastSyncedAtIso,
  }) : super._(
         id: id,
         organizationId: organizationId,
         githubUsername: githubUsername,
         hasToken: hasToken,
         tokenPreview: tokenPreview,
         repoCount: repoCount,
         publicRepoCount: publicRepoCount,
         privateRepoCount: privateRepoCount,
         totalOpenIssues: totalOpenIssues,
         totalOpenPrs: totalOpenPrs,
         failingCiCount: failingCiCount,
         securityFindingsCount: securityFindingsCount,
         lastSyncedAtIso: lastSyncedAtIso,
       );

  /// Returns a shallow copy of this [PaiGitHubConnection]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaiGitHubConnection copyWith({
    Object? id = _Undefined,
    String? organizationId,
    String? githubUsername,
    bool? hasToken,
    String? tokenPreview,
    int? repoCount,
    int? publicRepoCount,
    int? privateRepoCount,
    int? totalOpenIssues,
    int? totalOpenPrs,
    int? failingCiCount,
    int? securityFindingsCount,
    String? lastSyncedAtIso,
  }) {
    return PaiGitHubConnection(
      id: id is int? ? id : this.id,
      organizationId: organizationId ?? this.organizationId,
      githubUsername: githubUsername ?? this.githubUsername,
      hasToken: hasToken ?? this.hasToken,
      tokenPreview: tokenPreview ?? this.tokenPreview,
      repoCount: repoCount ?? this.repoCount,
      publicRepoCount: publicRepoCount ?? this.publicRepoCount,
      privateRepoCount: privateRepoCount ?? this.privateRepoCount,
      totalOpenIssues: totalOpenIssues ?? this.totalOpenIssues,
      totalOpenPrs: totalOpenPrs ?? this.totalOpenPrs,
      failingCiCount: failingCiCount ?? this.failingCiCount,
      securityFindingsCount:
          securityFindingsCount ?? this.securityFindingsCount,
      lastSyncedAtIso: lastSyncedAtIso ?? this.lastSyncedAtIso,
    );
  }
}
