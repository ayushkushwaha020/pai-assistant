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

abstract class PaiMobileCommand
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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

  static final t = PaiMobileCommandTable();

  static const db = PaiMobileCommandRepository._();

  @override
  int? id;

  String organizationId;

  String commandType;

  String instruction;

  String status;

  String? responseSummary;

  String createdAtIso;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PaiMobileCommand]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static PaiMobileCommandInclude include() {
    return PaiMobileCommandInclude._();
  }

  static PaiMobileCommandIncludeList includeList({
    _is.WhereExpressionBuilder<PaiMobileCommandTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiMobileCommandTable>? orderBy,
    _is.OrderByListBuilder<PaiMobileCommandTable>? orderByList,
    PaiMobileCommandInclude? include,
  }) {
    return PaiMobileCommandIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiMobileCommand.t),
      orderByList: orderByList?.call(PaiMobileCommand.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class PaiMobileCommandUpdateTable
    extends _is.UpdateTable<PaiMobileCommandTable> {
  PaiMobileCommandUpdateTable(super.table);

  _is.ColumnValue<String, String> organizationId(String value) =>
      _is.ColumnValue(
        table.organizationId,
        value,
      );

  _is.ColumnValue<String, String> commandType(String value) => _is.ColumnValue(
    table.commandType,
    value,
  );

  _is.ColumnValue<String, String> instruction(String value) => _is.ColumnValue(
    table.instruction,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> responseSummary(String? value) =>
      _is.ColumnValue(
        table.responseSummary,
        value,
      );

  _is.ColumnValue<String, String> createdAtIso(String value) => _is.ColumnValue(
    table.createdAtIso,
    value,
  );
}

class PaiMobileCommandTable extends _is.Table<int?> {
  PaiMobileCommandTable({super.tableRelation})
    : super(tableName: 'pai_mobile_command') {
    updateTable = PaiMobileCommandUpdateTable(this);
    organizationId = _is.ColumnString(
      'organizationId',
      this,
    );
    commandType = _is.ColumnString(
      'commandType',
      this,
    );
    instruction = _is.ColumnString(
      'instruction',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    responseSummary = _is.ColumnString(
      'responseSummary',
      this,
    );
    createdAtIso = _is.ColumnString(
      'createdAtIso',
      this,
    );
  }

  late final PaiMobileCommandUpdateTable updateTable;

  late final _is.ColumnString organizationId;

  late final _is.ColumnString commandType;

  late final _is.ColumnString instruction;

  late final _is.ColumnString status;

  late final _is.ColumnString responseSummary;

  late final _is.ColumnString createdAtIso;

  @override
  List<_is.Column> get columns => [
    id,
    organizationId,
    commandType,
    instruction,
    status,
    responseSummary,
    createdAtIso,
  ];
}

class PaiMobileCommandInclude extends _is.IncludeObject {
  PaiMobileCommandInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PaiMobileCommand.t;
}

class PaiMobileCommandIncludeList extends _is.IncludeList {
  PaiMobileCommandIncludeList._({
    _is.WhereExpressionBuilder<PaiMobileCommandTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PaiMobileCommand.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PaiMobileCommand.t;
}

class PaiMobileCommandRepository {
  const PaiMobileCommandRepository._();

  /// Returns a list of [PaiMobileCommand]s matching the given query parameters.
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
  Future<List<PaiMobileCommand>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiMobileCommandTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiMobileCommandTable>? orderBy,
    _is.OrderByListBuilder<PaiMobileCommandTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PaiMobileCommand>(
      where: where?.call(PaiMobileCommand.t),
      orderBy: orderBy?.call(PaiMobileCommand.t),
      orderByList: orderByList?.call(PaiMobileCommand.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PaiMobileCommand]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PaiMobileCommand.t`.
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
  _ida.Stream<List<PaiMobileCommand>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiMobileCommandTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiMobileCommandTable>? orderBy,
    _is.OrderByListBuilder<PaiMobileCommandTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PaiMobileCommand>(
      where: where?.call(PaiMobileCommand.t),
      orderBy: orderBy?.call(PaiMobileCommand.t),
      orderByList: orderByList?.call(PaiMobileCommand.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PaiMobileCommand] matching the given query parameters.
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
  Future<PaiMobileCommand?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiMobileCommandTable>? where,
    int? offset,
    _is.OrderByBuilder<PaiMobileCommandTable>? orderBy,
    _is.OrderByListBuilder<PaiMobileCommandTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PaiMobileCommand>(
      where: where?.call(PaiMobileCommand.t),
      orderBy: orderBy?.call(PaiMobileCommand.t),
      orderByList: orderByList?.call(PaiMobileCommand.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PaiMobileCommand] by its [id] or null if no such row exists.
  Future<PaiMobileCommand?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PaiMobileCommand>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PaiMobileCommand]s in the list and returns the inserted rows.
  ///
  /// The returned [PaiMobileCommand]s will have their `id` fields set.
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
  Future<List<PaiMobileCommand>> insert(
    _is.DatabaseSession session,
    List<PaiMobileCommand> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PaiMobileCommand>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PaiMobileCommand] and returns the inserted row.
  ///
  /// The returned [PaiMobileCommand] will have its `id` field set.
  Future<PaiMobileCommand> insertRow(
    _is.DatabaseSession session,
    PaiMobileCommand row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PaiMobileCommand>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PaiMobileCommand]s in the list and returns the resulting rows.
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
  /// The returned [PaiMobileCommand]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiMobileCommand>> upsert(
    _is.DatabaseSession session,
    List<PaiMobileCommand> rows, {
    required _is.ColumnSelections<PaiMobileCommandTable> conflictColumns,
    _is.ColumnSelections<PaiMobileCommandTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiMobileCommandTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PaiMobileCommand>(
      rows,
      conflictColumns: conflictColumns(PaiMobileCommand.t),
      updateColumns: updateColumns?.call(PaiMobileCommand.t),
      updateWhere: updateWhere?.call(PaiMobileCommand.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PaiMobileCommand] and returns the resulting row.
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
  /// The returned [PaiMobileCommand] will have its `id` field set.
  Future<PaiMobileCommand?> upsertRow(
    _is.DatabaseSession session,
    PaiMobileCommand row, {
    required _is.ColumnSelections<PaiMobileCommandTable> conflictColumns,
    _is.ColumnSelections<PaiMobileCommandTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiMobileCommandTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PaiMobileCommand>(
      row,
      conflictColumns: conflictColumns(PaiMobileCommand.t),
      updateColumns: updateColumns?.call(PaiMobileCommand.t),
      updateWhere: updateWhere?.call(PaiMobileCommand.t),
      transaction: transaction,
    );
  }

  /// Updates all [PaiMobileCommand]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiMobileCommand>> update(
    _is.DatabaseSession session,
    List<PaiMobileCommand> rows, {
    _is.ColumnSelections<PaiMobileCommandTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PaiMobileCommand>(
      rows,
      columns: columns?.call(PaiMobileCommand.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PaiMobileCommand]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PaiMobileCommand> updateRow(
    _is.DatabaseSession session,
    PaiMobileCommand row, {
    _is.ColumnSelections<PaiMobileCommandTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PaiMobileCommand>(
      row,
      columns: columns?.call(PaiMobileCommand.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PaiMobileCommand] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PaiMobileCommand?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PaiMobileCommandUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PaiMobileCommand>(
      id,
      columnValues: columnValues(PaiMobileCommand.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PaiMobileCommand]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiMobileCommand>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PaiMobileCommandUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<PaiMobileCommandTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiMobileCommandTable>? orderBy,
    _is.OrderByListBuilder<PaiMobileCommandTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PaiMobileCommand>(
      columnValues: columnValues(PaiMobileCommand.t.updateTable),
      where: where(PaiMobileCommand.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiMobileCommand.t),
      orderByList: orderByList?.call(PaiMobileCommand.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PaiMobileCommand]s in the list and returns the deleted rows.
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
  Future<List<PaiMobileCommand>> delete(
    _is.DatabaseSession session,
    List<PaiMobileCommand> rows, {
    _is.OrderByBuilder<PaiMobileCommandTable>? orderBy,
    _is.OrderByListBuilder<PaiMobileCommandTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PaiMobileCommand>(
      rows,
      orderBy: orderBy?.call(PaiMobileCommand.t),
      orderByList: orderByList?.call(PaiMobileCommand.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PaiMobileCommand].
  Future<PaiMobileCommand> deleteRow(
    _is.DatabaseSession session,
    PaiMobileCommand row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PaiMobileCommand>(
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
  Future<List<PaiMobileCommand>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiMobileCommandTable> where,
    _is.OrderByBuilder<PaiMobileCommandTable>? orderBy,
    _is.OrderByListBuilder<PaiMobileCommandTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PaiMobileCommand>(
      where: where(PaiMobileCommand.t),
      orderBy: orderBy?.call(PaiMobileCommand.t),
      orderByList: orderByList?.call(PaiMobileCommand.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiMobileCommandTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PaiMobileCommand>(
      where: where?.call(PaiMobileCommand.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PaiMobileCommand] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiMobileCommandTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PaiMobileCommand>(
      where: where(PaiMobileCommand.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
