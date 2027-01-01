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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class PaiGitHubRepo
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      isPrivate: _is.BoolJsonExtension.fromJson(jsonSerialization['isPrivate']),
      defaultBranch: jsonSerialization['defaultBranch'] as String,
      primaryLanguage: jsonSerialization['primaryLanguage'] as String,
      starsCount: jsonSerialization['starsCount'] as int,
      openIssuesCount: jsonSerialization['openIssuesCount'] as int,
      openPrsCount: jsonSerialization['openPrsCount'] as int,
      latestCommitSha: jsonSerialization['latestCommitSha'] as String,
      latestCommitMessage: jsonSerialization['latestCommitMessage'] as String,
      latestCommitAtIso: jsonSerialization['latestCommitAtIso'] as String,
      latestCiStatus: jsonSerialization['latestCiStatus'] as String,
      branchProtected: _is.BoolJsonExtension.fromJson(
        jsonSerialization['branchProtected'],
      ),
      hasSecurityPolicy: _is.BoolJsonExtension.fromJson(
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

  static final t = PaiGitHubRepoTable();

  static const db = PaiGitHubRepoRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PaiGitHubRepo]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static PaiGitHubRepoInclude include() {
    return PaiGitHubRepoInclude._();
  }

  static PaiGitHubRepoIncludeList includeList({
    _is.WhereExpressionBuilder<PaiGitHubRepoTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubRepoTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubRepoTable>? orderByList,
    PaiGitHubRepoInclude? include,
  }) {
    return PaiGitHubRepoIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiGitHubRepo.t),
      orderByList: orderByList?.call(PaiGitHubRepo.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class PaiGitHubRepoUpdateTable extends _is.UpdateTable<PaiGitHubRepoTable> {
  PaiGitHubRepoUpdateTable(super.table);

  _is.ColumnValue<String, String> organizationId(String value) =>
      _is.ColumnValue(
        table.organizationId,
        value,
      );

  _is.ColumnValue<String, String> fullName(String value) => _is.ColumnValue(
    table.fullName,
    value,
  );

  _is.ColumnValue<String, String> name(String value) => _is.ColumnValue(
    table.name,
    value,
  );

  _is.ColumnValue<bool, bool> isPrivate(bool value) => _is.ColumnValue(
    table.isPrivate,
    value,
  );

  _is.ColumnValue<String, String> defaultBranch(String value) =>
      _is.ColumnValue(
        table.defaultBranch,
        value,
      );

  _is.ColumnValue<String, String> primaryLanguage(String value) =>
      _is.ColumnValue(
        table.primaryLanguage,
        value,
      );

  _is.ColumnValue<int, int> starsCount(int value) => _is.ColumnValue(
    table.starsCount,
    value,
  );

  _is.ColumnValue<int, int> openIssuesCount(int value) => _is.ColumnValue(
    table.openIssuesCount,
    value,
  );

  _is.ColumnValue<int, int> openPrsCount(int value) => _is.ColumnValue(
    table.openPrsCount,
    value,
  );

  _is.ColumnValue<String, String> latestCommitSha(String value) =>
      _is.ColumnValue(
        table.latestCommitSha,
        value,
      );

  _is.ColumnValue<String, String> latestCommitMessage(String value) =>
      _is.ColumnValue(
        table.latestCommitMessage,
        value,
      );

  _is.ColumnValue<String, String> latestCommitAtIso(String value) =>
      _is.ColumnValue(
        table.latestCommitAtIso,
        value,
      );

  _is.ColumnValue<String, String> latestCiStatus(String value) =>
      _is.ColumnValue(
        table.latestCiStatus,
        value,
      );

  _is.ColumnValue<bool, bool> branchProtected(bool value) => _is.ColumnValue(
    table.branchProtected,
    value,
  );

  _is.ColumnValue<bool, bool> hasSecurityPolicy(bool value) => _is.ColumnValue(
    table.hasSecurityPolicy,
    value,
  );

  _is.ColumnValue<int, int> dependabotOpenCount(int value) => _is.ColumnValue(
    table.dependabotOpenCount,
    value,
  );

  _is.ColumnValue<int, int> secretAlertCount(int value) => _is.ColumnValue(
    table.secretAlertCount,
    value,
  );

  _is.ColumnValue<String, String> exposedSensitiveFiles(String value) =>
      _is.ColumnValue(
        table.exposedSensitiveFiles,
        value,
      );

  _is.ColumnValue<int, int> securityScore(int value) => _is.ColumnValue(
    table.securityScore,
    value,
  );

  _is.ColumnValue<String, String> securitySummary(String value) =>
      _is.ColumnValue(
        table.securitySummary,
        value,
      );

  _is.ColumnValue<String, String> htmlUrl(String value) => _is.ColumnValue(
    table.htmlUrl,
    value,
  );

  _is.ColumnValue<String, String> pushedAtIso(String value) => _is.ColumnValue(
    table.pushedAtIso,
    value,
  );
}

class PaiGitHubRepoTable extends _is.Table<int?> {
  PaiGitHubRepoTable({super.tableRelation})
    : super(tableName: 'pai_github_repo') {
    updateTable = PaiGitHubRepoUpdateTable(this);
    organizationId = _is.ColumnString(
      'organizationId',
      this,
    );
    fullName = _is.ColumnString(
      'fullName',
      this,
    );
    name = _is.ColumnString(
      'name',
      this,
    );
    isPrivate = _is.ColumnBool(
      'isPrivate',
      this,
    );
    defaultBranch = _is.ColumnString(
      'defaultBranch',
      this,
    );
    primaryLanguage = _is.ColumnString(
      'primaryLanguage',
      this,
    );
    starsCount = _is.ColumnInt(
      'starsCount',
      this,
    );
    openIssuesCount = _is.ColumnInt(
      'openIssuesCount',
      this,
    );
    openPrsCount = _is.ColumnInt(
      'openPrsCount',
      this,
    );
    latestCommitSha = _is.ColumnString(
      'latestCommitSha',
      this,
    );
    latestCommitMessage = _is.ColumnString(
      'latestCommitMessage',
      this,
    );
    latestCommitAtIso = _is.ColumnString(
      'latestCommitAtIso',
      this,
    );
    latestCiStatus = _is.ColumnString(
      'latestCiStatus',
      this,
    );
    branchProtected = _is.ColumnBool(
      'branchProtected',
      this,
    );
    hasSecurityPolicy = _is.ColumnBool(
      'hasSecurityPolicy',
      this,
    );
    dependabotOpenCount = _is.ColumnInt(
      'dependabotOpenCount',
      this,
    );
    secretAlertCount = _is.ColumnInt(
      'secretAlertCount',
      this,
    );
    exposedSensitiveFiles = _is.ColumnString(
      'exposedSensitiveFiles',
      this,
    );
    securityScore = _is.ColumnInt(
      'securityScore',
      this,
    );
    securitySummary = _is.ColumnString(
      'securitySummary',
      this,
    );
    htmlUrl = _is.ColumnString(
      'htmlUrl',
      this,
    );
    pushedAtIso = _is.ColumnString(
      'pushedAtIso',
      this,
    );
  }

  late final PaiGitHubRepoUpdateTable updateTable;

  late final _is.ColumnString organizationId;

  late final _is.ColumnString fullName;

  late final _is.ColumnString name;

  late final _is.ColumnBool isPrivate;

  late final _is.ColumnString defaultBranch;

  late final _is.ColumnString primaryLanguage;

  late final _is.ColumnInt starsCount;

  late final _is.ColumnInt openIssuesCount;

  late final _is.ColumnInt openPrsCount;

  late final _is.ColumnString latestCommitSha;

  late final _is.ColumnString latestCommitMessage;

  late final _is.ColumnString latestCommitAtIso;

  late final _is.ColumnString latestCiStatus;

  late final _is.ColumnBool branchProtected;

  late final _is.ColumnBool hasSecurityPolicy;

  late final _is.ColumnInt dependabotOpenCount;

  late final _is.ColumnInt secretAlertCount;

  late final _is.ColumnString exposedSensitiveFiles;

  late final _is.ColumnInt securityScore;

  late final _is.ColumnString securitySummary;

  late final _is.ColumnString htmlUrl;

  late final _is.ColumnString pushedAtIso;

  @override
  List<_is.Column> get columns => [
    id,
    organizationId,
    fullName,
    name,
    isPrivate,
    defaultBranch,
    primaryLanguage,
    starsCount,
    openIssuesCount,
    openPrsCount,
    latestCommitSha,
    latestCommitMessage,
    latestCommitAtIso,
    latestCiStatus,
    branchProtected,
    hasSecurityPolicy,
    dependabotOpenCount,
    secretAlertCount,
    exposedSensitiveFiles,
    securityScore,
    securitySummary,
    htmlUrl,
    pushedAtIso,
  ];
}

class PaiGitHubRepoInclude extends _is.IncludeObject {
  PaiGitHubRepoInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PaiGitHubRepo.t;
}

class PaiGitHubRepoIncludeList extends _is.IncludeList {
  PaiGitHubRepoIncludeList._({
    _is.WhereExpressionBuilder<PaiGitHubRepoTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PaiGitHubRepo.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PaiGitHubRepo.t;
}

class PaiGitHubRepoRepository {
  const PaiGitHubRepoRepository._();

  /// Returns a list of [PaiGitHubRepo]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<PaiGitHubRepo>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubRepoTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubRepoTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubRepoTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PaiGitHubRepo>(
      where: where?.call(PaiGitHubRepo.t),
      orderBy: orderBy?.call(PaiGitHubRepo.t),
      orderByList: orderByList?.call(PaiGitHubRepo.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PaiGitHubRepo]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `PaiGitHubRepo.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<PaiGitHubRepo>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubRepoTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubRepoTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubRepoTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PaiGitHubRepo>(
      where: where?.call(PaiGitHubRepo.t),
      orderBy: orderBy?.call(PaiGitHubRepo.t),
      orderByList: orderByList?.call(PaiGitHubRepo.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PaiGitHubRepo] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<PaiGitHubRepo?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubRepoTable>? where,
    int? offset,
    _is.OrderByBuilder<PaiGitHubRepoTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubRepoTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PaiGitHubRepo>(
      where: where?.call(PaiGitHubRepo.t),
      orderBy: orderBy?.call(PaiGitHubRepo.t),
      orderByList: orderByList?.call(PaiGitHubRepo.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PaiGitHubRepo] by its [id] or null if no such row exists.
  Future<PaiGitHubRepo?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PaiGitHubRepo>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PaiGitHubRepo]s in the list and returns the inserted rows.
  ///
  /// The returned [PaiGitHubRepo]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubRepo>> insert(
    _is.DatabaseSession session,
    List<PaiGitHubRepo> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PaiGitHubRepo>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PaiGitHubRepo] and returns the inserted row.
  ///
  /// The returned [PaiGitHubRepo] will have its `id` field set.
  Future<PaiGitHubRepo> insertRow(
    _is.DatabaseSession session,
    PaiGitHubRepo row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PaiGitHubRepo>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PaiGitHubRepo]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [PaiGitHubRepo]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubRepo>> upsert(
    _is.DatabaseSession session,
    List<PaiGitHubRepo> rows, {
    required _is.ColumnSelections<PaiGitHubRepoTable> conflictColumns,
    _is.ColumnSelections<PaiGitHubRepoTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiGitHubRepoTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PaiGitHubRepo>(
      rows,
      conflictColumns: conflictColumns(PaiGitHubRepo.t),
      updateColumns: updateColumns?.call(PaiGitHubRepo.t),
      updateWhere: updateWhere?.call(PaiGitHubRepo.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PaiGitHubRepo] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [PaiGitHubRepo] will have its `id` field set.
  Future<PaiGitHubRepo?> upsertRow(
    _is.DatabaseSession session,
    PaiGitHubRepo row, {
    required _is.ColumnSelections<PaiGitHubRepoTable> conflictColumns,
    _is.ColumnSelections<PaiGitHubRepoTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiGitHubRepoTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PaiGitHubRepo>(
      row,
      conflictColumns: conflictColumns(PaiGitHubRepo.t),
      updateColumns: updateColumns?.call(PaiGitHubRepo.t),
      updateWhere: updateWhere?.call(PaiGitHubRepo.t),
      transaction: transaction,
    );
  }

  /// Updates all [PaiGitHubRepo]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubRepo>> update(
    _is.DatabaseSession session,
    List<PaiGitHubRepo> rows, {
    _is.ColumnSelections<PaiGitHubRepoTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PaiGitHubRepo>(
      rows,
      columns: columns?.call(PaiGitHubRepo.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PaiGitHubRepo]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PaiGitHubRepo> updateRow(
    _is.DatabaseSession session,
    PaiGitHubRepo row, {
    _is.ColumnSelections<PaiGitHubRepoTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PaiGitHubRepo>(
      row,
      columns: columns?.call(PaiGitHubRepo.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PaiGitHubRepo] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PaiGitHubRepo?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PaiGitHubRepoUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PaiGitHubRepo>(
      id,
      columnValues: columnValues(PaiGitHubRepo.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PaiGitHubRepo]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubRepo>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PaiGitHubRepoUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PaiGitHubRepoTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubRepoTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubRepoTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PaiGitHubRepo>(
      columnValues: columnValues(PaiGitHubRepo.t.updateTable),
      where: where(PaiGitHubRepo.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiGitHubRepo.t),
      orderByList: orderByList?.call(PaiGitHubRepo.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PaiGitHubRepo]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubRepo>> delete(
    _is.DatabaseSession session,
    List<PaiGitHubRepo> rows, {
    _is.OrderByBuilder<PaiGitHubRepoTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubRepoTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PaiGitHubRepo>(
      rows,
      orderBy: orderBy?.call(PaiGitHubRepo.t),
      orderByList: orderByList?.call(PaiGitHubRepo.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PaiGitHubRepo].
  Future<PaiGitHubRepo> deleteRow(
    _is.DatabaseSession session,
    PaiGitHubRepo row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PaiGitHubRepo>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubRepo>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiGitHubRepoTable> where,
    _is.OrderByBuilder<PaiGitHubRepoTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubRepoTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PaiGitHubRepo>(
      where: where(PaiGitHubRepo.t),
      orderBy: orderBy?.call(PaiGitHubRepo.t),
      orderByList: orderByList?.call(PaiGitHubRepo.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubRepoTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PaiGitHubRepo>(
      where: where?.call(PaiGitHubRepo.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PaiGitHubRepo] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiGitHubRepoTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PaiGitHubRepo>(
      where: where(PaiGitHubRepo.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
