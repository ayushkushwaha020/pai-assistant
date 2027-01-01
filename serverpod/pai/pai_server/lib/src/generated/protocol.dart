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
import 'package:pai_server/src/generated/pai/pai_mobile_command.dart'
    as _ird18dvk;
import 'package:pai_server/src/generated/pai/pai_mobile_decision.dart'
    as _i366280u;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'pai/pai_approval_item.dart' as _i7cy8r9x;
import 'pai/pai_dashboard_bundle.dart' as _i2uwekzf;
import 'pai/pai_effectproof_receipt.dart' as _is38610k;
import 'pai/pai_github_connection.dart' as _i20d3sko;
import 'pai/pai_github_credential.dart' as _i2qarljt;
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
export 'pai/pai_github_credential.dart';
export 'pai/pai_github_repo.dart';
export 'pai/pai_market_alert.dart';
export 'pai/pai_mobile_command.dart';
export 'pai/pai_mobile_decision.dart';
export 'pai/pai_security_alert.dart';
export 'pai/pai_workspace_snapshot.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_i7cy8r9x.PaiApprovalItem>,
          _is.getType<_i2uwekzf.PaiDashboardBundle>,
          _is.getType<_is38610k.PaiEffectProofReceipt>,
          _is.getType<_i20d3sko.PaiGitHubConnection>,
          _is.getType<_i2qarljt.PaiGitHubCredential>,
          _is.getType<_iyikb8zy.PaiGitHubRepo>,
          _is.getType<_ichfsqo6.PaiMarketAlert>,
          _is.getType<_i9qm4r78.PaiMobileCommand>,
          _is.getType<_ilplbwbj.PaiMobileDecision>,
          _is.getType<_iyvm0yxk.PaiSecurityAlert>,
          _is.getType<_if70mmdm.PaiWorkspaceSnapshot>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_i7cy8r9x.PaiApprovalItem?>,
          _is.getType<_i2uwekzf.PaiDashboardBundle?>,
          _is.getType<_is38610k.PaiEffectProofReceipt?>,
          _is.getType<_i20d3sko.PaiGitHubConnection?>,
          _is.getType<_i2qarljt.PaiGitHubCredential?>,
          _is.getType<_iyikb8zy.PaiGitHubRepo?>,
          _is.getType<_ichfsqo6.PaiMarketAlert?>,
          _is.getType<_i9qm4r78.PaiMobileCommand?>,
          _is.getType<_ilplbwbj.PaiMobileDecision?>,
          _is.getType<_iyvm0yxk.PaiSecurityAlert?>,
          _is.getType<_if70mmdm.PaiWorkspaceSnapshot?>,
          _is.getType<List<_i7cy8r9x.PaiApprovalItem>>,
          _is.getType<List<_is38610k.PaiEffectProofReceipt>>,
          _is.getType<List<_iyvm0yxk.PaiSecurityAlert>>,
          _is.getType<List<_ichfsqo6.PaiMarketAlert>>,
          _is.getType<List<_i9qm4r78.PaiMobileCommand>>,
          _is.getType<List<_iyikb8zy.PaiGitHubRepo>>,
          _is.getType<List<_ird18dvk.PaiMobileCommand>>,
          _is.getType<Map<String, dynamic>>,
          _is.getType<dynamic>,
          _is.getType<List<_i366280u.PaiMobileDecision>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'Greeting',
          'PaiApprovalItem',
          'PaiDashboardBundle',
          'PaiEffectProofReceipt',
          'PaiGitHubConnection',
          'PaiGitHubCredential',
          'PaiGitHubRepo',
          'PaiMarketAlert',
          'PaiMobileCommand',
          'PaiMobileDecision',
          'PaiSecurityAlert',
          'PaiWorkspaceSnapshot',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'pai_approval_item',
      dartName: 'PaiApprovalItem',
      schema: 'public',
      module: 'pai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'externalId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'requestingAgent',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'actionType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'targetResource',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'riskLevel',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'potentialImpact',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'mobileDecision',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'decidedBy',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'syncedBackToDesktop',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAtIso',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'pai_approval_ext_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'externalId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'pai_approval_org_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'pai_effectproof_receipt',
      dartName: 'PaiEffectProofReceipt',
      schema: 'public',
      module: 'pai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'externalId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'sequenceNumber',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'requestingAgent',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'targetResource',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'verificationStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'verificationNotes',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'evidenceHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'chainHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'signatureB64',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'timestampIso',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'pai_receipt_ext_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'externalId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'pai_receipt_org_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'pai_github_connection',
      dartName: 'PaiGitHubConnection',
      schema: 'public',
      module: 'pai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'githubUsername',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'hasToken',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'tokenPreview',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'repoCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'publicRepoCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'privateRepoCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'totalOpenIssues',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'totalOpenPrs',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'failingCiCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'securityFindingsCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'lastSyncedAtIso',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'pai_gh_conn_org_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'pai_github_credential',
      dartName: 'PaiGitHubCredential',
      schema: 'public',
      module: 'pai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'githubUsername',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'personalAccessToken',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAtIso',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'pai_gh_cred_org_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'pai_github_repo',
      dartName: 'PaiGitHubRepo',
      schema: 'public',
      module: 'pai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'fullName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'isPrivate',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'defaultBranch',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'primaryLanguage',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'starsCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'openIssuesCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'openPrsCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'latestCommitSha',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'latestCommitMessage',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'latestCommitAtIso',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'latestCiStatus',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'branchProtected',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'hasSecurityPolicy',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'dependabotOpenCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'secretAlertCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'exposedSensitiveFiles',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'securityScore',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'securitySummary',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'htmlUrl',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'pushedAtIso',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'pai_gh_repo_org_full_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'fullName',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'pai_market_alert',
      dartName: 'PaiMarketAlert',
      schema: 'public',
      module: 'pai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'externalId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'competitorName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'detectedChange',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'confidenceLevel',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'uncertainty',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'suggestedAction',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'sourceUrl',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'pai_mkt_ext_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'externalId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'pai_mkt_org_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'pai_mobile_command',
      dartName: 'PaiMobileCommand',
      schema: 'public',
      module: 'pai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'commandType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'instruction',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'responseSummary',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAtIso',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'pai_cmd_org_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'pai_security_alert',
      dartName: 'PaiSecurityAlert',
      schema: 'public',
      module: 'pai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'externalId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'eventType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'severity',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'summary',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'recommendedRemediation',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'timestampIso',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'pai_sec_ext_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'externalId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'pai_sec_org_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'pai_workspace_snapshot',
      dartName: 'PaiWorkspaceSnapshot',
      schema: 'public',
      module: 'pai',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'organizationId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'organizationName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'delayedOrdersCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'overdueInvoicesCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'revenueAtRiskUsd',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'openSecurityFindings',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'activeMarketAlerts',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'verifiedReceiptsCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'effectProofChainIntact',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'emergencyPaused',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'lastSyncedAtIso',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'pai_snapshot_org_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'organizationId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _i2qarljt.PaiGitHubCredential) {
      return _i2qarljt.PaiGitHubCredential.fromJson(data) as T;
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
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i7cy8r9x.PaiApprovalItem?>()) {
      return (data != null ? _i7cy8r9x.PaiApprovalItem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i2uwekzf.PaiDashboardBundle?>()) {
      return (data != null ? _i2uwekzf.PaiDashboardBundle.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_is38610k.PaiEffectProofReceipt?>()) {
      return (data != null
              ? _is38610k.PaiEffectProofReceipt.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i20d3sko.PaiGitHubConnection?>()) {
      return (data != null
              ? _i20d3sko.PaiGitHubConnection.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i2qarljt.PaiGitHubCredential?>()) {
      return (data != null
              ? _i2qarljt.PaiGitHubCredential.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iyikb8zy.PaiGitHubRepo?>()) {
      return (data != null ? _iyikb8zy.PaiGitHubRepo.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ichfsqo6.PaiMarketAlert?>()) {
      return (data != null ? _ichfsqo6.PaiMarketAlert.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i9qm4r78.PaiMobileCommand?>()) {
      return (data != null ? _i9qm4r78.PaiMobileCommand.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ilplbwbj.PaiMobileDecision?>()) {
      return (data != null ? _ilplbwbj.PaiMobileDecision.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iyvm0yxk.PaiSecurityAlert?>()) {
      return (data != null ? _iyvm0yxk.PaiSecurityAlert.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_if70mmdm.PaiWorkspaceSnapshot?>()) {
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
    if (t == List<_ird18dvk.PaiMobileCommand>) {
      return (data as List)
              .map((e) => deserialize<_ird18dvk.PaiMobileCommand>(e))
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
    if (t == List<_i366280u.PaiMobileDecision>) {
      return (data as List)
              .map((e) => deserialize<_i366280u.PaiMobileDecision>(e))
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
      _i2qarljt.PaiGitHubCredential => 'PaiGitHubCredential',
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
      case _i2qarljt.PaiGitHubCredential():
        return 'PaiGitHubCredential';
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
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
    if (dataClassName == 'PaiGitHubCredential') {
      return deserialize<_i2qarljt.PaiGitHubCredential>(data['data']);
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
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('pai', this);
    _iacs.Protocol().registerHostProtocol('pai', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i7cy8r9x.PaiApprovalItem:
        return _i7cy8r9x.PaiApprovalItem.t;
      case _is38610k.PaiEffectProofReceipt:
        return _is38610k.PaiEffectProofReceipt.t;
      case _i20d3sko.PaiGitHubConnection:
        return _i20d3sko.PaiGitHubConnection.t;
      case _i2qarljt.PaiGitHubCredential:
        return _i2qarljt.PaiGitHubCredential.t;
      case _iyikb8zy.PaiGitHubRepo:
        return _iyikb8zy.PaiGitHubRepo.t;
      case _ichfsqo6.PaiMarketAlert:
        return _ichfsqo6.PaiMarketAlert.t;
      case _i9qm4r78.PaiMobileCommand:
        return _i9qm4r78.PaiMobileCommand.t;
      case _iyvm0yxk.PaiSecurityAlert:
        return _iyvm0yxk.PaiSecurityAlert.t;
      case _if70mmdm.PaiWorkspaceSnapshot:
        return _if70mmdm.PaiWorkspaceSnapshot.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
