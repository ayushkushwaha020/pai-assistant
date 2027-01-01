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

abstract class PaiGitHubConnection
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      hasToken: _is.BoolJsonExtension.fromJson(jsonSerialization['hasToken']),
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

  static final t = PaiGitHubConnectionTable();

  static const db = PaiGitHubConnectionRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PaiGitHubConnection]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static PaiGitHubConnectionInclude include() {
    return PaiGitHubConnectionInclude._();
  }

  static PaiGitHubConnectionIncludeList includeList({
    _is.WhereExpressionBuilder<PaiGitHubConnectionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubConnectionTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubConnectionTable>? orderByList,
    PaiGitHubConnectionInclude? include,
  }) {
    return PaiGitHubConnectionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiGitHubConnection.t),
      orderByList: orderByList?.call(PaiGitHubConnection.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class PaiGitHubConnectionUpdateTable
    extends _is.UpdateTable<PaiGitHubConnectionTable> {
  PaiGitHubConnectionUpdateTable(super.table);

  _is.ColumnValue<String, String> organizationId(String value) =>
      _is.ColumnValue(
        table.organizationId,
        value,
      );

  _is.ColumnValue<String, String> githubUsername(String value) =>
      _is.ColumnValue(
        table.githubUsername,
        value,
      );

  _is.ColumnValue<bool, bool> hasToken(bool value) => _is.ColumnValue(
    table.hasToken,
    value,
  );

  _is.ColumnValue<String, String> tokenPreview(String value) => _is.ColumnValue(
    table.tokenPreview,
    value,
  );

  _is.ColumnValue<int, int> repoCount(int value) => _is.ColumnValue(
    table.repoCount,
    value,
  );

  _is.ColumnValue<int, int> publicRepoCount(int value) => _is.ColumnValue(
    table.publicRepoCount,
    value,
  );

  _is.ColumnValue<int, int> privateRepoCount(int value) => _is.ColumnValue(
    table.privateRepoCount,
    value,
  );

  _is.ColumnValue<int, int> totalOpenIssues(int value) => _is.ColumnValue(
    table.totalOpenIssues,
    value,
  );

  _is.ColumnValue<int, int> totalOpenPrs(int value) => _is.ColumnValue(
    table.totalOpenPrs,
    value,
  );

  _is.ColumnValue<int, int> failingCiCount(int value) => _is.ColumnValue(
    table.failingCiCount,
    value,
  );

  _is.ColumnValue<int, int> securityFindingsCount(int value) => _is.ColumnValue(
    table.securityFindingsCount,
    value,
  );

  _is.ColumnValue<String, String> lastSyncedAtIso(String value) =>
      _is.ColumnValue(
        table.lastSyncedAtIso,
        value,
      );
}

class PaiGitHubConnectionTable extends _is.Table<int?> {
  PaiGitHubConnectionTable({super.tableRelation})
    : super(tableName: 'pai_github_connection') {
    updateTable = PaiGitHubConnectionUpdateTable(this);
    organizationId = _is.ColumnString(
      'organizationId',
      this,
    );
    githubUsername = _is.ColumnString(
      'githubUsername',
      this,
    );
    hasToken = _is.ColumnBool(
      'hasToken',
      this,
    );
    tokenPreview = _is.ColumnString(
      'tokenPreview',
      this,
    );
    repoCount = _is.ColumnInt(
      'repoCount',
      this,
    );
    publicRepoCount = _is.ColumnInt(
      'publicRepoCount',
      this,
    );
    privateRepoCount = _is.ColumnInt(
      'privateRepoCount',
      this,
    );
    totalOpenIssues = _is.ColumnInt(
      'totalOpenIssues',
      this,
    );
    totalOpenPrs = _is.ColumnInt(
      'totalOpenPrs',
      this,
    );
    failingCiCount = _is.ColumnInt(
      'failingCiCount',
      this,
    );
    securityFindingsCount = _is.ColumnInt(
      'securityFindingsCount',
      this,
    );
    lastSyncedAtIso = _is.ColumnString(
      'lastSyncedAtIso',
      this,
    );
  }

  late final PaiGitHubConnectionUpdateTable updateTable;

  late final _is.ColumnString organizationId;

  late final _is.ColumnString githubUsername;

  late final _is.ColumnBool hasToken;

  late final _is.ColumnString tokenPreview;

  late final _is.ColumnInt repoCount;

  late final _is.ColumnInt publicRepoCount;

  late final _is.ColumnInt privateRepoCount;

  late final _is.ColumnInt totalOpenIssues;

  late final _is.ColumnInt totalOpenPrs;

  late final _is.ColumnInt failingCiCount;

  late final _is.ColumnInt securityFindingsCount;

  late final _is.ColumnString lastSyncedAtIso;

  @override
  List<_is.Column> get columns => [
    id,
    organizationId,
    githubUsername,
    hasToken,
    tokenPreview,
    repoCount,
    publicRepoCount,
    privateRepoCount,
    totalOpenIssues,
    totalOpenPrs,
    failingCiCount,
    securityFindingsCount,
    lastSyncedAtIso,
  ];
}

class PaiGitHubConnectionInclude extends _is.IncludeObject {
  PaiGitHubConnectionInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PaiGitHubConnection.t;
}

class PaiGitHubConnectionIncludeList extends _is.IncludeList {
  PaiGitHubConnectionIncludeList._({
    _is.WhereExpressionBuilder<PaiGitHubConnectionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PaiGitHubConnection.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PaiGitHubConnection.t;
}

class PaiGitHubConnectionRepository {
  const PaiGitHubConnectionRepository._();

  /// Returns a list of [PaiGitHubConnection]s matching the given query parameters.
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
  Future<List<PaiGitHubConnection>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubConnectionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubConnectionTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubConnectionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PaiGitHubConnection>(
      where: where?.call(PaiGitHubConnection.t),
      orderBy: orderBy?.call(PaiGitHubConnection.t),
      orderByList: orderByList?.call(PaiGitHubConnection.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PaiGitHubConnection]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PaiGitHubConnection.t`.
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
  _ida.Stream<List<PaiGitHubConnection>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubConnectionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubConnectionTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubConnectionTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PaiGitHubConnection>(
      where: where?.call(PaiGitHubConnection.t),
      orderBy: orderBy?.call(PaiGitHubConnection.t),
      orderByList: orderByList?.call(PaiGitHubConnection.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PaiGitHubConnection] matching the given query parameters.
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
  Future<PaiGitHubConnection?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubConnectionTable>? where,
    int? offset,
    _is.OrderByBuilder<PaiGitHubConnectionTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubConnectionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PaiGitHubConnection>(
      where: where?.call(PaiGitHubConnection.t),
      orderBy: orderBy?.call(PaiGitHubConnection.t),
      orderByList: orderByList?.call(PaiGitHubConnection.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PaiGitHubConnection] by its [id] or null if no such row exists.
  Future<PaiGitHubConnection?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PaiGitHubConnection>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PaiGitHubConnection]s in the list and returns the inserted rows.
  ///
  /// The returned [PaiGitHubConnection]s will have their `id` fields set.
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
  Future<List<PaiGitHubConnection>> insert(
    _is.DatabaseSession session,
    List<PaiGitHubConnection> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PaiGitHubConnection>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PaiGitHubConnection] and returns the inserted row.
  ///
  /// The returned [PaiGitHubConnection] will have its `id` field set.
  Future<PaiGitHubConnection> insertRow(
    _is.DatabaseSession session,
    PaiGitHubConnection row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PaiGitHubConnection>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PaiGitHubConnection]s in the list and returns the resulting rows.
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
  /// The returned [PaiGitHubConnection]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubConnection>> upsert(
    _is.DatabaseSession session,
    List<PaiGitHubConnection> rows, {
    required _is.ColumnSelections<PaiGitHubConnectionTable> conflictColumns,
    _is.ColumnSelections<PaiGitHubConnectionTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiGitHubConnectionTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PaiGitHubConnection>(
      rows,
      conflictColumns: conflictColumns(PaiGitHubConnection.t),
      updateColumns: updateColumns?.call(PaiGitHubConnection.t),
      updateWhere: updateWhere?.call(PaiGitHubConnection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PaiGitHubConnection] and returns the resulting row.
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
  /// The returned [PaiGitHubConnection] will have its `id` field set.
  Future<PaiGitHubConnection?> upsertRow(
    _is.DatabaseSession session,
    PaiGitHubConnection row, {
    required _is.ColumnSelections<PaiGitHubConnectionTable> conflictColumns,
    _is.ColumnSelections<PaiGitHubConnectionTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiGitHubConnectionTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PaiGitHubConnection>(
      row,
      conflictColumns: conflictColumns(PaiGitHubConnection.t),
      updateColumns: updateColumns?.call(PaiGitHubConnection.t),
      updateWhere: updateWhere?.call(PaiGitHubConnection.t),
      transaction: transaction,
    );
  }

  /// Updates all [PaiGitHubConnection]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubConnection>> update(
    _is.DatabaseSession session,
    List<PaiGitHubConnection> rows, {
    _is.ColumnSelections<PaiGitHubConnectionTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PaiGitHubConnection>(
      rows,
      columns: columns?.call(PaiGitHubConnection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PaiGitHubConnection]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PaiGitHubConnection> updateRow(
    _is.DatabaseSession session,
    PaiGitHubConnection row, {
    _is.ColumnSelections<PaiGitHubConnectionTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PaiGitHubConnection>(
      row,
      columns: columns?.call(PaiGitHubConnection.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PaiGitHubConnection] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PaiGitHubConnection?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PaiGitHubConnectionUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PaiGitHubConnection>(
      id,
      columnValues: columnValues(PaiGitHubConnection.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PaiGitHubConnection]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubConnection>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PaiGitHubConnectionUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<PaiGitHubConnectionTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubConnectionTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubConnectionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PaiGitHubConnection>(
      columnValues: columnValues(PaiGitHubConnection.t.updateTable),
      where: where(PaiGitHubConnection.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiGitHubConnection.t),
      orderByList: orderByList?.call(PaiGitHubConnection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PaiGitHubConnection]s in the list and returns the deleted rows.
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
  Future<List<PaiGitHubConnection>> delete(
    _is.DatabaseSession session,
    List<PaiGitHubConnection> rows, {
    _is.OrderByBuilder<PaiGitHubConnectionTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubConnectionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PaiGitHubConnection>(
      rows,
      orderBy: orderBy?.call(PaiGitHubConnection.t),
      orderByList: orderByList?.call(PaiGitHubConnection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PaiGitHubConnection].
  Future<PaiGitHubConnection> deleteRow(
    _is.DatabaseSession session,
    PaiGitHubConnection row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PaiGitHubConnection>(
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
  Future<List<PaiGitHubConnection>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiGitHubConnectionTable> where,
    _is.OrderByBuilder<PaiGitHubConnectionTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubConnectionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PaiGitHubConnection>(
      where: where(PaiGitHubConnection.t),
      orderBy: orderBy?.call(PaiGitHubConnection.t),
      orderByList: orderByList?.call(PaiGitHubConnection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubConnectionTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PaiGitHubConnection>(
      where: where?.call(PaiGitHubConnection.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PaiGitHubConnection] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiGitHubConnectionTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PaiGitHubConnection>(
      where: where(PaiGitHubConnection.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
