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

abstract class PaiApprovalItem
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  PaiApprovalItem._({
    this.id,
    required this.externalId,
    required this.organizationId,
    required this.requestingAgent,
    required this.actionType,
    required this.targetResource,
    required this.reason,
    required this.riskLevel,
    required this.potentialImpact,
    required this.status,
    this.mobileDecision,
    this.decidedBy,
    required this.syncedBackToDesktop,
    required this.createdAtIso,
  });

  factory PaiApprovalItem({
    int? id,
    required String externalId,
    required String organizationId,
    required String requestingAgent,
    required String actionType,
    required String targetResource,
    required String reason,
    required String riskLevel,
    required String potentialImpact,
    required String status,
    String? mobileDecision,
    String? decidedBy,
    required bool syncedBackToDesktop,
    required String createdAtIso,
  }) = _PaiApprovalItemImpl;

  factory PaiApprovalItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return PaiApprovalItem(
      id: jsonSerialization['id'] as int?,
      externalId: jsonSerialization['externalId'] as String,
      organizationId: jsonSerialization['organizationId'] as String,
      requestingAgent: jsonSerialization['requestingAgent'] as String,
      actionType: jsonSerialization['actionType'] as String,
      targetResource: jsonSerialization['targetResource'] as String,
      reason: jsonSerialization['reason'] as String,
      riskLevel: jsonSerialization['riskLevel'] as String,
      potentialImpact: jsonSerialization['potentialImpact'] as String,
      status: jsonSerialization['status'] as String,
      mobileDecision: jsonSerialization['mobileDecision'] as String?,
      decidedBy: jsonSerialization['decidedBy'] as String?,
      syncedBackToDesktop: _is.BoolJsonExtension.fromJson(
        jsonSerialization['syncedBackToDesktop'],
      ),
      createdAtIso: jsonSerialization['createdAtIso'] as String,
    );
  }

  static final t = PaiApprovalItemTable();

  static const db = PaiApprovalItemRepository._();

  @override
  int? id;

  String externalId;

  String organizationId;

  String requestingAgent;

  String actionType;

  String targetResource;

  String reason;

  String riskLevel;

  String potentialImpact;

  String status;

  String? mobileDecision;

  String? decidedBy;

  bool syncedBackToDesktop;

  String createdAtIso;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PaiApprovalItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PaiApprovalItem copyWith({
    int? id,
    String? externalId,
    String? organizationId,
    String? requestingAgent,
    String? actionType,
    String? targetResource,
    String? reason,
    String? riskLevel,
    String? potentialImpact,
    String? status,
    String? mobileDecision,
    String? decidedBy,
    bool? syncedBackToDesktop,
    String? createdAtIso,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiApprovalItem',
      if (id != null) 'id': id,
      'externalId': externalId,
      'organizationId': organizationId,
      'requestingAgent': requestingAgent,
      'actionType': actionType,
      'targetResource': targetResource,
      'reason': reason,
      'riskLevel': riskLevel,
      'potentialImpact': potentialImpact,
      'status': status,
      if (mobileDecision != null) 'mobileDecision': mobileDecision,
      if (decidedBy != null) 'decidedBy': decidedBy,
      'syncedBackToDesktop': syncedBackToDesktop,
      'createdAtIso': createdAtIso,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiApprovalItem',
      if (id != null) 'id': id,
      'externalId': externalId,
      'organizationId': organizationId,
      'requestingAgent': requestingAgent,
      'actionType': actionType,
      'targetResource': targetResource,
      'reason': reason,
      'riskLevel': riskLevel,
      'potentialImpact': potentialImpact,
      'status': status,
      if (mobileDecision != null) 'mobileDecision': mobileDecision,
      if (decidedBy != null) 'decidedBy': decidedBy,
      'syncedBackToDesktop': syncedBackToDesktop,
      'createdAtIso': createdAtIso,
    };
  }

  static PaiApprovalItemInclude include() {
    return PaiApprovalItemInclude._();
  }

  static PaiApprovalItemIncludeList includeList({
    _is.WhereExpressionBuilder<PaiApprovalItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiApprovalItemTable>? orderBy,
    _is.OrderByListBuilder<PaiApprovalItemTable>? orderByList,
    PaiApprovalItemInclude? include,
  }) {
    return PaiApprovalItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiApprovalItem.t),
      orderByList: orderByList?.call(PaiApprovalItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiApprovalItemImpl extends PaiApprovalItem {
  _PaiApprovalItemImpl({
    int? id,
    required String externalId,
    required String organizationId,
    required String requestingAgent,
    required String actionType,
    required String targetResource,
    required String reason,
    required String riskLevel,
    required String potentialImpact,
    required String status,
    String? mobileDecision,
    String? decidedBy,
    required bool syncedBackToDesktop,
    required String createdAtIso,
  }) : super._(
         id: id,
         externalId: externalId,
         organizationId: organizationId,
         requestingAgent: requestingAgent,
         actionType: actionType,
         targetResource: targetResource,
         reason: reason,
         riskLevel: riskLevel,
         potentialImpact: potentialImpact,
         status: status,
         mobileDecision: mobileDecision,
         decidedBy: decidedBy,
         syncedBackToDesktop: syncedBackToDesktop,
         createdAtIso: createdAtIso,
       );

  /// Returns a shallow copy of this [PaiApprovalItem]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PaiApprovalItem copyWith({
    Object? id = _Undefined,
    String? externalId,
    String? organizationId,
    String? requestingAgent,
    String? actionType,
    String? targetResource,
    String? reason,
    String? riskLevel,
    String? potentialImpact,
    String? status,
    Object? mobileDecision = _Undefined,
    Object? decidedBy = _Undefined,
    bool? syncedBackToDesktop,
    String? createdAtIso,
  }) {
    return PaiApprovalItem(
      id: id is int? ? id : this.id,
      externalId: externalId ?? this.externalId,
      organizationId: organizationId ?? this.organizationId,
      requestingAgent: requestingAgent ?? this.requestingAgent,
      actionType: actionType ?? this.actionType,
      targetResource: targetResource ?? this.targetResource,
      reason: reason ?? this.reason,
      riskLevel: riskLevel ?? this.riskLevel,
      potentialImpact: potentialImpact ?? this.potentialImpact,
      status: status ?? this.status,
      mobileDecision: mobileDecision is String?
          ? mobileDecision
          : this.mobileDecision,
      decidedBy: decidedBy is String? ? decidedBy : this.decidedBy,
      syncedBackToDesktop: syncedBackToDesktop ?? this.syncedBackToDesktop,
      createdAtIso: createdAtIso ?? this.createdAtIso,
    );
  }
}

class PaiApprovalItemUpdateTable extends _is.UpdateTable<PaiApprovalItemTable> {
  PaiApprovalItemUpdateTable(super.table);

  _is.ColumnValue<String, String> externalId(String value) => _is.ColumnValue(
    table.externalId,
    value,
  );

  _is.ColumnValue<String, String> organizationId(String value) =>
      _is.ColumnValue(
        table.organizationId,
        value,
      );

  _is.ColumnValue<String, String> requestingAgent(String value) =>
      _is.ColumnValue(
        table.requestingAgent,
        value,
      );

  _is.ColumnValue<String, String> actionType(String value) => _is.ColumnValue(
    table.actionType,
    value,
  );

  _is.ColumnValue<String, String> targetResource(String value) =>
      _is.ColumnValue(
        table.targetResource,
        value,
      );

  _is.ColumnValue<String, String> reason(String value) => _is.ColumnValue(
    table.reason,
    value,
  );

  _is.ColumnValue<String, String> riskLevel(String value) => _is.ColumnValue(
    table.riskLevel,
    value,
  );

  _is.ColumnValue<String, String> potentialImpact(String value) =>
      _is.ColumnValue(
        table.potentialImpact,
        value,
      );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> mobileDecision(String? value) =>
      _is.ColumnValue(
        table.mobileDecision,
        value,
      );

  _is.ColumnValue<String, String> decidedBy(String? value) => _is.ColumnValue(
    table.decidedBy,
    value,
  );

  _is.ColumnValue<bool, bool> syncedBackToDesktop(bool value) =>
      _is.ColumnValue(
        table.syncedBackToDesktop,
        value,
      );

  _is.ColumnValue<String, String> createdAtIso(String value) => _is.ColumnValue(
    table.createdAtIso,
    value,
  );
}

class PaiApprovalItemTable extends _is.Table<int?> {
  PaiApprovalItemTable({super.tableRelation})
    : super(tableName: 'pai_approval_item') {
    updateTable = PaiApprovalItemUpdateTable(this);
    externalId = _is.ColumnString(
      'externalId',
      this,
    );
    organizationId = _is.ColumnString(
      'organizationId',
      this,
    );
    requestingAgent = _is.ColumnString(
      'requestingAgent',
      this,
    );
    actionType = _is.ColumnString(
      'actionType',
      this,
    );
    targetResource = _is.ColumnString(
      'targetResource',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
    riskLevel = _is.ColumnString(
      'riskLevel',
      this,
    );
    potentialImpact = _is.ColumnString(
      'potentialImpact',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
    );
    mobileDecision = _is.ColumnString(
      'mobileDecision',
      this,
    );
    decidedBy = _is.ColumnString(
      'decidedBy',
      this,
    );
    syncedBackToDesktop = _is.ColumnBool(
      'syncedBackToDesktop',
      this,
    );
    createdAtIso = _is.ColumnString(
      'createdAtIso',
      this,
    );
  }

  late final PaiApprovalItemUpdateTable updateTable;

  late final _is.ColumnString externalId;

  late final _is.ColumnString organizationId;

  late final _is.ColumnString requestingAgent;

  late final _is.ColumnString actionType;

  late final _is.ColumnString targetResource;

  late final _is.ColumnString reason;

  late final _is.ColumnString riskLevel;

  late final _is.ColumnString potentialImpact;

  late final _is.ColumnString status;

  late final _is.ColumnString mobileDecision;

  late final _is.ColumnString decidedBy;

  late final _is.ColumnBool syncedBackToDesktop;

  late final _is.ColumnString createdAtIso;

  @override
  List<_is.Column> get columns => [
    id,
    externalId,
    organizationId,
    requestingAgent,
    actionType,
    targetResource,
    reason,
    riskLevel,
    potentialImpact,
    status,
    mobileDecision,
    decidedBy,
    syncedBackToDesktop,
    createdAtIso,
  ];
}

class PaiApprovalItemInclude extends _is.IncludeObject {
  PaiApprovalItemInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PaiApprovalItem.t;
}

class PaiApprovalItemIncludeList extends _is.IncludeList {
  PaiApprovalItemIncludeList._({
    _is.WhereExpressionBuilder<PaiApprovalItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PaiApprovalItem.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PaiApprovalItem.t;
}

class PaiApprovalItemRepository {
  const PaiApprovalItemRepository._();

  /// Returns a list of [PaiApprovalItem]s matching the given query parameters.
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
  Future<List<PaiApprovalItem>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiApprovalItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiApprovalItemTable>? orderBy,
    _is.OrderByListBuilder<PaiApprovalItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PaiApprovalItem>(
      where: where?.call(PaiApprovalItem.t),
      orderBy: orderBy?.call(PaiApprovalItem.t),
      orderByList: orderByList?.call(PaiApprovalItem.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PaiApprovalItem]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PaiApprovalItem.t`.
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
  _ida.Stream<List<PaiApprovalItem>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiApprovalItemTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiApprovalItemTable>? orderBy,
    _is.OrderByListBuilder<PaiApprovalItemTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PaiApprovalItem>(
      where: where?.call(PaiApprovalItem.t),
      orderBy: orderBy?.call(PaiApprovalItem.t),
      orderByList: orderByList?.call(PaiApprovalItem.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PaiApprovalItem] matching the given query parameters.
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
  Future<PaiApprovalItem?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiApprovalItemTable>? where,
    int? offset,
    _is.OrderByBuilder<PaiApprovalItemTable>? orderBy,
    _is.OrderByListBuilder<PaiApprovalItemTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PaiApprovalItem>(
      where: where?.call(PaiApprovalItem.t),
      orderBy: orderBy?.call(PaiApprovalItem.t),
      orderByList: orderByList?.call(PaiApprovalItem.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PaiApprovalItem] by its [id] or null if no such row exists.
  Future<PaiApprovalItem?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PaiApprovalItem>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PaiApprovalItem]s in the list and returns the inserted rows.
  ///
  /// The returned [PaiApprovalItem]s will have their `id` fields set.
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
  Future<List<PaiApprovalItem>> insert(
    _is.DatabaseSession session,
    List<PaiApprovalItem> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PaiApprovalItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PaiApprovalItem] and returns the inserted row.
  ///
  /// The returned [PaiApprovalItem] will have its `id` field set.
  Future<PaiApprovalItem> insertRow(
    _is.DatabaseSession session,
    PaiApprovalItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PaiApprovalItem>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PaiApprovalItem]s in the list and returns the resulting rows.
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
  /// The returned [PaiApprovalItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiApprovalItem>> upsert(
    _is.DatabaseSession session,
    List<PaiApprovalItem> rows, {
    required _is.ColumnSelections<PaiApprovalItemTable> conflictColumns,
    _is.ColumnSelections<PaiApprovalItemTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiApprovalItemTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PaiApprovalItem>(
      rows,
      conflictColumns: conflictColumns(PaiApprovalItem.t),
      updateColumns: updateColumns?.call(PaiApprovalItem.t),
      updateWhere: updateWhere?.call(PaiApprovalItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PaiApprovalItem] and returns the resulting row.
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
  /// The returned [PaiApprovalItem] will have its `id` field set.
  Future<PaiApprovalItem?> upsertRow(
    _is.DatabaseSession session,
    PaiApprovalItem row, {
    required _is.ColumnSelections<PaiApprovalItemTable> conflictColumns,
    _is.ColumnSelections<PaiApprovalItemTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiApprovalItemTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PaiApprovalItem>(
      row,
      conflictColumns: conflictColumns(PaiApprovalItem.t),
      updateColumns: updateColumns?.call(PaiApprovalItem.t),
      updateWhere: updateWhere?.call(PaiApprovalItem.t),
      transaction: transaction,
    );
  }

  /// Updates all [PaiApprovalItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiApprovalItem>> update(
    _is.DatabaseSession session,
    List<PaiApprovalItem> rows, {
    _is.ColumnSelections<PaiApprovalItemTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PaiApprovalItem>(
      rows,
      columns: columns?.call(PaiApprovalItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PaiApprovalItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PaiApprovalItem> updateRow(
    _is.DatabaseSession session,
    PaiApprovalItem row, {
    _is.ColumnSelections<PaiApprovalItemTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PaiApprovalItem>(
      row,
      columns: columns?.call(PaiApprovalItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PaiApprovalItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PaiApprovalItem?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PaiApprovalItemUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PaiApprovalItem>(
      id,
      columnValues: columnValues(PaiApprovalItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PaiApprovalItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiApprovalItem>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PaiApprovalItemUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<PaiApprovalItemTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiApprovalItemTable>? orderBy,
    _is.OrderByListBuilder<PaiApprovalItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PaiApprovalItem>(
      columnValues: columnValues(PaiApprovalItem.t.updateTable),
      where: where(PaiApprovalItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiApprovalItem.t),
      orderByList: orderByList?.call(PaiApprovalItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PaiApprovalItem]s in the list and returns the deleted rows.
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
  Future<List<PaiApprovalItem>> delete(
    _is.DatabaseSession session,
    List<PaiApprovalItem> rows, {
    _is.OrderByBuilder<PaiApprovalItemTable>? orderBy,
    _is.OrderByListBuilder<PaiApprovalItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PaiApprovalItem>(
      rows,
      orderBy: orderBy?.call(PaiApprovalItem.t),
      orderByList: orderByList?.call(PaiApprovalItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PaiApprovalItem].
  Future<PaiApprovalItem> deleteRow(
    _is.DatabaseSession session,
    PaiApprovalItem row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PaiApprovalItem>(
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
  Future<List<PaiApprovalItem>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiApprovalItemTable> where,
    _is.OrderByBuilder<PaiApprovalItemTable>? orderBy,
    _is.OrderByListBuilder<PaiApprovalItemTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PaiApprovalItem>(
      where: where(PaiApprovalItem.t),
      orderBy: orderBy?.call(PaiApprovalItem.t),
      orderByList: orderByList?.call(PaiApprovalItem.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiApprovalItemTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PaiApprovalItem>(
      where: where?.call(PaiApprovalItem.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PaiApprovalItem] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiApprovalItemTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PaiApprovalItem>(
      where: where(PaiApprovalItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
