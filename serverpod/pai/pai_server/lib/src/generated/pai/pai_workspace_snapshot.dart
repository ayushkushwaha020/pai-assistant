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

abstract class PaiWorkspaceSnapshot
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  PaiWorkspaceSnapshot._({
    this.id,
    required this.organizationId,
    required this.organizationName,
    required this.delayedOrdersCount,
    required this.overdueInvoicesCount,
    required this.revenueAtRiskUsd,
    required this.openSecurityFindings,
    required this.activeMarketAlerts,
    required this.verifiedReceiptsCount,
    required this.effectProofChainIntact,
    required this.emergencyPaused,
    required this.lastSyncedAtIso,
  });

  factory PaiWorkspaceSnapshot({
    int? id,
    required String organizationId,
    required String organizationName,
    required int delayedOrdersCount,
    required int overdueInvoicesCount,
    required double revenueAtRiskUsd,
    required int openSecurityFindings,
    required int activeMarketAlerts,
    required int verifiedReceiptsCount,
    required bool effectProofChainIntact,
    required bool emergencyPaused,
    required String lastSyncedAtIso,
  }) = _PaiWorkspaceSnapshotImpl;

  factory PaiWorkspaceSnapshot.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PaiWorkspaceSnapshot(
      id: jsonSerialization['id'] as int?,
      organizationId: jsonSerialization['organizationId'] as String,
      organizationName: jsonSerialization['organizationName'] as String,
      delayedOrdersCount: jsonSerialization['delayedOrdersCount'] as int,
      overdueInvoicesCount: jsonSerialization['overdueInvoicesCount'] as int,
      revenueAtRiskUsd: (jsonSerialization['revenueAtRiskUsd'] as num)
          .toDouble(),
      openSecurityFindings: jsonSerialization['openSecurityFindings'] as int,
      activeMarketAlerts: jsonSerialization['activeMarketAlerts'] as int,
      verifiedReceiptsCount: jsonSerialization['verifiedReceiptsCount'] as int,
      effectProofChainIntact: _is.BoolJsonExtension.fromJson(
        jsonSerialization['effectProofChainIntact'],
      ),
      emergencyPaused: _is.BoolJsonExtension.fromJson(
        jsonSerialization['emergencyPaused'],
      ),
      lastSyncedAtIso: jsonSerialization['lastSyncedAtIso'] as String,
    );
  }

  static final t = PaiWorkspaceSnapshotTable();

  static const db = PaiWorkspaceSnapshotRepository._();

  @override
  int? id;

  String organizationId;

  String organizationName;

  int delayedOrdersCount;

  int overdueInvoicesCount;

  double revenueAtRiskUsd;

  int openSecurityFindings;

  int activeMarketAlerts;

  int verifiedReceiptsCount;

  bool effectProofChainIntact;

  bool emergencyPaused;

  String lastSyncedAtIso;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PaiWorkspaceSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PaiWorkspaceSnapshot copyWith({
    int? id,
    String? organizationId,
    String? organizationName,
    int? delayedOrdersCount,
    int? overdueInvoicesCount,
    double? revenueAtRiskUsd,
    int? openSecurityFindings,
    int? activeMarketAlerts,
    int? verifiedReceiptsCount,
    bool? effectProofChainIntact,
    bool? emergencyPaused,
    String? lastSyncedAtIso,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiWorkspaceSnapshot',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'delayedOrdersCount': delayedOrdersCount,
      'overdueInvoicesCount': overdueInvoicesCount,
      'revenueAtRiskUsd': revenueAtRiskUsd,
      'openSecurityFindings': openSecurityFindings,
      'activeMarketAlerts': activeMarketAlerts,
      'verifiedReceiptsCount': verifiedReceiptsCount,
      'effectProofChainIntact': effectProofChainIntact,
      'emergencyPaused': emergencyPaused,
      'lastSyncedAtIso': lastSyncedAtIso,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiWorkspaceSnapshot',
      if (id != null) 'id': id,
      'organizationId': organizationId,
      'organizationName': organizationName,
      'delayedOrdersCount': delayedOrdersCount,
      'overdueInvoicesCount': overdueInvoicesCount,
      'revenueAtRiskUsd': revenueAtRiskUsd,
      'openSecurityFindings': openSecurityFindings,
      'activeMarketAlerts': activeMarketAlerts,
      'verifiedReceiptsCount': verifiedReceiptsCount,
      'effectProofChainIntact': effectProofChainIntact,
      'emergencyPaused': emergencyPaused,
      'lastSyncedAtIso': lastSyncedAtIso,
    };
  }

  static PaiWorkspaceSnapshotInclude include() {
    return PaiWorkspaceSnapshotInclude._();
  }

  static PaiWorkspaceSnapshotIncludeList includeList({
    _is.WhereExpressionBuilder<PaiWorkspaceSnapshotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiWorkspaceSnapshotTable>? orderBy,
    _is.OrderByListBuilder<PaiWorkspaceSnapshotTable>? orderByList,
    PaiWorkspaceSnapshotInclude? include,
  }) {
    return PaiWorkspaceSnapshotIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiWorkspaceSnapshot.t),
      orderByList: orderByList?.call(PaiWorkspaceSnapshot.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiWorkspaceSnapshotImpl extends PaiWorkspaceSnapshot {
  _PaiWorkspaceSnapshotImpl({
    int? id,
    required String organizationId,
    required String organizationName,
    required int delayedOrdersCount,
    required int overdueInvoicesCount,
    required double revenueAtRiskUsd,
    required int openSecurityFindings,
    required int activeMarketAlerts,
    required int verifiedReceiptsCount,
    required bool effectProofChainIntact,
    required bool emergencyPaused,
    required String lastSyncedAtIso,
  }) : super._(
         id: id,
         organizationId: organizationId,
         organizationName: organizationName,
         delayedOrdersCount: delayedOrdersCount,
         overdueInvoicesCount: overdueInvoicesCount,
         revenueAtRiskUsd: revenueAtRiskUsd,
         openSecurityFindings: openSecurityFindings,
         activeMarketAlerts: activeMarketAlerts,
         verifiedReceiptsCount: verifiedReceiptsCount,
         effectProofChainIntact: effectProofChainIntact,
         emergencyPaused: emergencyPaused,
         lastSyncedAtIso: lastSyncedAtIso,
       );

  /// Returns a shallow copy of this [PaiWorkspaceSnapshot]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PaiWorkspaceSnapshot copyWith({
    Object? id = _Undefined,
    String? organizationId,
    String? organizationName,
    int? delayedOrdersCount,
    int? overdueInvoicesCount,
    double? revenueAtRiskUsd,
    int? openSecurityFindings,
    int? activeMarketAlerts,
    int? verifiedReceiptsCount,
    bool? effectProofChainIntact,
    bool? emergencyPaused,
    String? lastSyncedAtIso,
  }) {
    return PaiWorkspaceSnapshot(
      id: id is int? ? id : this.id,
      organizationId: organizationId ?? this.organizationId,
      organizationName: organizationName ?? this.organizationName,
      delayedOrdersCount: delayedOrdersCount ?? this.delayedOrdersCount,
      overdueInvoicesCount: overdueInvoicesCount ?? this.overdueInvoicesCount,
      revenueAtRiskUsd: revenueAtRiskUsd ?? this.revenueAtRiskUsd,
      openSecurityFindings: openSecurityFindings ?? this.openSecurityFindings,
      activeMarketAlerts: activeMarketAlerts ?? this.activeMarketAlerts,
      verifiedReceiptsCount:
          verifiedReceiptsCount ?? this.verifiedReceiptsCount,
      effectProofChainIntact:
          effectProofChainIntact ?? this.effectProofChainIntact,
      emergencyPaused: emergencyPaused ?? this.emergencyPaused,
      lastSyncedAtIso: lastSyncedAtIso ?? this.lastSyncedAtIso,
    );
  }
}

class PaiWorkspaceSnapshotUpdateTable
    extends _is.UpdateTable<PaiWorkspaceSnapshotTable> {
  PaiWorkspaceSnapshotUpdateTable(super.table);

  _is.ColumnValue<String, String> organizationId(String value) =>
      _is.ColumnValue(
        table.organizationId,
        value,
      );

  _is.ColumnValue<String, String> organizationName(String value) =>
      _is.ColumnValue(
        table.organizationName,
        value,
      );

  _is.ColumnValue<int, int> delayedOrdersCount(int value) => _is.ColumnValue(
    table.delayedOrdersCount,
    value,
  );

  _is.ColumnValue<int, int> overdueInvoicesCount(int value) => _is.ColumnValue(
    table.overdueInvoicesCount,
    value,
  );

  _is.ColumnValue<double, double> revenueAtRiskUsd(double value) =>
      _is.ColumnValue(
        table.revenueAtRiskUsd,
        value,
      );

  _is.ColumnValue<int, int> openSecurityFindings(int value) => _is.ColumnValue(
    table.openSecurityFindings,
    value,
  );

  _is.ColumnValue<int, int> activeMarketAlerts(int value) => _is.ColumnValue(
    table.activeMarketAlerts,
    value,
  );

  _is.ColumnValue<int, int> verifiedReceiptsCount(int value) => _is.ColumnValue(
    table.verifiedReceiptsCount,
    value,
  );

  _is.ColumnValue<bool, bool> effectProofChainIntact(bool value) =>
      _is.ColumnValue(
        table.effectProofChainIntact,
        value,
      );

  _is.ColumnValue<bool, bool> emergencyPaused(bool value) => _is.ColumnValue(
    table.emergencyPaused,
    value,
  );

  _is.ColumnValue<String, String> lastSyncedAtIso(String value) =>
      _is.ColumnValue(
        table.lastSyncedAtIso,
        value,
      );
}

class PaiWorkspaceSnapshotTable extends _is.Table<int?> {
  PaiWorkspaceSnapshotTable({super.tableRelation})
    : super(tableName: 'pai_workspace_snapshot') {
    updateTable = PaiWorkspaceSnapshotUpdateTable(this);
    organizationId = _is.ColumnString(
      'organizationId',
      this,
    );
    organizationName = _is.ColumnString(
      'organizationName',
      this,
    );
    delayedOrdersCount = _is.ColumnInt(
      'delayedOrdersCount',
      this,
    );
    overdueInvoicesCount = _is.ColumnInt(
      'overdueInvoicesCount',
      this,
    );
    revenueAtRiskUsd = _is.ColumnDouble(
      'revenueAtRiskUsd',
      this,
    );
    openSecurityFindings = _is.ColumnInt(
      'openSecurityFindings',
      this,
    );
    activeMarketAlerts = _is.ColumnInt(
      'activeMarketAlerts',
      this,
    );
    verifiedReceiptsCount = _is.ColumnInt(
      'verifiedReceiptsCount',
      this,
    );
    effectProofChainIntact = _is.ColumnBool(
      'effectProofChainIntact',
      this,
    );
    emergencyPaused = _is.ColumnBool(
      'emergencyPaused',
      this,
    );
    lastSyncedAtIso = _is.ColumnString(
      'lastSyncedAtIso',
      this,
    );
  }

  late final PaiWorkspaceSnapshotUpdateTable updateTable;

  late final _is.ColumnString organizationId;

  late final _is.ColumnString organizationName;

  late final _is.ColumnInt delayedOrdersCount;

  late final _is.ColumnInt overdueInvoicesCount;

  late final _is.ColumnDouble revenueAtRiskUsd;

  late final _is.ColumnInt openSecurityFindings;

  late final _is.ColumnInt activeMarketAlerts;

  late final _is.ColumnInt verifiedReceiptsCount;

  late final _is.ColumnBool effectProofChainIntact;

  late final _is.ColumnBool emergencyPaused;

  late final _is.ColumnString lastSyncedAtIso;

  @override
  List<_is.Column> get columns => [
    id,
    organizationId,
    organizationName,
    delayedOrdersCount,
    overdueInvoicesCount,
    revenueAtRiskUsd,
    openSecurityFindings,
    activeMarketAlerts,
    verifiedReceiptsCount,
    effectProofChainIntact,
    emergencyPaused,
    lastSyncedAtIso,
  ];
}

class PaiWorkspaceSnapshotInclude extends _is.IncludeObject {
  PaiWorkspaceSnapshotInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PaiWorkspaceSnapshot.t;
}

class PaiWorkspaceSnapshotIncludeList extends _is.IncludeList {
  PaiWorkspaceSnapshotIncludeList._({
    _is.WhereExpressionBuilder<PaiWorkspaceSnapshotTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PaiWorkspaceSnapshot.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PaiWorkspaceSnapshot.t;
}

class PaiWorkspaceSnapshotRepository {
  const PaiWorkspaceSnapshotRepository._();

  /// Returns a list of [PaiWorkspaceSnapshot]s matching the given query parameters.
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
  Future<List<PaiWorkspaceSnapshot>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiWorkspaceSnapshotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiWorkspaceSnapshotTable>? orderBy,
    _is.OrderByListBuilder<PaiWorkspaceSnapshotTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PaiWorkspaceSnapshot>(
      where: where?.call(PaiWorkspaceSnapshot.t),
      orderBy: orderBy?.call(PaiWorkspaceSnapshot.t),
      orderByList: orderByList?.call(PaiWorkspaceSnapshot.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PaiWorkspaceSnapshot]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PaiWorkspaceSnapshot.t`.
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
  _ida.Stream<List<PaiWorkspaceSnapshot>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiWorkspaceSnapshotTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiWorkspaceSnapshotTable>? orderBy,
    _is.OrderByListBuilder<PaiWorkspaceSnapshotTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PaiWorkspaceSnapshot>(
      where: where?.call(PaiWorkspaceSnapshot.t),
      orderBy: orderBy?.call(PaiWorkspaceSnapshot.t),
      orderByList: orderByList?.call(PaiWorkspaceSnapshot.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PaiWorkspaceSnapshot] matching the given query parameters.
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
  Future<PaiWorkspaceSnapshot?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiWorkspaceSnapshotTable>? where,
    int? offset,
    _is.OrderByBuilder<PaiWorkspaceSnapshotTable>? orderBy,
    _is.OrderByListBuilder<PaiWorkspaceSnapshotTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PaiWorkspaceSnapshot>(
      where: where?.call(PaiWorkspaceSnapshot.t),
      orderBy: orderBy?.call(PaiWorkspaceSnapshot.t),
      orderByList: orderByList?.call(PaiWorkspaceSnapshot.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PaiWorkspaceSnapshot] by its [id] or null if no such row exists.
  Future<PaiWorkspaceSnapshot?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PaiWorkspaceSnapshot>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PaiWorkspaceSnapshot]s in the list and returns the inserted rows.
  ///
  /// The returned [PaiWorkspaceSnapshot]s will have their `id` fields set.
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
  Future<List<PaiWorkspaceSnapshot>> insert(
    _is.DatabaseSession session,
    List<PaiWorkspaceSnapshot> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PaiWorkspaceSnapshot>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PaiWorkspaceSnapshot] and returns the inserted row.
  ///
  /// The returned [PaiWorkspaceSnapshot] will have its `id` field set.
  Future<PaiWorkspaceSnapshot> insertRow(
    _is.DatabaseSession session,
    PaiWorkspaceSnapshot row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PaiWorkspaceSnapshot>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PaiWorkspaceSnapshot]s in the list and returns the resulting rows.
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
  /// The returned [PaiWorkspaceSnapshot]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiWorkspaceSnapshot>> upsert(
    _is.DatabaseSession session,
    List<PaiWorkspaceSnapshot> rows, {
    required _is.ColumnSelections<PaiWorkspaceSnapshotTable> conflictColumns,
    _is.ColumnSelections<PaiWorkspaceSnapshotTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiWorkspaceSnapshotTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PaiWorkspaceSnapshot>(
      rows,
      conflictColumns: conflictColumns(PaiWorkspaceSnapshot.t),
      updateColumns: updateColumns?.call(PaiWorkspaceSnapshot.t),
      updateWhere: updateWhere?.call(PaiWorkspaceSnapshot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PaiWorkspaceSnapshot] and returns the resulting row.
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
  /// The returned [PaiWorkspaceSnapshot] will have its `id` field set.
  Future<PaiWorkspaceSnapshot?> upsertRow(
    _is.DatabaseSession session,
    PaiWorkspaceSnapshot row, {
    required _is.ColumnSelections<PaiWorkspaceSnapshotTable> conflictColumns,
    _is.ColumnSelections<PaiWorkspaceSnapshotTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiWorkspaceSnapshotTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PaiWorkspaceSnapshot>(
      row,
      conflictColumns: conflictColumns(PaiWorkspaceSnapshot.t),
      updateColumns: updateColumns?.call(PaiWorkspaceSnapshot.t),
      updateWhere: updateWhere?.call(PaiWorkspaceSnapshot.t),
      transaction: transaction,
    );
  }

  /// Updates all [PaiWorkspaceSnapshot]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiWorkspaceSnapshot>> update(
    _is.DatabaseSession session,
    List<PaiWorkspaceSnapshot> rows, {
    _is.ColumnSelections<PaiWorkspaceSnapshotTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PaiWorkspaceSnapshot>(
      rows,
      columns: columns?.call(PaiWorkspaceSnapshot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PaiWorkspaceSnapshot]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PaiWorkspaceSnapshot> updateRow(
    _is.DatabaseSession session,
    PaiWorkspaceSnapshot row, {
    _is.ColumnSelections<PaiWorkspaceSnapshotTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PaiWorkspaceSnapshot>(
      row,
      columns: columns?.call(PaiWorkspaceSnapshot.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PaiWorkspaceSnapshot] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PaiWorkspaceSnapshot?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PaiWorkspaceSnapshotUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PaiWorkspaceSnapshot>(
      id,
      columnValues: columnValues(PaiWorkspaceSnapshot.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PaiWorkspaceSnapshot]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiWorkspaceSnapshot>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PaiWorkspaceSnapshotUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<PaiWorkspaceSnapshotTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiWorkspaceSnapshotTable>? orderBy,
    _is.OrderByListBuilder<PaiWorkspaceSnapshotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PaiWorkspaceSnapshot>(
      columnValues: columnValues(PaiWorkspaceSnapshot.t.updateTable),
      where: where(PaiWorkspaceSnapshot.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiWorkspaceSnapshot.t),
      orderByList: orderByList?.call(PaiWorkspaceSnapshot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PaiWorkspaceSnapshot]s in the list and returns the deleted rows.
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
  Future<List<PaiWorkspaceSnapshot>> delete(
    _is.DatabaseSession session,
    List<PaiWorkspaceSnapshot> rows, {
    _is.OrderByBuilder<PaiWorkspaceSnapshotTable>? orderBy,
    _is.OrderByListBuilder<PaiWorkspaceSnapshotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PaiWorkspaceSnapshot>(
      rows,
      orderBy: orderBy?.call(PaiWorkspaceSnapshot.t),
      orderByList: orderByList?.call(PaiWorkspaceSnapshot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PaiWorkspaceSnapshot].
  Future<PaiWorkspaceSnapshot> deleteRow(
    _is.DatabaseSession session,
    PaiWorkspaceSnapshot row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PaiWorkspaceSnapshot>(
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
  Future<List<PaiWorkspaceSnapshot>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiWorkspaceSnapshotTable> where,
    _is.OrderByBuilder<PaiWorkspaceSnapshotTable>? orderBy,
    _is.OrderByListBuilder<PaiWorkspaceSnapshotTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PaiWorkspaceSnapshot>(
      where: where(PaiWorkspaceSnapshot.t),
      orderBy: orderBy?.call(PaiWorkspaceSnapshot.t),
      orderByList: orderByList?.call(PaiWorkspaceSnapshot.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiWorkspaceSnapshotTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PaiWorkspaceSnapshot>(
      where: where?.call(PaiWorkspaceSnapshot.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PaiWorkspaceSnapshot] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiWorkspaceSnapshotTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PaiWorkspaceSnapshot>(
      where: where(PaiWorkspaceSnapshot.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
