/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:pai_client/src/protocol/pai/pai_mobile_command.dart'
    as _ii5ntjkv;
import 'package:pai_client/src/protocol/pai/pai_mobile_decision.dart'
    as _i0siy6v5;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'pai/pai_approval_item.dart' as _i7cy8r9x;
import 'pai/pai_dashboard_bundle.dart' as _i2uwekzf;
import 'pai/pai_effectproof_receipt.dart' as _is38610k;
import 'pai/pai_github_connection.dart' as _i20d3sko;
import 'pai/pai_github_repo.dart' as _iyikb8zy;
import 'pai/pai_market_alert.dart' as _ichfsqo6;
import 'pai/pai_mobile_command.dart' as _i9qm4r78;
import 'pai/pai_mobile_decision.dart' as _ilplbwbj;
import 'pai/pai_security_alert.dart' as _iyvm0yxk;
import 'pai/pai_workspace_snapshot.dart' as _if70mmdm;
export 'greetings/greeting.dart';
export 'pai/pai_approval_item.dart';
export 'pai/pai_dashboard_bundle.dart';
export 'pai/pai_effectproof_receipt.dart';
export 'pai/pai_github_connection.dart';
export 'pai/pai_github_repo.dart';
export 'pai/pai_market_alert.dart';
export 'pai/pai_mobile_command.dart';
export 'pai/pai_mobile_decision.dart';
export 'pai/pai_security_alert.dart';
export 'pai/pai_workspace_snapshot.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_i7cy8r9x.PaiApprovalItem>,
          _isc.getType<_i2uwekzf.PaiDashboardBundle>,
          _isc.getType<_is38610k.PaiEffectProofReceipt>,
          _isc.getType<_i20d3sko.PaiGitHubConnection>,
          _isc.getType<_iyikb8zy.PaiGitHubRepo>,
          _isc.getType<_ichfsqo6.PaiMarketAlert>,
          _isc.getType<_i9qm4r78.PaiMobileCommand>,
          _isc.getType<_ilplbwbj.PaiMobileDecision>,
          _isc.getType<_iyvm0yxk.PaiSecurityAlert>,
          _isc.getType<_if70mmdm.PaiWorkspaceSnapshot>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_i7cy8r9x.PaiApprovalItem?>,
          _isc.getType<_i2uwekzf.PaiDashboardBundle?>,
          _isc.getType<_is38610k.PaiEffectProofReceipt?>,
          _isc.getType<_i20d3sko.PaiGitHubConnection?>,
          _isc.getType<_iyikb8zy.PaiGitHubRepo?>,
          _isc.getType<_ichfsqo6.PaiMarketAlert?>,
          _isc.getType<_i9qm4r78.PaiMobileCommand?>,
          _isc.getType<_ilplbwbj.PaiMobileDecision?>,
          _isc.getType<_iyvm0yxk.PaiSecurityAlert?>,
          _isc.getType<_if70mmdm.PaiWorkspaceSnapshot?>,
          _isc.getType<List<_i7cy8r9x.PaiApprovalItem>>,
          _isc.getType<List<_is38610k.PaiEffectProofReceipt>>,
          _isc.getType<List<_iyvm0yxk.PaiSecurityAlert>>,
          _isc.getType<List<_ichfsqo6.PaiMarketAlert>>,
          _isc.getType<List<_i9qm4r78.PaiMobileCommand>>,
          _isc.getType<List<_iyikb8zy.PaiGitHubRepo>>,
          _isc.getType<List<_ii5ntjkv.PaiMobileCommand>>,
          _isc.getType<Map<String, dynamic>>,
          _isc.getType<dynamic>,
          _isc.getType<List<_i0siy6v5.PaiMobileDecision>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'Greeting',
          'PaiApprovalItem',
          'PaiDashboardBundle',
          'PaiEffectProofReceipt',
          'PaiGitHubConnection',
          'PaiGitHubRepo',
          'PaiMarketAlert',
          'PaiMobileCommand',
          'PaiMobileDecision',
          'PaiSecurityAlert',
          'PaiWorkspaceSnapshot',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _i7cy8r9x.PaiApprovalItem) {
      return _i7cy8r9x.PaiApprovalItem.fromJson(data) as T;
    }
    if (t == _i2uwekzf.PaiDashboardBundle) {
      return _i2uwekzf.PaiDashboardBundle.fromJson(data) as T;
    }
    if (t == _is38610k.PaiEffectProofReceipt) {
      return _is38610k.PaiEffectProofReceipt.fromJson(data) as T;
    }
    if (t == _i20d3sko.PaiGitHubConnection) {
      return _i20d3sko.PaiGitHubConnection.fromJson(data) as T;
    }
    if (t == _iyikb8zy.PaiGitHubRepo) {
      return _iyikb8zy.PaiGitHubRepo.fromJson(data) as T;
    }
    if (t == _ichfsqo6.PaiMarketAlert) {
      return _ichfsqo6.PaiMarketAlert.fromJson(data) as T;
    }
    if (t == _i9qm4r78.PaiMobileCommand) {
      return _i9qm4r78.PaiMobileCommand.fromJson(data) as T;
    }
    if (t == _ilplbwbj.PaiMobileDecision) {
      return _ilplbwbj.PaiMobileDecision.fromJson(data) as T;
    }
    if (t == _iyvm0yxk.PaiSecurityAlert) {
      return _iyvm0yxk.PaiSecurityAlert.fromJson(data) as T;
    }
    if (t == _if70mmdm.PaiWorkspaceSnapshot) {
      return _if70mmdm.PaiWorkspaceSnapshot.fromJson(data) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i7cy8r9x.PaiApprovalItem?>()) {
      return (data != null ? _i7cy8r9x.PaiApprovalItem.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i2uwekzf.PaiDashboardBundle?>()) {
      return (data != null ? _i2uwekzf.PaiDashboardBundle.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_is38610k.PaiEffectProofReceipt?>()) {
      return (data != null
              ? _is38610k.PaiEffectProofReceipt.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i20d3sko.PaiGitHubConnection?>()) {
      return (data != null
              ? _i20d3sko.PaiGitHubConnection.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iyikb8zy.PaiGitHubRepo?>()) {
      return (data != null ? _iyikb8zy.PaiGitHubRepo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ichfsqo6.PaiMarketAlert?>()) {
      return (data != null ? _ichfsqo6.PaiMarketAlert.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9qm4r78.PaiMobileCommand?>()) {
      return (data != null ? _i9qm4r78.PaiMobileCommand.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ilplbwbj.PaiMobileDecision?>()) {
      return (data != null ? _ilplbwbj.PaiMobileDecision.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iyvm0yxk.PaiSecurityAlert?>()) {
      return (data != null ? _iyvm0yxk.PaiSecurityAlert.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_if70mmdm.PaiWorkspaceSnapshot?>()) {
      return (data != null
              ? _if70mmdm.PaiWorkspaceSnapshot.fromJson(data)
              : null)
          as T;
    }
    if (t == List<_i7cy8r9x.PaiApprovalItem>) {
      return (data as List)
              .map((e) => deserialize<_i7cy8r9x.PaiApprovalItem>(e))
              .toList()
          as T;
    }
    if (t == List<_is38610k.PaiEffectProofReceipt>) {
      return (data as List)
              .map((e) => deserialize<_is38610k.PaiEffectProofReceipt>(e))
              .toList()
          as T;
    }
    if (t == List<_iyvm0yxk.PaiSecurityAlert>) {
      return (data as List)
              .map((e) => deserialize<_iyvm0yxk.PaiSecurityAlert>(e))
              .toList()
          as T;
    }
    if (t == List<_ichfsqo6.PaiMarketAlert>) {
      return (data as List)
              .map((e) => deserialize<_ichfsqo6.PaiMarketAlert>(e))
              .toList()
          as T;
    }
    if (t == List<_i9qm4r78.PaiMobileCommand>) {
      return (data as List)
              .map((e) => deserialize<_i9qm4r78.PaiMobileCommand>(e))
              .toList()
          as T;
    }
    if (t == List<_iyikb8zy.PaiGitHubRepo>) {
      return (data as List)
              .map((e) => deserialize<_iyikb8zy.PaiGitHubRepo>(e))
              .toList()
          as T;
    }
    if (t == List<_ii5ntjkv.PaiMobileCommand>) {
      return (data as List)
              .map((e) => deserialize<_ii5ntjkv.PaiMobileCommand>(e))
              .toList()
          as T;
    }
    if (t == Map<String, dynamic>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<dynamic>(v)),
          )
          as T;
    }
    if (t == dynamic) {
      return deserializeDynamicFieldValue(data) as T;
    }
    if (t == List<_i0siy6v5.PaiMobileDecision>) {
      return (data as List)
              .map((e) => deserialize<_i0siy6v5.PaiMobileDecision>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _izw8z7ou.Greeting => 'Greeting',
      _i7cy8r9x.PaiApprovalItem => 'PaiApprovalItem',
      _i2uwekzf.PaiDashboardBundle => 'PaiDashboardBundle',
      _is38610k.PaiEffectProofReceipt => 'PaiEffectProofReceipt',
      _i20d3sko.PaiGitHubConnection => 'PaiGitHubConnection',
      _iyikb8zy.PaiGitHubRepo => 'PaiGitHubRepo',
      _ichfsqo6.PaiMarketAlert => 'PaiMarketAlert',
      _i9qm4r78.PaiMobileCommand => 'PaiMobileCommand',
      _ilplbwbj.PaiMobileDecision => 'PaiMobileDecision',
      _iyvm0yxk.PaiSecurityAlert => 'PaiSecurityAlert',
      _if70mmdm.PaiWorkspaceSnapshot => 'PaiWorkspaceSnapshot',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('pai.', '');
    }

    switch (data) {
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _i7cy8r9x.PaiApprovalItem():
        return 'PaiApprovalItem';
      case _i2uwekzf.PaiDashboardBundle():
        return 'PaiDashboardBundle';
      case _is38610k.PaiEffectProofReceipt():
        return 'PaiEffectProofReceipt';
      case _i20d3sko.PaiGitHubConnection():
        return 'PaiGitHubConnection';
      case _iyikb8zy.PaiGitHubRepo():
        return 'PaiGitHubRepo';
      case _ichfsqo6.PaiMarketAlert():
        return 'PaiMarketAlert';
      case _i9qm4r78.PaiMobileCommand():
        return 'PaiMobileCommand';
      case _ilplbwbj.PaiMobileDecision():
        return 'PaiMobileDecision';
      case _iyvm0yxk.PaiSecurityAlert():
        return 'PaiSecurityAlert';
      case _if70mmdm.PaiWorkspaceSnapshot():
        return 'PaiWorkspaceSnapshot';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'PaiApprovalItem') {
      return deserialize<_i7cy8r9x.PaiApprovalItem>(data['data']);
    }
    if (dataClassName == 'PaiDashboardBundle') {
      return deserialize<_i2uwekzf.PaiDashboardBundle>(data['data']);
    }
    if (dataClassName == 'PaiEffectProofReceipt') {
      return deserialize<_is38610k.PaiEffectProofReceipt>(data['data']);
    }
    if (dataClassName == 'PaiGitHubConnection') {
      return deserialize<_i20d3sko.PaiGitHubConnection>(data['data']);
    }
    if (dataClassName == 'PaiGitHubRepo') {
      return deserialize<_iyikb8zy.PaiGitHubRepo>(data['data']);
    }
    if (dataClassName == 'PaiMarketAlert') {
      return deserialize<_ichfsqo6.PaiMarketAlert>(data['data']);
    }
    if (dataClassName == 'PaiMobileCommand') {
      return deserialize<_i9qm4r78.PaiMobileCommand>(data['data']);
    }
    if (dataClassName == 'PaiMobileDecision') {
      return deserialize<_ilplbwbj.PaiMobileDecision>(data['data']);
    }
    if (dataClassName == 'PaiSecurityAlert') {
      return deserialize<_iyvm0yxk.PaiSecurityAlert>(data['data']);
    }
    if (dataClassName == 'PaiWorkspaceSnapshot') {
      return deserialize<_if70mmdm.PaiWorkspaceSnapshot>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('pai', this);
    _iacc.Protocol().registerHostProtocol('pai', this);
  }

  @override
  String getModuleName() => 'pai';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
