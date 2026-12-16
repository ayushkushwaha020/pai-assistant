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

abstract class PaiSecurityAlert
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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

  static final t = PaiSecurityAlertTable();

  static const db = PaiSecurityAlertRepository._();

  @override
  int? id;

  String externalId;

  String organizationId;

  String eventType;

  String severity;

  String summary;

  String recommendedRemediation;

  String timestampIso;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PaiSecurityAlert]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static PaiSecurityAlertInclude include() {
    return PaiSecurityAlertInclude._();
  }

  static PaiSecurityAlertIncludeList includeList({
    _is.WhereExpressionBuilder<PaiSecurityAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiSecurityAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiSecurityAlertTable>? orderByList,
    PaiSecurityAlertInclude? include,
  }) {
    return PaiSecurityAlertIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiSecurityAlert.t),
      orderByList: orderByList?.call(PaiSecurityAlert.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class PaiSecurityAlertUpdateTable
    extends _is.UpdateTable<PaiSecurityAlertTable> {
  PaiSecurityAlertUpdateTable(super.table);

  _is.ColumnValue<String, String> externalId(String value) => _is.ColumnValue(
    table.externalId,
    value,
  );

  _is.ColumnValue<String, String> organizationId(String value) =>
      _is.ColumnValue(
        table.organizationId,
        value,
      );

  _is.ColumnValue<String, String> eventType(String value) => _is.ColumnValue(
    table.eventType,
    value,
  );

  _is.ColumnValue<String, String> severity(String value) => _is.ColumnValue(
    table.severity,
    value,
  );

  _is.ColumnValue<String, String> summary(String value) => _is.ColumnValue(
    table.summary,
    value,
  );

  _is.ColumnValue<String, String> recommendedRemediation(String value) =>
      _is.ColumnValue(
        table.recommendedRemediation,
        value,
      );

  _is.ColumnValue<String, String> timestampIso(String value) => _is.ColumnValue(
    table.timestampIso,
    value,
  );
}

class PaiSecurityAlertTable extends _is.Table<int?> {
  PaiSecurityAlertTable({super.tableRelation})
    : super(tableName: 'pai_security_alert') {
    updateTable = PaiSecurityAlertUpdateTable(this);
    externalId = _is.ColumnString(
      'externalId',
      this,
    );
    organizationId = _is.ColumnString(
      'organizationId',
      this,
    );
    eventType = _is.ColumnString(
      'eventType',
      this,
    );
    severity = _is.ColumnString(
      'severity',
      this,
    );
    summary = _is.ColumnString(
      'summary',
      this,
    );
    recommendedRemediation = _is.ColumnString(
      'recommendedRemediation',
      this,
    );
    timestampIso = _is.ColumnString(
      'timestampIso',
      this,
    );
  }

  late final PaiSecurityAlertUpdateTable updateTable;

  late final _is.ColumnString externalId;

  late final _is.ColumnString organizationId;

  late final _is.ColumnString eventType;

  late final _is.ColumnString severity;

  late final _is.ColumnString summary;

  late final _is.ColumnString recommendedRemediation;

  late final _is.ColumnString timestampIso;

  @override
  List<_is.Column> get columns => [
    id,
    externalId,
    organizationId,
    eventType,
    severity,
    summary,
    recommendedRemediation,
    timestampIso,
  ];
}

class PaiSecurityAlertInclude extends _is.IncludeObject {
  PaiSecurityAlertInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PaiSecurityAlert.t;
}

class PaiSecurityAlertIncludeList extends _is.IncludeList {
  PaiSecurityAlertIncludeList._({
    _is.WhereExpressionBuilder<PaiSecurityAlertTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PaiSecurityAlert.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PaiSecurityAlert.t;
}

class PaiSecurityAlertRepository {
  const PaiSecurityAlertRepository._();

  /// Returns a list of [PaiSecurityAlert]s matching the given query parameters.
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
  Future<List<PaiSecurityAlert>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiSecurityAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiSecurityAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiSecurityAlertTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PaiSecurityAlert>(
      where: where?.call(PaiSecurityAlert.t),
      orderBy: orderBy?.call(PaiSecurityAlert.t),
      orderByList: orderByList?.call(PaiSecurityAlert.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PaiSecurityAlert]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PaiSecurityAlert.t`.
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
  _ida.Stream<List<PaiSecurityAlert>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiSecurityAlertTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiSecurityAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiSecurityAlertTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PaiSecurityAlert>(
      where: where?.call(PaiSecurityAlert.t),
      orderBy: orderBy?.call(PaiSecurityAlert.t),
      orderByList: orderByList?.call(PaiSecurityAlert.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PaiSecurityAlert] matching the given query parameters.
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
  Future<PaiSecurityAlert?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiSecurityAlertTable>? where,
    int? offset,
    _is.OrderByBuilder<PaiSecurityAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiSecurityAlertTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PaiSecurityAlert>(
      where: where?.call(PaiSecurityAlert.t),
      orderBy: orderBy?.call(PaiSecurityAlert.t),
      orderByList: orderByList?.call(PaiSecurityAlert.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PaiSecurityAlert] by its [id] or null if no such row exists.
  Future<PaiSecurityAlert?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PaiSecurityAlert>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PaiSecurityAlert]s in the list and returns the inserted rows.
  ///
  /// The returned [PaiSecurityAlert]s will have their `id` fields set.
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
  Future<List<PaiSecurityAlert>> insert(
    _is.DatabaseSession session,
    List<PaiSecurityAlert> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PaiSecurityAlert>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PaiSecurityAlert] and returns the inserted row.
  ///
  /// The returned [PaiSecurityAlert] will have its `id` field set.
  Future<PaiSecurityAlert> insertRow(
    _is.DatabaseSession session,
    PaiSecurityAlert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PaiSecurityAlert>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PaiSecurityAlert]s in the list and returns the resulting rows.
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
  /// The returned [PaiSecurityAlert]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiSecurityAlert>> upsert(
    _is.DatabaseSession session,
    List<PaiSecurityAlert> rows, {
    required _is.ColumnSelections<PaiSecurityAlertTable> conflictColumns,
    _is.ColumnSelections<PaiSecurityAlertTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiSecurityAlertTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PaiSecurityAlert>(
      rows,
      conflictColumns: conflictColumns(PaiSecurityAlert.t),
      updateColumns: updateColumns?.call(PaiSecurityAlert.t),
      updateWhere: updateWhere?.call(PaiSecurityAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PaiSecurityAlert] and returns the resulting row.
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
  /// The returned [PaiSecurityAlert] will have its `id` field set.
  Future<PaiSecurityAlert?> upsertRow(
    _is.DatabaseSession session,
    PaiSecurityAlert row, {
    required _is.ColumnSelections<PaiSecurityAlertTable> conflictColumns,
    _is.ColumnSelections<PaiSecurityAlertTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiSecurityAlertTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PaiSecurityAlert>(
      row,
      conflictColumns: conflictColumns(PaiSecurityAlert.t),
      updateColumns: updateColumns?.call(PaiSecurityAlert.t),
      updateWhere: updateWhere?.call(PaiSecurityAlert.t),
      transaction: transaction,
    );
  }

  /// Updates all [PaiSecurityAlert]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiSecurityAlert>> update(
    _is.DatabaseSession session,
    List<PaiSecurityAlert> rows, {
    _is.ColumnSelections<PaiSecurityAlertTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PaiSecurityAlert>(
      rows,
      columns: columns?.call(PaiSecurityAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PaiSecurityAlert]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PaiSecurityAlert> updateRow(
    _is.DatabaseSession session,
    PaiSecurityAlert row, {
    _is.ColumnSelections<PaiSecurityAlertTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PaiSecurityAlert>(
      row,
      columns: columns?.call(PaiSecurityAlert.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PaiSecurityAlert] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PaiSecurityAlert?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PaiSecurityAlertUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PaiSecurityAlert>(
      id,
      columnValues: columnValues(PaiSecurityAlert.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PaiSecurityAlert]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiSecurityAlert>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PaiSecurityAlertUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<PaiSecurityAlertTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiSecurityAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiSecurityAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PaiSecurityAlert>(
      columnValues: columnValues(PaiSecurityAlert.t.updateTable),
      where: where(PaiSecurityAlert.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiSecurityAlert.t),
      orderByList: orderByList?.call(PaiSecurityAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PaiSecurityAlert]s in the list and returns the deleted rows.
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
  Future<List<PaiSecurityAlert>> delete(
    _is.DatabaseSession session,
    List<PaiSecurityAlert> rows, {
    _is.OrderByBuilder<PaiSecurityAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiSecurityAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PaiSecurityAlert>(
      rows,
      orderBy: orderBy?.call(PaiSecurityAlert.t),
      orderByList: orderByList?.call(PaiSecurityAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PaiSecurityAlert].
  Future<PaiSecurityAlert> deleteRow(
    _is.DatabaseSession session,
    PaiSecurityAlert row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PaiSecurityAlert>(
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
  Future<List<PaiSecurityAlert>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiSecurityAlertTable> where,
    _is.OrderByBuilder<PaiSecurityAlertTable>? orderBy,
    _is.OrderByListBuilder<PaiSecurityAlertTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PaiSecurityAlert>(
      where: where(PaiSecurityAlert.t),
      orderBy: orderBy?.call(PaiSecurityAlert.t),
      orderByList: orderByList?.call(PaiSecurityAlert.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiSecurityAlertTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PaiSecurityAlert>(
      where: where?.call(PaiSecurityAlert.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PaiSecurityAlert] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiSecurityAlertTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PaiSecurityAlert>(
      where: where(PaiSecurityAlert.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
