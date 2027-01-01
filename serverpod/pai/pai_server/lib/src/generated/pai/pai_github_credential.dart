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

abstract class PaiGitHubCredential
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  PaiGitHubCredential._({
    this.id,
    required this.organizationId,
    required this.githubUsername,
    required this.personalAccessToken,
    required this.updatedAtIso,
  });

  factory PaiGitHubCredential({
    int? id,
    required String organizationId,
    required String githubUsername,
    required String personalAccessToken,
    required String updatedAtIso,
  }) = _PaiGitHubCredentialImpl;

  factory PaiGitHubCredential.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaiGitHubCredential(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as String,
      githubUsername: jsonSerialization['githubUsername'] as String,
      personalAccessToken: jsonSerialization['personalAccessToken'] as String,
      updatedAtIso: jsonSerialization['updatedAtIso'] as String,
    );
  }

  static final t = PaiGitHubCredentialTable();

  static const db = PaiGitHubCredentialRepository._();

  @override
  int? id;

  String organizationId;

  String githubUsername;

  String personalAccessToken;

  String updatedAtIso;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PaiGitHubCredential]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PaiGitHubCredential copyWith({
    int? id,
    String? organizationId,
    String? githubUsername,
    String? personalAccessToken,
    String? updatedAtIso,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiGitHubCredential',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'githubUsername': githubUsername,
      'personalAccessToken': personalAccessToken,
      'updatedAtIso': updatedAtIso,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static PaiGitHubCredentialInclude include() {
    return PaiGitHubCredentialInclude._();
  }

  static PaiGitHubCredentialIncludeList includeList({
    _is.WhereExpressionBuilder<PaiGitHubCredentialTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubCredentialTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubCredentialTable>? orderByList,
    PaiGitHubCredentialInclude? include,
  }) {
    return PaiGitHubCredentialIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiGitHubCredential.t),
      orderByList: orderByList?.call(PaiGitHubCredential.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiGitHubCredentialImpl extends PaiGitHubCredential {
  _PaiGitHubCredentialImpl({
    int? id,
    required String organizationId,
    required String githubUsername,
    required String personalAccessToken,
    required String updatedAtIso,
  }) : super._(
         id: id,
         organizationId: organizationId,
         githubUsername: githubUsername,
         personalAccessToken: personalAccessToken,
         updatedAtIso: updatedAtIso,
       );

  /// Returns a shallow copy of this [PaiGitHubCredential]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PaiGitHubCredential copyWith({
    Object? id = _Undefined,
    String? organizationId,
    String? githubUsername,
    String? personalAccessToken,
    String? updatedAtIso,
  }) {
    return PaiGitHubCredential(
      id: id is int? ? id : this.id,
      organizationId: organizationId ?? this.organizationId,
      githubUsername: githubUsername ?? this.githubUsername,
      personalAccessToken: personalAccessToken ?? this.personalAccessToken,
      updatedAtIso: updatedAtIso ?? this.updatedAtIso,
    );
  }
}

class PaiGitHubCredentialUpdateTable
    extends _is.UpdateTable<PaiGitHubCredentialTable> {
  PaiGitHubCredentialUpdateTable(super.table);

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

  _is.ColumnValue<String, String> personalAccessToken(String value) =>
      _is.ColumnValue(
        table.personalAccessToken,
        value,
      );

  _is.ColumnValue<String, String> updatedAtIso(String value) => _is.ColumnValue(
    table.updatedAtIso,
    value,
  );
}

class PaiGitHubCredentialTable extends _is.Table<int?> {
  PaiGitHubCredentialTable({super.tableRelation})
    : super(tableName: 'pai_github_credential') {
    updateTable = PaiGitHubCredentialUpdateTable(this);
    organizationId = _is.ColumnString(
      'organizationId',
      this,
    );
    githubUsername = _is.ColumnString(
      'githubUsername',
      this,
    );
    personalAccessToken = _is.ColumnString(
      'personalAccessToken',
      this,
    );
    updatedAtIso = _is.ColumnString(
      'updatedAtIso',
      this,
    );
  }

  late final PaiGitHubCredentialUpdateTable updateTable;

  late final _is.ColumnString organizationId;

  late final _is.ColumnString githubUsername;

  late final _is.ColumnString personalAccessToken;

  late final _is.ColumnString updatedAtIso;

  @override
  List<_is.Column> get columns => [
    id,
    organizationId,
    githubUsername,
    personalAccessToken,
    updatedAtIso,
  ];
}

class PaiGitHubCredentialInclude extends _is.IncludeObject {
  PaiGitHubCredentialInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PaiGitHubCredential.t;
}

class PaiGitHubCredentialIncludeList extends _is.IncludeList {
  PaiGitHubCredentialIncludeList._({
    _is.WhereExpressionBuilder<PaiGitHubCredentialTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PaiGitHubCredential.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PaiGitHubCredential.t;
}

class PaiGitHubCredentialRepository {
  const PaiGitHubCredentialRepository._();

  /// Returns a list of [PaiGitHubCredential]s matching the given query parameters.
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
  Future<List<PaiGitHubCredential>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubCredentialTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubCredentialTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubCredentialTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PaiGitHubCredential>(
      where: where?.call(PaiGitHubCredential.t),
      orderBy: orderBy?.call(PaiGitHubCredential.t),
      orderByList: orderByList?.call(PaiGitHubCredential.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PaiGitHubCredential]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PaiGitHubCredential.t`.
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
  _ida.Stream<List<PaiGitHubCredential>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubCredentialTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubCredentialTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubCredentialTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PaiGitHubCredential>(
      where: where?.call(PaiGitHubCredential.t),
      orderBy: orderBy?.call(PaiGitHubCredential.t),
      orderByList: orderByList?.call(PaiGitHubCredential.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PaiGitHubCredential] matching the given query parameters.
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
  Future<PaiGitHubCredential?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubCredentialTable>? where,
    int? offset,
    _is.OrderByBuilder<PaiGitHubCredentialTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubCredentialTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PaiGitHubCredential>(
      where: where?.call(PaiGitHubCredential.t),
      orderBy: orderBy?.call(PaiGitHubCredential.t),
      orderByList: orderByList?.call(PaiGitHubCredential.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PaiGitHubCredential] by its [id] or null if no such row exists.
  Future<PaiGitHubCredential?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PaiGitHubCredential>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PaiGitHubCredential]s in the list and returns the inserted rows.
  ///
  /// The returned [PaiGitHubCredential]s will have their `id` fields set.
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
  Future<List<PaiGitHubCredential>> insert(
    _is.DatabaseSession session,
    List<PaiGitHubCredential> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PaiGitHubCredential>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PaiGitHubCredential] and returns the inserted row.
  ///
  /// The returned [PaiGitHubCredential] will have its `id` field set.
  Future<PaiGitHubCredential> insertRow(
    _is.DatabaseSession session,
    PaiGitHubCredential row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PaiGitHubCredential>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PaiGitHubCredential]s in the list and returns the resulting rows.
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
  /// The returned [PaiGitHubCredential]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubCredential>> upsert(
    _is.DatabaseSession session,
    List<PaiGitHubCredential> rows, {
    required _is.ColumnSelections<PaiGitHubCredentialTable> conflictColumns,
    _is.ColumnSelections<PaiGitHubCredentialTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiGitHubCredentialTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PaiGitHubCredential>(
      rows,
      conflictColumns: conflictColumns(PaiGitHubCredential.t),
      updateColumns: updateColumns?.call(PaiGitHubCredential.t),
      updateWhere: updateWhere?.call(PaiGitHubCredential.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PaiGitHubCredential] and returns the resulting row.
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
  /// The returned [PaiGitHubCredential] will have its `id` field set.
  Future<PaiGitHubCredential?> upsertRow(
    _is.DatabaseSession session,
    PaiGitHubCredential row, {
    required _is.ColumnSelections<PaiGitHubCredentialTable> conflictColumns,
    _is.ColumnSelections<PaiGitHubCredentialTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiGitHubCredentialTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PaiGitHubCredential>(
      row,
      conflictColumns: conflictColumns(PaiGitHubCredential.t),
      updateColumns: updateColumns?.call(PaiGitHubCredential.t),
      updateWhere: updateWhere?.call(PaiGitHubCredential.t),
      transaction: transaction,
    );
  }

  /// Updates all [PaiGitHubCredential]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubCredential>> update(
    _is.DatabaseSession session,
    List<PaiGitHubCredential> rows, {
    _is.ColumnSelections<PaiGitHubCredentialTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PaiGitHubCredential>(
      rows,
      columns: columns?.call(PaiGitHubCredential.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PaiGitHubCredential]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PaiGitHubCredential> updateRow(
    _is.DatabaseSession session,
    PaiGitHubCredential row, {
    _is.ColumnSelections<PaiGitHubCredentialTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PaiGitHubCredential>(
      row,
      columns: columns?.call(PaiGitHubCredential.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PaiGitHubCredential] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PaiGitHubCredential?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PaiGitHubCredentialUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PaiGitHubCredential>(
      id,
      columnValues: columnValues(PaiGitHubCredential.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PaiGitHubCredential]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiGitHubCredential>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PaiGitHubCredentialUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<PaiGitHubCredentialTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiGitHubCredentialTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubCredentialTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PaiGitHubCredential>(
      columnValues: columnValues(PaiGitHubCredential.t.updateTable),
      where: where(PaiGitHubCredential.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiGitHubCredential.t),
      orderByList: orderByList?.call(PaiGitHubCredential.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PaiGitHubCredential]s in the list and returns the deleted rows.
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
  Future<List<PaiGitHubCredential>> delete(
    _is.DatabaseSession session,
    List<PaiGitHubCredential> rows, {
    _is.OrderByBuilder<PaiGitHubCredentialTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubCredentialTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PaiGitHubCredential>(
      rows,
      orderBy: orderBy?.call(PaiGitHubCredential.t),
      orderByList: orderByList?.call(PaiGitHubCredential.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PaiGitHubCredential].
  Future<PaiGitHubCredential> deleteRow(
    _is.DatabaseSession session,
    PaiGitHubCredential row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PaiGitHubCredential>(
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
  Future<List<PaiGitHubCredential>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiGitHubCredentialTable> where,
    _is.OrderByBuilder<PaiGitHubCredentialTable>? orderBy,
    _is.OrderByListBuilder<PaiGitHubCredentialTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PaiGitHubCredential>(
      where: where(PaiGitHubCredential.t),
      orderBy: orderBy?.call(PaiGitHubCredential.t),
      orderByList: orderByList?.call(PaiGitHubCredential.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiGitHubCredentialTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PaiGitHubCredential>(
      where: where?.call(PaiGitHubCredential.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PaiGitHubCredential] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiGitHubCredentialTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PaiGitHubCredential>(
      where: where(PaiGitHubCredential.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
