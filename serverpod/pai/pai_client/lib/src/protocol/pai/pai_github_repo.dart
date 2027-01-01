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

abstract class PaiGitHubRepo
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PaiGitHubRepo._({
    this.id,
    required this.organizationId,
    required this.fullName,
    required this.name,
    required this.isPrivate,
    required this.defaultBranch,
    required this.primaryLanguage,
    required this.starsCount,
    required this.openIssuesCount,
    required this.openPrsCount,
    required this.latestCommitSha,
    required this.latestCommitMessage,
    required this.latestCommitAtIso,
    required this.latestCiStatus,
    required this.branchProtected,
    required this.hasSecurityPolicy,
    required this.dependabotOpenCount,
    required this.secretAlertCount,
    required this.exposedSensitiveFiles,
    required this.securityScore,
    required this.securitySummary,
    required this.htmlUrl,
    required this.pushedAtIso,
  });

  factory PaiGitHubRepo({
    int? id,
    required String organizationId,
    required String fullName,
    required String name,
    required bool isPrivate,
    required String defaultBranch,
    required String primaryLanguage,
    required int starsCount,
    required int openIssuesCount,
    required int openPrsCount,
    required String latestCommitSha,
    required String latestCommitMessage,
    required String latestCommitAtIso,
    required String latestCiStatus,
    required bool branchProtected,
    required bool hasSecurityPolicy,
    required int dependabotOpenCount,
    required int secretAlertCount,
    required String exposedSensitiveFiles,
    required int securityScore,
    required String securitySummary,
    required String htmlUrl,
    required String pushedAtIso,
  }) = _PaiGitHubRepoImpl;

  factory PaiGitHubRepo.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaiGitHubRepo(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as String,
      fullName: jsonSerialization['fullName'] as String,
      name: jsonSerialization['name'] as String,
      isPrivate: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isPrivate'],
      ),
      defaultBranch: jsonSerialization['defaultBranch'] as String,
      primaryLanguage: jsonSerialization['primaryLanguage'] as String,
      starsCount: jsonSerialization['starsCount'] as int,
      openIssuesCount: jsonSerialization['openIssuesCount'] as int,
      openPrsCount: jsonSerialization['openPrsCount'] as int,
      latestCommitSha: jsonSerialization['latestCommitSha'] as String,
      latestCommitMessage: jsonSerialization['latestCommitMessage'] as String,
      latestCommitAtIso: jsonSerialization['latestCommitAtIso'] as String,
      latestCiStatus: jsonSerialization['latestCiStatus'] as String,
      branchProtected: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['branchProtected'],
      ),
      hasSecurityPolicy: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['hasSecurityPolicy'],
      ),
      dependabotOpenCount: jsonSerialization['dependabotOpenCount'] as int,
      secretAlertCount: jsonSerialization['secretAlertCount'] as int,
      exposedSensitiveFiles:
          jsonSerialization['exposedSensitiveFiles'] as String,
      securityScore: jsonSerialization['securityScore'] as int,
      securitySummary: jsonSerialization['securitySummary'] as String,
      htmlUrl: jsonSerialization['htmlUrl'] as String,
      pushedAtIso: jsonSerialization['pushedAtIso'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String organizationId;

  String fullName;

  String name;

  bool isPrivate;

  String defaultBranch;

  String primaryLanguage;

  int starsCount;

  int openIssuesCount;

  int openPrsCount;

  String latestCommitSha;

  String latestCommitMessage;

  String latestCommitAtIso;

  String latestCiStatus;

  bool branchProtected;

  bool hasSecurityPolicy;

  int dependabotOpenCount;

  int secretAlertCount;

  String exposedSensitiveFiles;

  int securityScore;

  String securitySummary;

  String htmlUrl;

  String pushedAtIso;

  /// Returns a shallow copy of this [PaiGitHubRepo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PaiGitHubRepo copyWith({
    int? id,
    String? organizationId,
    String? fullName,
    String? name,
    bool? isPrivate,
    String? defaultBranch,
    String? primaryLanguage,
    int? starsCount,
    int? openIssuesCount,
    int? openPrsCount,
    String? latestCommitSha,
    String? latestCommitMessage,
    String? latestCommitAtIso,
    String? latestCiStatus,
    bool? branchProtected,
    bool? hasSecurityPolicy,
    int? dependabotOpenCount,
    int? secretAlertCount,
    String? exposedSensitiveFiles,
    int? securityScore,
    String? securitySummary,
    String? htmlUrl,
    String? pushedAtIso,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiGitHubRepo',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'fullName': fullName,
      'name': name,
      'isPrivate': isPrivate,
      'defaultBranch': defaultBranch,
      'primaryLanguage': primaryLanguage,
      'starsCount': starsCount,
      'openIssuesCount': openIssuesCount,
      'openPrsCount': openPrsCount,
      'latestCommitSha': latestCommitSha,
      'latestCommitMessage': latestCommitMessage,
      'latestCommitAtIso': latestCommitAtIso,
      'latestCiStatus': latestCiStatus,
      'branchProtected': branchProtected,
      'hasSecurityPolicy': hasSecurityPolicy,
      'dependabotOpenCount': dependabotOpenCount,
      'secretAlertCount': secretAlertCount,
      'exposedSensitiveFiles': exposedSensitiveFiles,
      'securityScore': securityScore,
      'securitySummary': securitySummary,
      'htmlUrl': htmlUrl,
      'pushedAtIso': pushedAtIso,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiGitHubRepo',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'fullName': fullName,
      'name': name,
      'isPrivate': isPrivate,
      'defaultBranch': defaultBranch,
      'primaryLanguage': primaryLanguage,
      'starsCount': starsCount,
      'openIssuesCount': openIssuesCount,
      'openPrsCount': openPrsCount,
      'latestCommitSha': latestCommitSha,
      'latestCommitMessage': latestCommitMessage,
      'latestCommitAtIso': latestCommitAtIso,
      'latestCiStatus': latestCiStatus,
      'branchProtected': branchProtected,
      'hasSecurityPolicy': hasSecurityPolicy,
      'dependabotOpenCount': dependabotOpenCount,
      'secretAlertCount': secretAlertCount,
      'exposedSensitiveFiles': exposedSensitiveFiles,
      'securityScore': securityScore,
      'securitySummary': securitySummary,
      'htmlUrl': htmlUrl,
      'pushedAtIso': pushedAtIso,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiGitHubRepoImpl extends PaiGitHubRepo {
  _PaiGitHubRepoImpl({
    int? id,
    required String organizationId,
    required String fullName,
    required String name,
    required bool isPrivate,
    required String defaultBranch,
    required String primaryLanguage,
    required int starsCount,
    required int openIssuesCount,
    required int openPrsCount,
    required String latestCommitSha,
    required String latestCommitMessage,
    required String latestCommitAtIso,
    required String latestCiStatus,
    required bool branchProtected,
    required bool hasSecurityPolicy,
    required int dependabotOpenCount,
    required int secretAlertCount,
    required String exposedSensitiveFiles,
    required int securityScore,
    required String securitySummary,
    required String htmlUrl,
    required String pushedAtIso,
  }) : super._(
         id: id,
         organizationId: organizationId,
         fullName: fullName,
         name: name,
         isPrivate: isPrivate,
         defaultBranch: defaultBranch,
         primaryLanguage: primaryLanguage,
         starsCount: starsCount,
         openIssuesCount: openIssuesCount,
         openPrsCount: openPrsCount,
         latestCommitSha: latestCommitSha,
         latestCommitMessage: latestCommitMessage,
         latestCommitAtIso: latestCommitAtIso,
         latestCiStatus: latestCiStatus,
         branchProtected: branchProtected,
         hasSecurityPolicy: hasSecurityPolicy,
         dependabotOpenCount: dependabotOpenCount,
         secretAlertCount: secretAlertCount,
         exposedSensitiveFiles: exposedSensitiveFiles,
         securityScore: securityScore,
         securitySummary: securitySummary,
         htmlUrl: htmlUrl,
         pushedAtIso: pushedAtIso,
       );

  /// Returns a shallow copy of this [PaiGitHubRepo]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PaiGitHubRepo copyWith({
    Object? id = _Undefined,
    String? organizationId,
    String? fullName,
    String? name,
    bool? isPrivate,
    String? defaultBranch,
    String? primaryLanguage,
    int? starsCount,
    int? openIssuesCount,
    int? openPrsCount,
    String? latestCommitSha,
    String? latestCommitMessage,
    String? latestCommitAtIso,
    String? latestCiStatus,
    bool? branchProtected,
    bool? hasSecurityPolicy,
    int? dependabotOpenCount,
    int? secretAlertCount,
    String? exposedSensitiveFiles,
    int? securityScore,
    String? securitySummary,
    String? htmlUrl,
    String? pushedAtIso,
  }) {
    return PaiGitHubRepo(
      id: id is int? ? id : this.id,
      organizationId: organizationId ?? this.organizationId,
      fullName: fullName ?? this.fullName,
      name: name ?? this.name,
      isPrivate: isPrivate ?? this.isPrivate,
      defaultBranch: defaultBranch ?? this.defaultBranch,
      primaryLanguage: primaryLanguage ?? this.primaryLanguage,
      starsCount: starsCount ?? this.starsCount,
      openIssuesCount: openIssuesCount ?? this.openIssuesCount,
      openPrsCount: openPrsCount ?? this.openPrsCount,
      latestCommitSha: latestCommitSha ?? this.latestCommitSha,
      latestCommitMessage: latestCommitMessage ?? this.latestCommitMessage,
      latestCommitAtIso: latestCommitAtIso ?? this.latestCommitAtIso,
      latestCiStatus: latestCiStatus ?? this.latestCiStatus,
      branchProtected: branchProtected ?? this.branchProtected,
      hasSecurityPolicy: hasSecurityPolicy ?? this.hasSecurityPolicy,
      dependabotOpenCount: dependabotOpenCount ?? this.dependabotOpenCount,
      secretAlertCount: secretAlertCount ?? this.secretAlertCount,
      exposedSensitiveFiles:
          exposedSensitiveFiles ?? this.exposedSensitiveFiles,
      securityScore: securityScore ?? this.securityScore,
      securitySummary: securitySummary ?? this.securitySummary,
      htmlUrl: htmlUrl ?? this.htmlUrl,
      pushedAtIso: pushedAtIso ?? this.pushedAtIso,
    );
  }
}
