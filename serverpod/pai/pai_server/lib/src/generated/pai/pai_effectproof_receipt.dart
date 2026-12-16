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

abstract class PaiEffectProofReceipt
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  PaiEffectProofReceipt._({
    this.id,
    required this.externalId,
    required this.sequenceNumber,
    required this.organizationId,
    required this.requestingAgent,
    required this.targetResource,
    required this.verificationStatus,
    required this.verificationNotes,
    required this.evidenceHash,
    required this.chainHash,
    required this.signatureB64,
    required this.timestampIso,
  });

  factory PaiEffectProofReceipt({
    int? id,
    required String externalId,
    required int sequenceNumber,
    required String organizationId,
    required String requestingAgent,
    required String targetResource,
    required String verificationStatus,
    required String verificationNotes,
    required String evidenceHash,
    required String chainHash,
    required String signatureB64,
    required String timestampIso,
  }) = _PaiEffectProofReceiptImpl;

  factory PaiEffectProofReceipt.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return PaiEffectProofReceipt(
      id: jsonSerialization['id'] as int?,
      externalId: jsonSerialization['externalId'] as String,
      sequenceNumber: jsonSerialization['sequenceNumber'] as int,
      organizationId: jsonSerialization['organizationId'] as String,
      requestingAgent: jsonSerialization['requestingAgent'] as String,
      targetResource: jsonSerialization['targetResource'] as String,
      verificationStatus: jsonSerialization['verificationStatus'] as String,
      verificationNotes: jsonSerialization['verificationNotes'] as String,
      evidenceHash: jsonSerialization['evidenceHash'] as String,
      chainHash: jsonSerialization['chainHash'] as String,
      signatureB64: jsonSerialization['signatureB64'] as String,
      timestampIso: jsonSerialization['timestampIso'] as String,
    );
  }

  static final t = PaiEffectProofReceiptTable();

  static const db = PaiEffectProofReceiptRepository._();

  @override
  int? id;

  String externalId;

  int sequenceNumber;

  String organizationId;

  String requestingAgent;

  String targetResource;

  String verificationStatus;

  String verificationNotes;

  String evidenceHash;

  String chainHash;

  String signatureB64;

  String timestampIso;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PaiEffectProofReceipt]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PaiEffectProofReceipt copyWith({
    int? id,
    String? externalId,
    int? sequenceNumber,
    String? organizationId,
    String? requestingAgent,
    String? targetResource,
    String? verificationStatus,
    String? verificationNotes,
    String? evidenceHash,
    String? chainHash,
    String? signatureB64,
    String? timestampIso,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PaiEffectProofReceipt',
      if (id != null) 'id': id,
      'externalId': externalId,
      'sequenceNumber': sequenceNumber,
      'organizationId': organizationId,
      'requestingAgent': requestingAgent,
      'targetResource': targetResource,
      'verificationStatus': verificationStatus,
      'verificationNotes': verificationNotes,
      'evidenceHash': evidenceHash,
      'chainHash': chainHash,
      'signatureB64': signatureB64,
      'timestampIso': timestampIso,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PaiEffectProofReceipt',
      if (id != null) 'id': id,
      'externalId': externalId,
      'sequenceNumber': sequenceNumber,
      'organizationId': organizationId,
      'requestingAgent': requestingAgent,
      'targetResource': targetResource,
      'verificationStatus': verificationStatus,
      'verificationNotes': verificationNotes,
      'evidenceHash': evidenceHash,
      'chainHash': chainHash,
      'signatureB64': signatureB64,
      'timestampIso': timestampIso,
    };
  }

  static PaiEffectProofReceiptInclude include() {
    return PaiEffectProofReceiptInclude._();
  }

  static PaiEffectProofReceiptIncludeList includeList({
    _is.WhereExpressionBuilder<PaiEffectProofReceiptTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiEffectProofReceiptTable>? orderBy,
    _is.OrderByListBuilder<PaiEffectProofReceiptTable>? orderByList,
    PaiEffectProofReceiptInclude? include,
  }) {
    return PaiEffectProofReceiptIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiEffectProofReceipt.t),
      orderByList: orderByList?.call(PaiEffectProofReceipt.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PaiEffectProofReceiptImpl extends PaiEffectProofReceipt {
  _PaiEffectProofReceiptImpl({
    int? id,
    required String externalId,
    required int sequenceNumber,
    required String organizationId,
    required String requestingAgent,
    required String targetResource,
    required String verificationStatus,
    required String verificationNotes,
    required String evidenceHash,
    required String chainHash,
    required String signatureB64,
    required String timestampIso,
  }) : super._(
         id: id,
         externalId: externalId,
         sequenceNumber: sequenceNumber,
         organizationId: organizationId,
         requestingAgent: requestingAgent,
         targetResource: targetResource,
         verificationStatus: verificationStatus,
         verificationNotes: verificationNotes,
         evidenceHash: evidenceHash,
         chainHash: chainHash,
         signatureB64: signatureB64,
         timestampIso: timestampIso,
       );

  /// Returns a shallow copy of this [PaiEffectProofReceipt]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PaiEffectProofReceipt copyWith({
    Object? id = _Undefined,
    String? externalId,
    int? sequenceNumber,
    String? organizationId,
    String? requestingAgent,
    String? targetResource,
    String? verificationStatus,
    String? verificationNotes,
    String? evidenceHash,
    String? chainHash,
    String? signatureB64,
    String? timestampIso,
  }) {
    return PaiEffectProofReceipt(
      id: id is int? ? id : this.id,
      externalId: externalId ?? this.externalId,
      sequenceNumber: sequenceNumber ?? this.sequenceNumber,
      organizationId: organizationId ?? this.organizationId,
      requestingAgent: requestingAgent ?? this.requestingAgent,
      targetResource: targetResource ?? this.targetResource,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationNotes: verificationNotes ?? this.verificationNotes,
      evidenceHash: evidenceHash ?? this.evidenceHash,
      chainHash: chainHash ?? this.chainHash,
      signatureB64: signatureB64 ?? this.signatureB64,
      timestampIso: timestampIso ?? this.timestampIso,
    );
  }
}

class PaiEffectProofReceiptUpdateTable
    extends _is.UpdateTable<PaiEffectProofReceiptTable> {
  PaiEffectProofReceiptUpdateTable(super.table);

  _is.ColumnValue<String, String> externalId(String value) => _is.ColumnValue(
    table.externalId,
    value,
  );

  _is.ColumnValue<int, int> sequenceNumber(int value) => _is.ColumnValue(
    table.sequenceNumber,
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

  _is.ColumnValue<String, String> targetResource(String value) =>
      _is.ColumnValue(
        table.targetResource,
        value,
      );

  _is.ColumnValue<String, String> verificationStatus(String value) =>
      _is.ColumnValue(
        table.verificationStatus,
        value,
      );

  _is.ColumnValue<String, String> verificationNotes(String value) =>
      _is.ColumnValue(
        table.verificationNotes,
        value,
      );

  _is.ColumnValue<String, String> evidenceHash(String value) => _is.ColumnValue(
    table.evidenceHash,
    value,
  );

  _is.ColumnValue<String, String> chainHash(String value) => _is.ColumnValue(
    table.chainHash,
    value,
  );

  _is.ColumnValue<String, String> signatureB64(String value) => _is.ColumnValue(
    table.signatureB64,
    value,
  );

  _is.ColumnValue<String, String> timestampIso(String value) => _is.ColumnValue(
    table.timestampIso,
    value,
  );
}

class PaiEffectProofReceiptTable extends _is.Table<int?> {
  PaiEffectProofReceiptTable({super.tableRelation})
    : super(tableName: 'pai_effectproof_receipt') {
    updateTable = PaiEffectProofReceiptUpdateTable(this);
    externalId = _is.ColumnString(
      'externalId',
      this,
    );
    sequenceNumber = _is.ColumnInt(
      'sequenceNumber',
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
    targetResource = _is.ColumnString(
      'targetResource',
      this,
    );
    verificationStatus = _is.ColumnString(
      'verificationStatus',
      this,
    );
    verificationNotes = _is.ColumnString(
      'verificationNotes',
      this,
    );
    evidenceHash = _is.ColumnString(
      'evidenceHash',
      this,
    );
    chainHash = _is.ColumnString(
      'chainHash',
      this,
    );
    signatureB64 = _is.ColumnString(
      'signatureB64',
      this,
    );
    timestampIso = _is.ColumnString(
      'timestampIso',
      this,
    );
  }

  late final PaiEffectProofReceiptUpdateTable updateTable;

  late final _is.ColumnString externalId;

  late final _is.ColumnInt sequenceNumber;

  late final _is.ColumnString organizationId;

  late final _is.ColumnString requestingAgent;

  late final _is.ColumnString targetResource;

  late final _is.ColumnString verificationStatus;

  late final _is.ColumnString verificationNotes;

  late final _is.ColumnString evidenceHash;

  late final _is.ColumnString chainHash;

  late final _is.ColumnString signatureB64;

  late final _is.ColumnString timestampIso;

  @override
  List<_is.Column> get columns => [
    id,
    externalId,
    sequenceNumber,
    organizationId,
    requestingAgent,
    targetResource,
    verificationStatus,
    verificationNotes,
    evidenceHash,
    chainHash,
    signatureB64,
    timestampIso,
  ];
}

class PaiEffectProofReceiptInclude extends _is.IncludeObject {
  PaiEffectProofReceiptInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PaiEffectProofReceipt.t;
}

class PaiEffectProofReceiptIncludeList extends _is.IncludeList {
  PaiEffectProofReceiptIncludeList._({
    _is.WhereExpressionBuilder<PaiEffectProofReceiptTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PaiEffectProofReceipt.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PaiEffectProofReceipt.t;
}

class PaiEffectProofReceiptRepository {
  const PaiEffectProofReceiptRepository._();

  /// Returns a list of [PaiEffectProofReceipt]s matching the given query parameters.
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
  Future<List<PaiEffectProofReceipt>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiEffectProofReceiptTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiEffectProofReceiptTable>? orderBy,
    _is.OrderByListBuilder<PaiEffectProofReceiptTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PaiEffectProofReceipt>(
      where: where?.call(PaiEffectProofReceipt.t),
      orderBy: orderBy?.call(PaiEffectProofReceipt.t),
      orderByList: orderByList?.call(PaiEffectProofReceipt.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PaiEffectProofReceipt]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PaiEffectProofReceipt.t`.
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
  _ida.Stream<List<PaiEffectProofReceipt>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiEffectProofReceiptTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiEffectProofReceiptTable>? orderBy,
    _is.OrderByListBuilder<PaiEffectProofReceiptTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PaiEffectProofReceipt>(
      where: where?.call(PaiEffectProofReceipt.t),
      orderBy: orderBy?.call(PaiEffectProofReceipt.t),
      orderByList: orderByList?.call(PaiEffectProofReceipt.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PaiEffectProofReceipt] matching the given query parameters.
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
  Future<PaiEffectProofReceipt?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiEffectProofReceiptTable>? where,
    int? offset,
    _is.OrderByBuilder<PaiEffectProofReceiptTable>? orderBy,
    _is.OrderByListBuilder<PaiEffectProofReceiptTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PaiEffectProofReceipt>(
      where: where?.call(PaiEffectProofReceipt.t),
      orderBy: orderBy?.call(PaiEffectProofReceipt.t),
      orderByList: orderByList?.call(PaiEffectProofReceipt.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PaiEffectProofReceipt] by its [id] or null if no such row exists.
  Future<PaiEffectProofReceipt?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PaiEffectProofReceipt>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PaiEffectProofReceipt]s in the list and returns the inserted rows.
  ///
  /// The returned [PaiEffectProofReceipt]s will have their `id` fields set.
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
  Future<List<PaiEffectProofReceipt>> insert(
    _is.DatabaseSession session,
    List<PaiEffectProofReceipt> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PaiEffectProofReceipt>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PaiEffectProofReceipt] and returns the inserted row.
  ///
  /// The returned [PaiEffectProofReceipt] will have its `id` field set.
  Future<PaiEffectProofReceipt> insertRow(
    _is.DatabaseSession session,
    PaiEffectProofReceipt row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PaiEffectProofReceipt>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PaiEffectProofReceipt]s in the list and returns the resulting rows.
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
  /// The returned [PaiEffectProofReceipt]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiEffectProofReceipt>> upsert(
    _is.DatabaseSession session,
    List<PaiEffectProofReceipt> rows, {
    required _is.ColumnSelections<PaiEffectProofReceiptTable> conflictColumns,
    _is.ColumnSelections<PaiEffectProofReceiptTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiEffectProofReceiptTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PaiEffectProofReceipt>(
      rows,
      conflictColumns: conflictColumns(PaiEffectProofReceipt.t),
      updateColumns: updateColumns?.call(PaiEffectProofReceipt.t),
      updateWhere: updateWhere?.call(PaiEffectProofReceipt.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PaiEffectProofReceipt] and returns the resulting row.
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
  /// The returned [PaiEffectProofReceipt] will have its `id` field set.
  Future<PaiEffectProofReceipt?> upsertRow(
    _is.DatabaseSession session,
    PaiEffectProofReceipt row, {
    required _is.ColumnSelections<PaiEffectProofReceiptTable> conflictColumns,
    _is.ColumnSelections<PaiEffectProofReceiptTable>? updateColumns,
    _is.WhereExpressionBuilder<PaiEffectProofReceiptTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PaiEffectProofReceipt>(
      row,
      conflictColumns: conflictColumns(PaiEffectProofReceipt.t),
      updateColumns: updateColumns?.call(PaiEffectProofReceipt.t),
      updateWhere: updateWhere?.call(PaiEffectProofReceipt.t),
      transaction: transaction,
    );
  }

  /// Updates all [PaiEffectProofReceipt]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiEffectProofReceipt>> update(
    _is.DatabaseSession session,
    List<PaiEffectProofReceipt> rows, {
    _is.ColumnSelections<PaiEffectProofReceiptTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PaiEffectProofReceipt>(
      rows,
      columns: columns?.call(PaiEffectProofReceipt.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PaiEffectProofReceipt]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PaiEffectProofReceipt> updateRow(
    _is.DatabaseSession session,
    PaiEffectProofReceipt row, {
    _is.ColumnSelections<PaiEffectProofReceiptTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PaiEffectProofReceipt>(
      row,
      columns: columns?.call(PaiEffectProofReceipt.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PaiEffectProofReceipt] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PaiEffectProofReceipt?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PaiEffectProofReceiptUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PaiEffectProofReceipt>(
      id,
      columnValues: columnValues(PaiEffectProofReceipt.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PaiEffectProofReceipt]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PaiEffectProofReceipt>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PaiEffectProofReceiptUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<PaiEffectProofReceiptTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PaiEffectProofReceiptTable>? orderBy,
    _is.OrderByListBuilder<PaiEffectProofReceiptTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PaiEffectProofReceipt>(
      columnValues: columnValues(PaiEffectProofReceipt.t.updateTable),
      where: where(PaiEffectProofReceipt.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PaiEffectProofReceipt.t),
      orderByList: orderByList?.call(PaiEffectProofReceipt.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PaiEffectProofReceipt]s in the list and returns the deleted rows.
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
  Future<List<PaiEffectProofReceipt>> delete(
    _is.DatabaseSession session,
    List<PaiEffectProofReceipt> rows, {
    _is.OrderByBuilder<PaiEffectProofReceiptTable>? orderBy,
    _is.OrderByListBuilder<PaiEffectProofReceiptTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PaiEffectProofReceipt>(
      rows,
      orderBy: orderBy?.call(PaiEffectProofReceipt.t),
      orderByList: orderByList?.call(PaiEffectProofReceipt.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PaiEffectProofReceipt].
  Future<PaiEffectProofReceipt> deleteRow(
    _is.DatabaseSession session,
    PaiEffectProofReceipt row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PaiEffectProofReceipt>(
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
  Future<List<PaiEffectProofReceipt>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiEffectProofReceiptTable> where,
    _is.OrderByBuilder<PaiEffectProofReceiptTable>? orderBy,
    _is.OrderByListBuilder<PaiEffectProofReceiptTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PaiEffectProofReceipt>(
      where: where(PaiEffectProofReceipt.t),
      orderBy: orderBy?.call(PaiEffectProofReceipt.t),
      orderByList: orderByList?.call(PaiEffectProofReceipt.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PaiEffectProofReceiptTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PaiEffectProofReceipt>(
      where: where?.call(PaiEffectProofReceipt.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PaiEffectProofReceipt] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PaiEffectProofReceiptTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PaiEffectProofReceipt>(
      where: where(PaiEffectProofReceipt.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
