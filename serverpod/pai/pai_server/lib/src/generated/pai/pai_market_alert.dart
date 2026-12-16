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

abstract class PaiMarketAlert
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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

  static final t = PaiMarketAlertTable();

  static const db = PaiMarketAlertRepository._();

  @override
  int? id;

  String externalId;

  String organizationId;

  String competitorName;

  String detectedChange;

  String confidenceLevel;

  String uncertainty;

  String suggestedAction;

  String sourceUrl;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PaiMarketAlert]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static PaiMarketAlertInclude include() {
    return PaiMarketAlertInclude._();
  }

  static PaiMarketAlertIncludeList includeList({
    _is.WhereExpressionBuilder<PaiMarketAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiMarketAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiMarketAlertTable>? orderByList,
    PaiMarketAlertInclude? include,
  }) {
    return PaiMarketAlertIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiMarketAlert.t),
      orderByList: orderByList?.call(PaiMarketAlert.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class PaiMarketAlertUpdateTable extends _is.UpdateTable<PaiMarketAlertTable> {
  PaiMarketAlertUpdateTable(super.table);

  _is.ColumnValue<String, String> externalId(String value) => _is.ColumnValue(
    table.externalId,
    value,
  );

  _is.ColumnValue<String, String> organizationId(String value) =>
      _is.ColumnValue(
        table.organizationId,
        value,
      );

  _is.ColumnValue<String, String> competitorName(String value) =>
      _is.ColumnValue(
        table.competitorName,
        value,
      );

  _is.ColumnValue<String, String> detectedChange(String value) =>
      _is.ColumnValue(
        table.detectedChange,
        value,
      );

  _is.ColumnValue<String, String> confidenceLevel(String value) =>
      _is.ColumnValue(
        table.confidenceLevel,
        value,
      );

  _is.ColumnValue<String, String> uncertainty(String value) => _is.ColumnValue(
    table.uncertainty,
    value,
  );

  _is.ColumnValue<String, String> suggestedAction(String value) =>
      _is.ColumnValue(
        table.suggestedAction,
        value,
      );

  _is.ColumnValue<String, String> sourceUrl(String value) => _is.ColumnValue(
    table.sourceUrl,
    value,
  );
}

class PaiMarketAlertTable extends _is.Table<int?> {
  PaiMarketAlertTable({super.tableRelation})
    : super(tableName: 'pai_market_alert') {
    updateTable = PaiMarketAlertUpdateTable(this);
    externalId = _is.ColumnString(
      'externalId',
      this,
    );
    organizationId = _is.ColumnString(
      'organizationId',
      this,
    );
    competitorName = _is.ColumnString(
      'competitorName',
      this,
    );
    detectedChange = _is.ColumnString(
      'detectedChange',
      this,
    );
    confidenceLevel = _is.ColumnString(
      'confidenceLevel',
      this,
    );
    uncertainty = _is.ColumnString(
      'uncertainty',
      this,
    );
    suggestedAction = _is.ColumnString(
      'suggestedAction',
      this,
    );
    sourceUrl = _is.ColumnString(
      'sourceUrl',
      this,
    );
  }

  late final PaiMarketAlertUpdateTable updateTable;

  late final _is.ColumnString externalId;

  late final _is.ColumnString organizationId;

  late final _is.ColumnString competitorName;

  late final _is.ColumnString detectedChange;

  late final _is.ColumnString confidenceLevel;

  late final _is.ColumnString uncertainty;

  late final _is.ColumnString suggestedAction;

  late final _is.ColumnString sourceUrl;

  @override
  List<_is.Column> get columns => [
    id,
    externalId,
    organizationId,
    competitorName,
    detectedChange,
    confidenceLevel,
    uncertainty,
    suggestedAction,
    sourceUrl,
  ];
}

class PaiMarketAlertInclude extends _is.IncludeObject {
  PaiMarketAlertInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PaiMarketAlert.t;
}

class PaiMarketAlertIncludeList extends _is.IncludeList {
  PaiMarketAlertIncludeList._({
    _is.WhereExpressionBuilder<PaiMarketAlertTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PaiMarketAlert.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PaiMarketAlert.t;
}

class PaiMarketAlertRepository {
  const PaiMarketAlertRepository._();

  /// Returns a list of [PaiMarketAlert]s matching the given query parameters.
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
  Future<List<PaiMarketAlert>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiMarketAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiMarketAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiMarketAlertTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PaiMarketAlert>(
      where: where?.call(PaiMarketAlert.t),
      orderBy: orderBy?.call(PaiMarketAlert.t),
      orderByList: orderByList?.call(PaiMarketAlert.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PaiMarketAlert]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PaiMarketAlert.t`.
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
  _ida.Stream<List<PaiMarketAlert>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiMarketAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiMarketAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiMarketAlertTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PaiMarketAlert>(
      where: where?.call(PaiMarketAlert.t),
      orderBy: orderBy?.call(PaiMarketAlert.t),
      orderByList: orderByList?.call(PaiMarketAlert.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PaiMarketAlert] matching the given query parameters.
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
  Future<PaiMarketAlert?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiMarketAlertTable>? where,
    int? offset,
    _is.OrderByBuilder<PaiMarketAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiMarketAlertTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PaiMarketAlert>(
      where: where?.call(PaiMarketAlert.t),
      orderBy: orderBy?.call(PaiMarketAlert.t),
      orderByList: orderByList?.call(PaiMarketAlert.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PaiMarketAlert] by its [id] or null if no such row exists.
  Future<PaiMarketAlert?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PaiMarketAlert>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PaiMarketAlert]s in the list and returns the inserted rows.
  ///
  /// The returned [PaiMarketAlert]s will have their `id` fields set.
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
  Future<List<PaiMarketAlert>> insert(
    _is.DatabaseSession session,
    List<PaiMarketAlert> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PaiMarketAlert>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PaiMarketAlert] and returns the inserted row.
  ///
  /// The returned [PaiMarketAlert] will have its `id` field set.
  Future<PaiMarketAlert> insertRow(
    _is.DatabaseSession session,
    PaiMarketAlert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PaiMarketAlert>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PaiMarketAlert]s in the list and returns the resulting rows.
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
  /// The returned [PaiMarketAlert]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiMarketAlert>> upsert(
    _is.DatabaseSession session,
    List<PaiMarketAlert> rows, {
    required _is.ColumnSelections<PaiMarketAlertTable> conflictColumns,
    _is.ColumnSelections<PaiMarketAlertTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiMarketAlertTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PaiMarketAlert>(
      rows,
      conflictColumns: conflictColumns(PaiMarketAlert.t),
      updateColumns: updateColumns?.call(PaiMarketAlert.t),
      updateWhere: updateWhere?.call(PaiMarketAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PaiMarketAlert] and returns the resulting row.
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
  /// The returned [PaiMarketAlert] will have its `id` field set.
  Future<PaiMarketAlert?> upsertRow(
    _is.DatabaseSession session,
    PaiMarketAlert row, {
    required _is.ColumnSelections<PaiMarketAlertTable> conflictColumns,
    _is.ColumnSelections<PaiMarketAlertTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiMarketAlertTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PaiMarketAlert>(
      row,
      conflictColumns: conflictColumns(PaiMarketAlert.t),
      updateColumns: updateColumns?.call(PaiMarketAlert.t),
      updateWhere: updateWhere?.call(PaiMarketAlert.t),
      transaction: transaction,
    );
  }

  /// Updates all [PaiMarketAlert]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiMarketAlert>> update(
    _is.DatabaseSession session,
    List<PaiMarketAlert> rows, {
    _is.ColumnSelections<PaiMarketAlertTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PaiMarketAlert>(
      rows,
      columns: columns?.call(PaiMarketAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PaiMarketAlert]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PaiMarketAlert> updateRow(
    _is.DatabaseSession session,
    PaiMarketAlert row, {
    _is.ColumnSelections<PaiMarketAlertTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PaiMarketAlert>(
      row,
      columns: columns?.call(PaiMarketAlert.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PaiMarketAlert] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PaiMarketAlert?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PaiMarketAlertUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PaiMarketAlert>(
      id,
      columnValues: columnValues(PaiMarketAlert.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PaiMarketAlert]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiMarketAlert>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PaiMarketAlertUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<PaiMarketAlertTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiMarketAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiMarketAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PaiMarketAlert>(
      columnValues: columnValues(PaiMarketAlert.t.updateTable),
      where: where(PaiMarketAlert.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiMarketAlert.t),
      orderByList: orderByList?.call(PaiMarketAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PaiMarketAlert]s in the list and returns the deleted rows.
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
  Future<List<PaiMarketAlert>> delete(
    _is.DatabaseSession session,
    List<PaiMarketAlert> rows, {
    _is.OrderByBuilder<PaiMarketAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiMarketAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PaiMarketAlert>(
      rows,
      orderBy: orderBy?.call(PaiMarketAlert.t),
      orderByList: orderByList?.call(PaiMarketAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PaiMarketAlert].
  Future<PaiMarketAlert> deleteRow(
    _is.DatabaseSession session,
    PaiMarketAlert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PaiMarketAlert>(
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
  Future<List<PaiMarketAlert>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiMarketAlertTable> where,
    _is.OrderByBuilder<PaiMarketAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiMarketAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PaiMarketAlert>(
      where: where(PaiMarketAlert.t),
      orderBy: orderBy?.call(PaiMarketAlert.t),
      orderByList: orderByList?.call(PaiMarketAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiMarketAlertTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PaiMarketAlert>(
      where: where?.call(PaiMarketAlert.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PaiMarketAlert] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiMarketAlertTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PaiMarketAlert>(
      where: where(PaiMarketAlert.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
