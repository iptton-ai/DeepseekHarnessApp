// Conformance: App 的 alpha 端点翻译层 ↔ tool/codegen/schemas 导出的 typert
// 端点注册表(dsh 0.3.0-rc.2,stage 1 export-schemas.mjs 从桌面 App asar 的
// 运行时 typert 贡献导出;上一适配基线 0.2.1-rc.1)。
//
// lib/wire/generated 仍钉 0.1.1-rc.2 契约(generate_dart.dart STAGE-2 HOLD:
// rc.2 事件词汇 MuxFrame/HostFrame 无 alpha schema 源,store 迁移推迟到
// 0.1.2-rc 冻结)——因此由本测试把翻译表钉死在真实注册表上:翻译目标必须
// 存在、流端点必须在册、App 依赖的 args 形状必须逐字一致。dsh 升级后
// 先跑 node tool/codegen/export-schemas.mjs,这里会失败并指出漂移。
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart' show ConnectionController;
import 'package:singleman/wire/generated/wire_generated.dart';

List<String> requiredKeys(Map<String, dynamic> schema) =>
    (schema['required'] as List?)?.cast<String>() ?? const <String>[];

Map<String, dynamic> schemaProps(Map<String, dynamic> schema) =>
    schema['properties'] as Map<String, dynamic>;

void main() {
  final manifest =
      jsonDecode(File('tool/codegen/schemas/manifest.json').readAsStringSync())
          as Map<String, dynamic>;
  final endpoints = (manifest['endpoints'] as List)
      .cast<Map<String, dynamic>>()
      .map((e) => (
            endpoint: e['endpoint'] as String,
            mode: e['mode'] as String,
            params: (e['parameters'] as List?)
                    ?.map((p) => (p as Map<String, dynamic>)['wire'] as String)
                    .toList() ??
                const <String>[],
          ))
      .toList();
  final byName = {for (final e in endpoints) e.endpoint: e};
  final rawByName = {
    for (final e in (manifest['endpoints'] as List).cast<Map<String, dynamic>>())
      e['endpoint'] as String: e,
  };

  test('registry pin: exported from the installed dsh (bump on upgrade)', () {
    expect(manifest['dshVersion'] as String, '0.3.0-rc.2');
    // zod 小版本决定 anyOf 成员的吐出顺序(4.6.5 → 4.6.6 仅顺序变化,
    // 不是契约漂移);与快照同批升级,钉住防「混版对比」的假性漂移。
    expect(manifest['zodVersion'] as String, '4.6.6');
    expect(manifest['source'] as String, 'typert-runtime');
  });

  test('registry shape: slash-only endpoint names, stream set exact', () {
    expect(
      endpoints.where((e) => !e.endpoint.contains('/')).toList(),
      isEmpty,
      reason: 'typert endpoints are <ns>/<method>',
    );
    final streams =
        endpoints.where((e) => e.mode == 'stream').map((e) => e.endpoint).toList()..sort();
    // 0.1.5-alpha.1 新增 workspaceFiles/changes 流;0.1.6-alpha.1 新增
    // terminal/follow、0.1.6-alpha.2 新增 terminal/retain;0.1.7-alpha.2
    // 新增 account/watch、job/follow、job/list、speech/follow;
    // 0.2.1-rc.1:terminal/follow 退役(与 resize/write 一起并入
    // terminal/attach 流)、新增 account/watchExpiry、
    // productAnalytics/watchPolicy、remoteAccess/follow、
    // terminal/attach、userQuestions/attachWait;
    // 0.3.0-rc.2(自 0.2.1-rc.1 累计):新增 appCast/events、
    // connectorAccounts/watch、connectors/watchServers、cuaAccess/sessionApps、
    // deviceHub/presence、forgePanel/{changeRequestStates,changesLens,extensions,
    // follow,providerHosts,reviewChangeRequest,reviewCount,reviewLists}、
    // frameForwarding/events、mcpManager/watch、officePreview/{events,open,retain}、
    // pluginEvents/follow、readAloud/{follow,sample,synthesize}、
    // session/observeEvent|observeProjections|observeState、sessionAutoResume/watch、
    // sessionStatus/follow、terminal/watch、toolResults/watch。
    expect(streams, [
      'account/watch',
      'account/watchExpiry',
      'appCast/events',
      'connectorAccounts/watch',
      'connectors/watchServers',
      'cuaAccess/sessionApps',
      'deviceHub/presence',
      'forgePanel/changeRequestStates',
      'forgePanel/changesLens',
      'forgePanel/extensions',
      'forgePanel/follow',
      'forgePanel/providerHosts',
      'forgePanel/reviewChangeRequest',
      'forgePanel/reviewCount',
      'forgePanel/reviewLists',
      'frameForwarding/events',
      'job/follow',
      'job/list',
      'mcpManager/watch',
      'officePreview/events',
      'officePreview/open',
      'officePreview/retain',
      'pluginEvents/follow',
      'productAnalytics/watchPolicy',
      'readAloud/follow',
      'readAloud/sample',
      'readAloud/synthesize',
      'remoteAccess/follow',
      'session/control',
      'session/follow',
      'session/observeEvent',
      'session/observeProjections',
      'session/observeState',
      'sessionAutoResume/watch',
      'sessionStatus/follow',
      'speech/follow',
      'terminal/attach',
      'terminal/retain',
      'terminal/watch',
      'toolResults/watch',
      'userQuestions/attachWait',
      'workspace/follow',
      'workspaceFiles/changes',
    ]);
  });

  test('translation table: every mapped target is a registered endpoint', () {
    // llmModels/workspaceList 在 alpha 已退役且无翻译(调用面不存在);
    // 0.1.7-alpha.2 再退役:subagents/list(子代理目录改走 session/
    //   projections 的 subagentCatalog 投影)、agentPresets/copy 与
    //   deletePreset、settings/openAgentPresetDirectory(预设编辑面收窄;
    //   App 本无调用方,翻译表条目保留但不再可调)。
    // 0.2.1-rc.1 修正:agentPresets/read 在 alpha.2 后回归(rc.2 起一直在
    //   册)—— 从退役集合移除,翻译目标照常钉在册。
    const retired = <String>{
      RpcMethods.llmModels,
      RpcMethods.workspaceList,
      RpcMethods.subagentList,
      RpcMethods.agentPresetCopy,
      RpcMethods.agentPresetRemove,
      RpcMethods.agentPresetOpenDocument,
    };
    for (final method in kAllRpcMethods) {
      if (retired.contains(method)) continue;
      final target = alphaWireMethod(method);
      final entry = byName[target];
      expect(entry, isNotNull, reason: '$method -> $target not in registry');
      expect(entry!.mode, 'unary', reason: '$method -> $target must be unary');
    }
    // 0.3.0-rc.2(自 0.2.1-rc.1)改名 —— 旧目标端点已从注册表退役,翻译表
    // 必须指向替位端点(否则活体 404 → 握手/功能断裂):
    // - session/modelCatalog → models/catalog(模型目录迁入 settings 控制器;
    //   握手/活性探测腿直连的 kProbeEndpoint 同步);
    // - subagents/interruptByParent → subagents/interruptByUser;
    // - session/openWorkspacePath → desktopFiles/open(App 无调用方,表项保活)。
    expect(alphaWireMethod(RpcMethods.sessionModels), 'models/catalog');
    expect(alphaWireMethod(RpcMethods.hostDescribe), 'models/catalog');
    expect(alphaWireMethod(RpcMethods.subagentInterrupt), 'subagents/interruptByUser');
    expect(alphaWireMethod(RpcMethods.hostOpenPath), 'desktopFiles/open');
    expect(ConnectionController.kProbeEndpoint, 'models/catalog');
    expect(byName[ConnectionController.kProbeEndpoint], isNotNull);
  });

  test('wire args shapes the translation layer relies on, verbatim', () {
    final expected = <String, List<String>>{
      // 宿主参数名逐字上 wire(session/list 恰是 _request)。
      'session/list': ['_request'],
      'session/prompt': ['request'],
      'session/attachment': ['request'],
      'session/page': ['request'],
      'session/rename': ['request'],
      'skills/list': ['request'],
      'subagents/prompt': ['request'],
      'directoryPicker/list': ['path'],
      // goals 系:agentId + ref/request。
      'goals/create': ['agentId', 'request'],
      'goals/edit': ['agentId', 'ref', 'request'],
      'goals/pause': ['agentId', 'ref'],
      // commands/execute 的 submittedAttachments 是必填参数(空附件发 [];
      // 0.1.3-alpha.2 由 images 改名,项为 {type:'image'|'file'} 判别联合)。
      'commands/execute': ['agentId', 'line', 'submittedAttachments'],
      'commands/list': ['agentId'],
      // llm/discoverModels: settingsNs 平铺 + request 包裹。
      'llm/discoverModels': ['settingsNs', 'request'],
      // 0.3.0-rc.2 替位端点:模型目录无参;用户侧中断只寻址目标会话;
      // desktopFiles/open 参数与被替的 session/openWorkspacePath 逐键相同。
      'models/catalog': <String>[],
      'subagents/interruptByUser': <String>['childSessionId'],
      'desktopFiles/open': <String>['request'],
    };
    for (final entry in expected.entries) {
      final reg = byName[entry.key];
      expect(reg, isNotNull, reason: entry.key);
      expect(reg!.params, entry.value,
          reason: '${entry.key} wire params drifted');
    }
  });

  test('slash-native call sites: every direct endpoint is registered', () {
    // store 层绕过旧点命名、直接以斜杠名调用的端点(cordis_store 常量、
    // command_store、feedback_store)。「commands/change」是转发事件名非端点。
    const direct = <String>[
      'commands/execute',
      'commands/list',
      'messageFeedback/delete',
      'messageFeedback/list',
      'messageFeedback/put',
      'dynamicCordisRunner/inventory',
      'dynamicCordisRunner/resolveRequestRun',
      'dynamicCordisRunner/runHostHalf',
      'dynamicCordisRunner/stopFromPanel',
      'dynamicCordisRunner/undefineFromPanel',
    ];
    for (final ep in direct) {
      final entry = byName[ep];
      expect(entry, isNotNull, reason: '$ep called by stores but not in registry');
      expect(entry!.mode, 'unary', reason: ep);
    }
  });

  test('prompt requestId is required on the wire (alpha contract)', () {
    final domain = jsonDecode(
            File('tool/codegen/schemas/api-session-controller.json').readAsStringSync())
        as Map<String, dynamic>;
    final schemas = domain['schemas'] as Map<String, dynamic>;
    final req = schemas['SessionPromptRequest'] as Map<String, dynamic>;
    expect((req['required'] as List).cast<String>(),
        containsAll(<String>['requestId', 'sessionId', 'mode', 'content']));
    // follow 快照地址必填(首页 = follow snapshot 语义)。
    final follow = schemas['SessionFollowRequest'] as Map<String, dynamic>;
    expect((follow['required'] as List).cast<String>(), ['address']);
  });

  test('commands/execute submittedAttachments: required + image|file union', () {
    final domain =
        jsonDecode(File('tool/codegen/schemas/commands.json').readAsStringSync())
            as Map<String, dynamic>;
    final args = (domain['schemas'] as Map<String, dynamic>)['CommandsExecuteArgs']
        as Map<String, dynamic>;
    expect((args['required'] as List).cast<String>(),
        containsAll(<String>['agentId', 'line', 'submittedAttachments']));
    // 0.1.3-alpha.2:参数由 images 改名 submittedAttachments,项从裸
    // {mediaType,data,name?} 变为 CommandSubmitAttachment 判别联合 ——
    // image 支必须带 type:'image',file 支带 receiptId。
    final props = args['properties'] as Map<String, dynamic>;
    expect(props.containsKey('images'), isFalse,
        reason: 'images 已在 0.1.3-alpha.2 改名为 submittedAttachments');
    final union = ((props['submittedAttachments'] as Map<String, dynamic>)['items']
        as Map<String, dynamic>)['anyOf'] as List;
    final byType = <String, Map<String, dynamic>>{
      for (final branch in union.cast<Map<String, dynamic>>())
        ((branch['properties'] as Map<String, dynamic>)['type']
            as Map<String, dynamic>)['const'] as String: branch,
    };
    expect(byType.keys.toSet(), <String>{'image', 'file'});
    expect((byType['image']!['required'] as List).cast<String>(),
        containsAll(<String>['type', 'mediaType', 'data']));
    expect((byType['file']!['required'] as List).cast<String>(),
        containsAll(<String>['type', 'receiptId']));
  });

  test('subagents/prompt request is a strict {requestId, childSessionId, delivery, content, clientTimeZone?}', () {
    final domain = jsonDecode(
            File('tool/codegen/schemas/subagent.json').readAsStringSync())
        as Map<String, dynamic>;
    final req = (domain['schemas'] as Map<String, dynamic>)['SubagentPromptRequest']
        as Map<String, dynamic>;
    // 0.1.3-alpha.2:delivery 必填;0.2.1-rc.2(含 0.3.0):strictObject 删除
    // parentSessionId 与 mode —— 用户侧续聊只寻址目标会话,谱系留在
    // history 地址里。多发这两个键即被网关参数校验拒绝。
    expect((req['required'] as List).cast<String>(),
        <String>['requestId', 'childSessionId', 'delivery', 'content']);
    expect(req['additionalProperties'], isFalse);
    expect((req['properties'] as Map<String, dynamic>).keys.toSet(),
        <String>{'requestId', 'childSessionId', 'delivery', 'content', 'clientTimeZone'});
    final delivery =
        (req['properties'] as Map<String, dynamic>)['delivery'] as Map<String, dynamic>;
    expect(
      (delivery['anyOf'] as List)
          .cast<Map<String, dynamic>>()
          .map((b) => b['const'])
          .toList(),
      <String>['queue', 'steer'],
    );
    // 翻译层:store 调用面仍带 parent(上下文),但 args 只剩 childSessionId。
    expect(
      alphaWireArgs(RpcMethods.subagentInterrupt, <String, dynamic>{
        'parentSessionId': 'p1',
        'childSessionId': 'c1',
        'mode': 'continuable',
      }),
      <String, dynamic>{'args': <String, dynamic>{'childSessionId': 'c1'}},
    );
  });

  test('fileUploads/upload registered but uncalled (new in 0.1.3-alpha.2)', () {
    // 新端点:文件上传收据。App 目前只上行图片(prompt content image 块),
    // 尚无文件附件功能,故只钉「在册且为 unary」,不做翻译。
    final entry = byName['fileUploads/upload'];
    expect(entry, isNotNull);
    expect(entry!.mode, 'unary');
    expect(entry.params, <String>['agentId', 'request']);
  });

  test('0.1.5-alpha.1 additions registered but uncalled: goals/get + workspaceFiles/*',
      () {
    // 新增端点(均无人调用,只钉在册;workspaceFiles 是 web 文件树面板的
    // 后端,App 端无对应 UI)。goals/get 补齐了目标单查。
    // 0.1.5-alpha.2:workspaceFiles 全系寻址参数 agentId → workspaceFileScopeId
    // (lookup 源,语义仍是 SessionId;App 不调用该域,纯钉形状)。
    final additions = <String, (String, List<String>)>{
      'goals/get': ('unary', <String>['agentId']),
      'workspaceFiles/changes': ('stream', <String>['workspaceFileScopeId', 'path']),
      'workspaceFiles/list': ('unary', <String>['workspaceFileScopeId', 'path']),
      'workspaceFiles/read':
          ('unary', <String>['workspaceFileScopeId', 'path', 'range']),
      'workspaceFiles/readBytes':
          ('unary', <String>['workspaceFileScopeId', 'path', 'options']),
      'workspaceFiles/stat':
          ('unary', <String>['workspaceFileScopeId', 'path']),
    };
    for (final e in additions.entries) {
      final entry = byName[e.key];
      expect(entry, isNotNull, reason: '${e.key} expected in registry');
      expect(entry!.mode, e.value.$1, reason: e.key);
      expect(entry.params, e.value.$2, reason: '${e.key} wire params drifted');
    }
  });

  test('0.1.5-alpha.2 additions registered but uncalled', () {
    // 新增 2 端点:sessionFeedback/record(新包 dsh-command-feedback,会话级
    // 文本反馈;与 messageFeedback 逐条点评不同面)。workspaceFiles
    // readAll/readRelated 曾在此批加入,0.1.7-alpha.2 又随文件面板端面
    // 收窄退役(见下文 0.1.7 drift 块),不再钉在册。
    final additions = <String, (String, List<String>)>{
      'sessionFeedback/record': ('unary', <String>['request']),
    };
    for (final e in additions.entries) {
      final entry = byName[e.key];
      expect(entry, isNotNull, reason: '${e.key} expected in registry');
      expect(entry!.mode, e.value.$1, reason: e.key);
      expect(entry.params, e.value.$2, reason: '${e.key} wire params drifted');
    }
    // workspaceFiles 域已无 agentId 残留(改名彻底)。
    for (final e in endpoints) {
      if (e.endpoint.startsWith('workspaceFiles/')) {
        expect(e.params.contains('agentId'), isFalse,
            reason: '${e.endpoint} should address via workspaceFileScopeId');
      }
    }
  });

  test('0.1.5-alpha.2 optional additions stay tolerable (no breaking drift)', () {
    // 本轮 App 调用面上的变化全部是「可选新增」,钉住不改必填:
    // ① session/openWorkspacePath 增可选 action:'reveal' —— 该端点已在
    //   0.2.3-alpha.3 迁为 desktopFiles/open(同参同果,见 0.3.0 drift 块)。
    // ② projections.values 增可选 subagentCatalog(子代理目录投影)——
    //   values 值对象无 required 键,App 透传 Map、UI 只读已知键。
    // ③ llm/discoverModels 模型项增可选 error;messageFeedback 条目增可选
    //   category(七值枚举)—— 均为响应侧可选字段,解析层宽松忽略。
    final domain = jsonDecode(
            File('tool/codegen/schemas/api-session-controller.json').readAsStringSync())
        as Map<String, dynamic>;
    final schemas = domain['schemas'] as Map<String, dynamic>;
    final follow = (schemas['SessionFollowRequest'] as Map<String, dynamic>);
    expect((follow['required'] as List).cast<String>(), ['address']);
    final values = ((((schemas['SessionFollowFrame']
                    as Map<String, dynamic>)['anyOf'] as List)
            .cast<Map<String, dynamic>>()[1]['properties'] as Map<String,
                dynamic>)['projections'] as Map<String, dynamic>)['properties']
        as Map<String, dynamic>;
    final valuesObj = ((values['values'] as Map<String, dynamic>)['allOf'] as List)
        .cast<Map<String, dynamic>>()[0];
    expect(valuesObj['required'], isNull,
        reason: 'projections.values 键全可选(inbox/subagentCatalog 均增量)');
    expect(
      (valuesObj['properties'] as Map<String, dynamic>).containsKey('subagentCatalog'),
      isTrue,
    );

    final llm = jsonDecode(
            File('tool/codegen/schemas/llm.json').readAsStringSync())
        as Map<String, dynamic>;
    final discoverArgs = (llm['schemas'] as Map<String, dynamic>)['LlmDiscoverModelsArgs']
        as Map<String, dynamic>;
    expect((discoverArgs['required'] as List).cast<String>(),
        containsAll(<String>['settingsNs', 'request']));

    final mf = jsonDecode(
            File('tool/codegen/schemas/message-feedback.json').readAsStringSync())
        as Map<String, dynamic>;
    final putReq = (mf['schemas'] as Map<String, dynamic>)['MessageFeedbackPutRequest']
        as Map<String, dynamic>;
    // put 信封必填不含 category(App 不发,宿主不强制;category 仅可选枚举)。
    expect((putReq['required'] as List).cast<String>(),
        isNot(contains('category')));
    expect(
      (putReq['properties'] as Map<String, dynamic>).containsKey('category'),
      isTrue,
    );
  });

  test('0.1.6-alpha.2 additions registered but uncalled', () {
    // 新增端点:officeToPdf/*(office 转 PDF)、pluginManager/*(插件安装
    // 管理八件)。App 均无调用方,只钉在册。0.2.2-alpha.3:officeToPdf 包
    // 改名 dsh-office-kit,端点随之 officeKit/*(参数逐键不变);
    // 0.3.0-rc.2:pluginManager/listBundles 增可选 options 参数。
    // agentTeams/* 曾在此批进注册表:0.1.7-alpha.2 任务板只读化(仅剩
    // view),**0.2.1-rc.1 起 Remote API 整体退役**(experimental 包不再
    // 携带 typert 贡献,活体 404)—— 团队数据源迁至 session/projections
    // 的 agentTeam 投影(TeamStore 双源取数)。
    final additions = <String, (String, List<String>)>{
      'officeKit/generation': ('unary', <String>[]),
      'officeKit/render':
          ('unary', <String>['workspaceFileScopeId', 'path', 'priority']),
      'pluginManager/cancelInstall': ('unary', <String>['requestId']),
      'pluginManager/inspect': ('unary', <String>['spec', 'options']),
      'pluginManager/installBundle': ('unary', <String>['spec', 'options']),
      'pluginManager/listBundles': ('unary', <String>['options']),
      'pluginManager/listPlugins': ('unary', <String>[]),
      'pluginManager/removeBundle': ('unary', <String>['name']),
      'pluginManager/setBundleEnabled': ('unary', <String>['name', 'enabled']),
      'pluginManager/setPluginEnabled': ('unary', <String>['id', 'enabled']),
    };
    for (final e in additions.entries) {
      final entry = byName[e.key];
      expect(entry, isNotNull, reason: '${e.key} expected in registry');
      expect(entry!.mode, e.value.$1, reason: e.key);
      expect(entry.params, e.value.$2, reason: '${e.key} wire params drifted');
    }
    for (final ep in ['agentTeams/view', 'agentTeams/createTask', 'agentTeams/updateTask']) {
      expect(byName.containsKey(ep), isFalse, reason: '$ep 应已退役(0.2.1 Remote API 撤面)');
    }
  });

  test('0.1.6-alpha.2 breaking drift: queue control frames retired, inbox projection', () {
    // SessionControlFrame baseline 的 value 不再含 queues,anyOf 也删掉了
    // type:'queue' 变体 —— pending 输入改走持久 inbox 投影
    // ({'next-turn': [...], 'next-step': [...]})。App 在 connection 合成层
    // 把 inbox 投影映射回旧 MuxFrameSessionQueue(next-turn=queued、
    // next-step=steering),下游 store/UI 零改动。本测试钉死新形状。
    // 0.1.7-alpha.2 再进一步:baseline 的 jobs 键也退役(后台任务快照迁至
    // job/* 域流,ConnectionController.openJobList 消费 job/list)。
    final domain = jsonDecode(
            File('tool/codegen/schemas/api-session-controller.json').readAsStringSync())
        as Map<String, dynamic>;
    final schemas = domain['schemas'] as Map<String, dynamic>;
    final frame = schemas['SessionControlFrame'] as Map<String, dynamic>;
    final variants = (frame['anyOf'] as List).cast<Map<String, dynamic>>();
    final baseline = variants
        .firstWhere((v) => ((v['properties'] as Map<String, dynamic>)['type']
                as Map<String, dynamic>)['const'] ==
            'baseline');
    final valueProps = (((baseline['properties'] as Map<String, dynamic>)['value']
            as Map<String, dynamic>)['properties'] as Map<String, dynamic>);
    expect(valueProps.containsKey('queues'), isFalse,
        reason: 'queues 已退役,pending 输入走 inbox 投影');
    expect(valueProps.containsKey('jobs'), isFalse,
        reason: 'jobs 已退役(0.1.7-alpha.2 起迁至 job/* 域流)');
    expect(valueProps.containsKey('projections'), isTrue);
    final queueVariant = variants.any((v) =>
        ((v['properties'] as Map<String, dynamic>)['type']
                as Map<String, dynamic>)['const'] ==
            'queue');
    expect(queueVariant, isFalse, reason: "type:'queue' 控制帧已删除");
    // updateQueue 调用面仍可用:sessionId+itemId+action 信封未变。
    final updateReq = schemas['SessionUpdateQueueRequest'] as Map<String, dynamic>;
    expect((updateReq['required'] as List).cast<String>(),
        <String>['sessionId', 'itemId', 'action']);
    final actions = ((updateReq['properties']
            as Map<String, dynamic>)['action'] as Map<String, dynamic>)['anyOf'] as List;
    final kinds = <String>{
      for (final a in actions.cast<Map<String, dynamic>>())
        ((a['properties'] as Map<String, dynamic>)['kind']
            as Map<String, dynamic>)['const'] as String,
    };
    expect(kinds, containsAll(<String>['edit', 'remove', 'steer']));
  });

  test('0.1.6-alpha.1 additions registered but uncalled', () {
    // 新增端点:permissionPresets/catalog(新包 dsh-permission-presets,
    // 权限预设目录;App 现行 permission 预设走 commands/execute 装饰命令,
    // 未动)+ workspace/unarchiveSession(归档逆操作)。App 均无调用方,
    // 只钉在册。
    // terminal/* 写面(follow/resize/write)曾在此批加入,0.2.1-rc.1
    // 退役(统一并入 terminal/attach 流);retain 仍在。
    final additions = <String, (String, List<String>)>{
      'permissionPresets/catalog': ('unary', <String>[]),
      'terminal/close': ('unary', <String>['agentId', 'id']),
      'terminal/create': ('unary', <String>['agentId', 'request']),
      'terminal/environment': ('unary', <String>['agentId']),
      'terminal/list': ('unary', <String>['sessionId']),
      'terminal/rename': ('unary', <String>['agentId', 'id', 'title']),
      'terminal/shells': ('unary', <String>['agentId']),
      'terminal/retain': ('stream', <String>['sessionId', 'id']),
      'workspace/unarchiveSession': ('unary', <String>['request']),
    };
    for (final e in additions.entries) {
      final entry = byName[e.key];
      expect(entry, isNotNull, reason: '${e.key} expected in registry');
      expect(entry!.mode, e.value.$1, reason: e.key);
      expect(entry.params, e.value.$2, reason: '${e.key} wire params drifted');
    }
    for (final ep in ['terminal/follow', 'terminal/resize', 'terminal/write']) {
      expect(byName.containsKey(ep), isFalse, reason: '$ep 应已退役(0.2.1 并入 terminal/attach)');
    }
  });

  test('0.1.7-alpha.2 drift: retirements, additions, param drifts', () {
    // 破坏性退役(端点整条从注册表消失;agentPresets/read 在 rc.2 回归,
    // 不在此列):
    // - agentTeams/createTask|updateTask → 任务板只读(0.2.1 连 view 也退役)
    // - subagents/list → subagentCatalog 投影(session/projections + follow/
    //   control 投影帧;SubagentStore 种子改走 session/projections)
    // - agentPresets/copy|deletePreset、settings/canOpenAgentPresetDirectory、
    //   settings/openAgentPresetDirectory → 预设编辑面收窄(App 无调用方)
    // - workspaceFiles/readAll|readRelated → 文件面板端面收窄(App 无调用方)
    for (final ep in [
      'agentTeams/createTask',
      'agentTeams/updateTask',
      'subagents/list',
      'agentPresets/copy',
      'agentPresets/deletePreset',
      'settings/canOpenAgentPresetDirectory',
      'settings/openAgentPresetDirectory',
      'workspaceFiles/readAll',
      'workspaceFiles/readRelated',
    ]) {
      expect(byName.containsKey(ep), isFalse, reason: '$ep 应已退役');
    }
    // 0.2.1-rc.1 修正:agentPresets/read 回归在册(App 仍无调用方)。
    expect(byName['agentPresets/read'], isNotNull);
    expect(byName['agentPresets/read']!.mode, 'unary');
    // 新增端点(App 均无调用方,只钉在册与 wire 参数形状):
    // account/*(dsh 账户面,新包 dsh-api-account-controller)、job/*(后台
    // 作业面;job/follow|job/list 是流)、speech/*(语音转写,experimental
    // 包)、session/projections(投影按需拉取;子代理目录新事实源)、
    // session/workspacePathApplications、workspace/initializeDefault|pinSession|
    // unpinSession、pluginManager/registries|waitForInstall、
    // pluginRegistryProbe/fastest(大陆镜像优选)。
    // 参数漂移(相对 alpha.2,rc.2+ 累计):account 系增 client 元数据参
    // (AccountClientMetadata:locale+timezoneOffsetSeconds);speech/prepare
    // 增可选 options;workspace/initializeDefault 收窄为无参。
    final additions = <String, (String, List<String>)>{
      'account/cancelSignIn': ('unary', <String>['attemptId']),
      'account/getBalance': ('unary', <String>['client']),
      'account/getProfile': ('unary', <String>['client']),
      'account/getState': ('unary', <String>[]),
      'account/signOut': ('unary', <String>['client']),
      'account/startSignIn':
          ('unary', <String>['client', 'callbackOrigin', 'loginSource']),
      'account/watch': ('stream', <String>[]),
      'job/follow': ('stream', <String>['request']),
      'job/kill': ('unary', <String>['request']),
      'job/list': ('stream', <String>['request']),
      'pluginManager/registries': ('unary', <String>[]),
      'pluginManager/waitForInstall': ('unary', <String>['requestId']),
      'pluginRegistryProbe/fastest': ('unary', <String>[]),
      'session/projections': ('unary', <String>['request']),
      // session/workspacePathApplications 已于 0.2.3-alpha.3 迁为
      // desktopFiles/applications(见 0.3.0 drift 块)。
      'speech/cancelPreparation': ('unary', <String>['providerId']),
      'speech/catalog': ('unary', <String>[]),
      'speech/configure': ('unary', <String>['patch']),
      'speech/follow': ('stream', <String>[]),
      'speech/prepare': ('unary', <String>['providerId', 'options']),
      'speech/transcribe': ('unary', <String>['request']),
      'workspace/initializeDefault': ('unary', <String>[]),
      'workspace/pinSession': ('unary', <String>['request']),
      'workspace/unpinSession': ('unary', <String>['request']),
    };
    for (final e in additions.entries) {
      final entry = byName[e.key];
      expect(entry, isNotNull, reason: '${e.key} expected in registry');
      expect(entry!.mode, e.value.$1, reason: e.key);
      expect(entry.params, e.value.$2, reason: '${e.key} wire params drifted');
    }
    // 既有端点参数漂移(App 无调用方,纯钉形状):pluginManager/inspect
    // 增可选 options;workspaceFiles/changes 增 path 过滤;readBytes 的
    // range → options(range 语义并入选项对象)。
    expect(byName['pluginManager/inspect']!.params,
        <String>['spec', 'options']);
    expect(byName['workspaceFiles/changes']!.params,
        <String>['workspaceFileScopeId', 'path']);
    expect(byName['workspaceFiles/readBytes']!.params,
        <String>['workspaceFileScopeId', 'path', 'options']);
  });

  test('0.1.7-alpha.2 subagentCatalog projection shape (subagents/list successor)',
      () {
    // subagents/list 退役后,子代理目录事实源 = subagentCatalog 投影:
    // session/projections 响应 values.subagentCatalog(可选键,缺席=未就绪),
    // 条目 {id, createdAt, mode('one-shot'|'continuable'|'unknown'), label?}
    // —— 不再携带 activity/hasChildren/parentAvailable(运行态由
    // host/session-status 帧行内维护,谱系由子目录懒装载)。
    final domain = jsonDecode(
            File('tool/codegen/schemas/api-session-controller.json').readAsStringSync())
        as Map<String, dynamic>;
    final schemas = domain['schemas'] as Map<String, dynamic>;
    final args = schemas['SessionProjectionsArgs'] as Map<String, dynamic>;
    expect(((args['properties'] as Map<String, dynamic>)['request']
            as Map<String, dynamic>)['required'] as List,
        <String>['sessionId']);
    final variants = (schemas['SessionProjectionsValue'] as Map<String,
            dynamic>)['anyOf'] as List;
    final object = variants.cast<Map<String, dynamic>>()[1];
    final values = ((((object['properties'] as Map<String, dynamic>)['values']
                    as Map<String, dynamic>)['allOf'] as List)
            .cast<Map<String, dynamic>>()[0]['properties'] as Map<String,
                dynamic>)['subagentCatalog'] as Map<String, dynamic>;
    final modes = <String>{};
    for (final branch
        in (values['items'] as Map<String, dynamic>)['anyOf'] as List) {
      final b = branch as Map<String, dynamic>;
      modes.add(((b['properties'] as Map<String, dynamic>)['mode']
          as Map<String, dynamic>)['const'] as String);
    }
    // 0.2.1-rc.1:增 'external'(外部子代理,如 ACP 接入)—— SubagentStore
    // 按 String 透传,UI 走 mode 已知值之外的兜底分支。
    expect(modes, <String>{'one-shot', 'continuable', 'external', 'unknown'});
  });

  test('0.2.1-rc.1 drift: terminal write-face retired, new domains, projections widened', () {
    // ── 注册表层 ────────────────────────────────────────────────────────
    // 退役:terminal/follow|resize|write(终端交互统一并入 terminal/attach
    // 流,帧含 ack/refusal)。新增 12 端点,App 均无调用方,只钉形状:
    // cotTranslation/*(实验 CoT 翻译)、pluginMarket/*(插件市场索引/
    // 搜索,新包 dsh-plugin-market)、productAnalytics/*(产品分析上报,
    // watchPolicy 是流)、remoteAccess/follow(远程接入状态流,新包
    // dsh-api-remote-access)、userQuestions/answer|attachWait(定时问答
    // 应答面,新包 dsh-user-questions;waterfall user-questions/request
    // 仍并存,App 问答卡不受影响)。
    final additions = <String, (String, List<String>)>{
      'cotTranslation/limits': ('unary', <String>[]),
      'cotTranslation/translate': ('unary', <String>['request']),
      'pluginMarket/listIndexes': ('unary', <String>[]),
      'pluginMarket/search': ('unary', <String>['url', 'query']),
      'pluginMarket/setIndexes': ('unary', <String>['urls']),
      'productAnalytics/enabled': ('unary', <String>[]),
      'productAnalytics/report': ('unary', <String>['event']),
      'productAnalytics/watchPolicy': ('stream', <String>[]),
      'remoteAccess/follow': ('stream', <String>[]),
      'terminal/attach': ('stream', <String>['agentId', 'id']),
      'userQuestions/answer': ('unary', <String>['agentId', 'callId', 'answer']),
      'userQuestions/attachWait': ('stream', <String>['agentId', 'callId']),
    };
    for (final e in additions.entries) {
      final entry = byName[e.key];
      expect(entry, isNotNull, reason: '${e.key} expected in registry');
      expect(entry!.mode, e.value.$1, reason: e.key);
      expect(entry.params, e.value.$2, reason: '${e.key} wire params drifted');
    }
    // ── 值面:projections 值集放宽(全部可选新增,App 透传 Map 自然降级)──
    final domain = jsonDecode(
            File('tool/codegen/schemas/api-session-controller.json').readAsStringSync())
        as Map<String, dynamic>;
    final schemas = domain['schemas'] as Map<String, dynamic>;
    Map<String, dynamic> followValues() => ((((schemas['SessionFollowFrame']
                    as Map<String, dynamic>)['anyOf'] as List)
            .cast<Map<String, dynamic>>()[1]['properties'] as Map<String,
                dynamic>)['projections'] as Map<String, dynamic>)['properties']
        as Map<String, dynamic>;
    final values = ((followValues()['values'] as Map<String, dynamic>)['allOf']
            as List)
        .cast<Map<String, dynamic>>()[0]['properties'] as Map<String, dynamic>;
    expect(values['required'], isNull,
        reason: 'projections.values 键全可选(增量不破坏旧客户端)');
    for (final key in [
      'agentTeam', // 团队投影从 host-only 移入值面(TeamStore 投影源)
      'contextBreakdown',
      'contextPressure', // 上下文占用(context meter 消费)
      'plan',
      'tokenUsage',
      'userQuestions',
      'workingDirectory',
    ]) {
      expect(values.containsKey(key), isTrue, reason: 'projections.values.$key');
    }
    // ── 值面:session/projections 增 kind 判别('sequenced'|
    // 'migration-required')—— 会话格式过旧时降级投影,SubagentStore/
    // TeamStore 防御读键不受影响 ──────────────────────────────────────
    final projVariants =
        (schemas['SessionProjectionsValue'] as Map<String, dynamic>)['anyOf'] as List;
    final kinds = <String>{
      for (final v in projVariants.cast<Map<String, dynamic>>())
        if (((v['properties']
                    as Map<String, dynamic>?)?['kind']
                as Map<String, dynamic>?)?['const']
            case final String c)
          c,
    };
    expect(kinds, <String>{'sequenced', 'migration-required'});
    // ── 值面:session/list 条目增可选 formatStatus(会话持久化格式状态;
    // 'migration-required' = 需宿主侧迁移,App 仅透传)─────────────────
    final listItem = ((schemas['SessionListValue'] as Map<String, dynamic>)
        ['properties'] as Map<String, dynamic>)['items'] as Map<String, dynamic>;
    final itemProps = ((listItem['items'] as Map<String, dynamic>)['properties']
        as Map<String, dynamic>);
    expect(itemProps.containsKey('formatStatus'), isTrue);
    // ── 值面:workspace/follow 增 type:'replace' 全量替换帧(value 与
    // baseline 同形)—— alpha_wire.decodeAlphaWorkspace 折成 baseline ──
    final ws = jsonDecode(
            File('tool/codegen/schemas/api-workspace-controller.json').readAsStringSync())
        as Map<String, dynamic>;
    final wsVariants = ((ws['schemas'] as Map<String, dynamic>)['WorkspaceFollowFrame']
            as Map<String, dynamic>)['anyOf'] as List;
    final wsTypes = <String>{
      for (final v in wsVariants.cast<Map<String, dynamic>>())
        ((v['properties'] as Map<String, dynamic>)['type']
            as Map<String, dynamic>)['const'] as String,
    };
    expect(wsTypes, containsAll(<String>['baseline', 'replace', 'upsert']));
    expect(((wsVariants.cast<Map<String, dynamic>>()
                .firstWhere((v) =>
                    ((v['properties'] as Map<String, dynamic>)['type']
                            as Map<String, dynamic>)['const'] ==
                    'replace')['properties'] as Map<String,
                dynamic>)['value'] as Map<String, dynamic>)['required'],
        containsAll(<String>['items', 'archivedSessionIds', 'pinnedSessionIds']));
  });

  test('0.3.0-rc.2 drift: retirements, replacements, consumed value-face changes', () {
    // ── 注册表层:相对 0.2.1-rc.1 退役 12 端点(App 消费过的只有
    // session/modelCatalog、subagents/interruptByParent 与翻译表保活项
    // session/openWorkspacePath,均已改指替位端点)─────────────────────
    for (final ep in <String>[
      'account/ackBonusNotified',
      'account/getUnnotifiedBonuses',
      'officeToPdf/generation',
      'officeToPdf/render',
      'schedule/delete',
      'schedule/update',
      'session/canOpenWorkspacePath',
      'session/initializeDefaultModel',
      'session/modelCatalog',
      'session/openWorkspacePath',
      'session/workspacePathApplications',
      'subagents/interruptByParent',
    ]) {
      expect(byName.containsKey(ep), isFalse, reason: '$ep 应已退役(0.3.0-rc.2)');
    }
    // ── 替位/新增端点在册 + wire 参数(App 相关子集;均无新调用方,
    // 纯钉形状)────────────────────────────────────────────────────────
    final replacements = <String, (String, List<String>)>{
      'models/catalog': ('unary', <String>[]),
      'models/initializeDefaultModel': ('unary', <String>[]),
      'desktopFiles/canOpen': ('unary', <String>[]),
      'desktopFiles/open': ('unary', <String>['request']),
      'desktopFiles/applications': ('unary', <String>['request']),
      'subagents/interruptByUser': ('unary', <String>['childSessionId']),
      'subagents/selectModelByUser': ('unary', <String>['request']),
      'agentTeams/setEnabled': ('unary', <String>['agentId', 'enabled']),
      'schedule/edit': ('unary', <String>['request']),
      'session/events': ('unary', <String>['request']),
      'session/state': ('unary', <String>['request']),
      'session/wait': ('unary', <String>['request']),
      'session/observeEvent': ('stream', <String>['request']),
      'session/observeProjections': ('stream', <String>['request']),
      'session/observeState': ('stream', <String>['request']),
      'workspaceFiles/search':
          ('unary', <String>['workspaceFileScopeId', 'request']),
    };
    for (final e in replacements.entries) {
      final entry = byName[e.key];
      expect(entry, isNotNull, reason: '${e.key} expected in registry');
      expect(entry!.mode, e.value.$1, reason: e.key);
      expect(entry.params, e.value.$2, reason: '${e.key} wire params drifted');
    }
    List<String> sourcesOf(String ep) => [
          for (final p in (rawByName[ep]!['parameters'] as List).cast<Map<String, dynamic>>())
            p['source'] as String,
        ];
    // 参数 source:agentTeams/setEnabled 的 agentId 仍走 typert lookup
    // (宿主自行解析/恢复会话);dynamicCordisRunner/resolveInspectQuery 的
    // agentId 由 lookup 变普通 json(App 不调用,记漂移)。
    expect(sourcesOf('agentTeams/setEnabled'), <String>['lookup', 'json']);
    expect(sourcesOf('dynamicCordisRunner/resolveInspectQuery'),
        <String>['json', 'json', 'json']);
    // App 依赖 lookup 自恢复的调用面未受波及。
    for (final ep in <String>['commands/execute', 'goals/create', 'goals/edit', 'agentPresets/select']) {
      expect(sourcesOf(ep).first, 'lookup', reason: ep);
    }
    // ── 包迁移(端点名不变、贡献包换主):模型目录归 settings 控制器 ──
    expect(rawByName['models/catalog']!['package'], 'dsh-api-settings-controller');
    expect(rawByName['models/initializeDefaultModel']!['package'], 'dsh-api-settings-controller');
    expect(rawByName['desktopFiles/open']!['package'], 'dsh-api-workspace-files');
    expect(rawByName['fileReferences/list']!['package'], 'dsh-file-reference');
    for (final ep in <String>[
      'account/cancelSignIn', 'account/getBalance', 'account/getProfile',
      'account/getState', 'account/hasRunningAccountTasks', 'account/signOut',
      'account/startSignIn', 'account/watch', 'account/watchExpiry',
    ]) {
      expect(rawByName[ep]!['package'], 'dsh-deepseek-account', reason: ep);
    }
    expect(rawByName['session/page']!['resultSchema'], 'SessionEventsPage');
    expect(rawByName['schedule/list']!['resultSchema'], 'ScheduleListResult');
    expect(rawByName['account/watch']!['resultSchema'], 'AccountUpdate');

    // ── 值面(注册表钉不住、App 实际消费的部分)──────────────────────────
    Map<String, dynamic> schemasOf(String file) =>
        (jsonDecode(File('tool/codegen/schemas/$file').readAsStringSync())
                as Map<String, dynamic>)['schemas'] as Map<String, dynamic>;
    final sc = schemasOf('api-session-controller.json');
    final settings = schemasOf('api-settings-controller.json');
    List<String> requiredOf(Map<String, dynamic> s) =>
        (s['required'] as List?)?.cast<String>() ?? const <String>[];
    Map<String, dynamic> propsOf(Map<String, dynamic> s) =>
        s['properties'] as Map<String, dynamic>;

    // ① 模型目录搬家但值形状逐键未变:App 归一(default→current、
    //   routableProviders→routable)照旧,模型选择器零改动。
    final catalog = settings['ModelCatalog'] as Map<String, dynamic>;
    expect(requiredOf(catalog), <String>['default', 'routableProviders', 'groups', 'failures']);
    expect(sc.containsKey('ModelCatalog'), isFalse, reason: '已从 session-controller 迁出');
    expect(propsOf(catalog).keys.toSet(), containsAll(<String>['default', 'routableProviders', 'groups']));
    // 错误码前缀随端点改名(App 无消费方,记漂移):session/provider-* →
    // models/provider-credentials-unavailable|provider-models-unavailable。

    // ② session/control 投影帧「一帧多键」(0.2.2-alpha.2):
    //   {type:'projection', sessionId, seq, changes:[{key, val}]};旧单键
    //   key/value 字段整条删除。alpha_wire 兼容解旧形状,新形状为主路径。
    final controlVariants =
        (sc['SessionControlFrame'] as Map<String, dynamic>)['anyOf'] as List;
    final projection = controlVariants.cast<Map<String, dynamic>>().firstWhere(
        (v) => (propsOf(v)['type'] as Map<String, dynamic>)['const'] == 'projection');
    expect(requiredOf(projection), <String>['type', 'sessionId', 'seq', 'changes']);
    expect(propsOf(projection).keys.toSet(), <String>{'type', 'sessionId', 'seq', 'changes'});
    final changeItem =
        (propsOf(projection)['changes'] as Map<String, dynamic>)['items'] as Map<String, dynamic>;
    expect(requiredOf(changeItem), <String>['key', 'val']);
    expect(propsOf(changeItem).keys.toSet(), <String>{'key', 'val'});
    // baseline 帧:仍是全量投影基线(asOfSeq + values)。
    final baseline = controlVariants.cast<Map<String, dynamic>>().firstWhere(
        (v) => (propsOf(v)['type'] as Map<String, dynamic>)['const'] == 'baseline');
    final baselineValue = propsOf(baseline)['value'] as Map<String, dynamic>;
    expect(requiredOf(baselineValue), <String>['projections']);
    final perSession = (propsOf(baselineValue)['projections'] as Map<String, dynamic>)['additionalProperties']
        as Map<String, dynamic>;
    expect(requiredOf(perSession), <String>['asOfSeq', 'values']);

    // ③ session/attachment 请求改带完整引用(0.2.1-rc.3,strictObject):
    //   {sessionId, attachment:{attachmentId, mediaType, bytes, width,
    //   height, name?, originalDimensions?}};旧 attachmentId 字段删除。
    final attachment = sc['SessionAttachmentRequest'] as Map<String, dynamic>;
    expect(requiredOf(attachment), <String>['sessionId', 'attachment']);
    expect(attachment['additionalProperties'], isFalse);
    expect(propsOf(attachment).keys.toSet(), <String>{'sessionId', 'attachment'});
    final attachmentRef = propsOf(attachment)['attachment'] as Map<String, dynamic>;
    expect(requiredOf(attachmentRef),
        <String>['attachmentId', 'mediaType', 'bytes', 'width', 'height']);
    expect(propsOf(attachmentRef).keys.toSet(),
        containsAll(<String>['name', 'originalDimensions']));
    expect(requiredOf(propsOf(attachmentRef)['originalDimensions'] as Map<String, dynamic>),
        <String>['width', 'height']);
    // 响应值形状未变:{attachment, data}。
    expect(requiredOf(sc['SessionAttachmentValue'] as Map<String, dynamic>),
        <String>['attachment', 'data']);

    // ④ session/follow 增可选 activate(0.2.1-rc.3:不再隐式激活冷会话
    //   Agent;App 显式发 true 保持打开行为);快照帧仍必带
    //   header/cursor/records/hasMore/projections。
    final followRequest = sc['SessionFollowRequest'] as Map<String, dynamic>;
    expect(requiredOf(followRequest), <String>['address']);
    expect(propsOf(followRequest)['activate'], isA<Map<String, dynamic>>());
    expect((propsOf(followRequest)['activate'] as Map<String, dynamic>)['type'], 'boolean');
    final followFrames = (sc['SessionFollowFrame'] as Map<String, dynamic>)['anyOf'] as List;
    final snapshot = followFrames.cast<Map<String, dynamic>>().firstWhere(
        (v) => (propsOf(v)['type'] as Map<String, dynamic>)['const'] == 'snapshot');
    expect(requiredOf(snapshot),
        <String>['type', 'header', 'cursor', 'records', 'hasMore', 'projections']);

    // ⑤ session/page:throughSeq 转可选(必填只剩 address),结果更名
    //   SessionEventsPage 且增必填 cursor(App 归一只读 records/hasMore,
    //   cursor 是兼容性新增)。
    expect(requiredOf(sc['SessionPageRequest'] as Map<String, dynamic>), <String>['address']);
    expect(propsOf(sc['SessionPageRequest'] as Map<String, dynamic>).keys.toSet(),
        containsAll(<String>['throughSeq', 'beforeSeq', 'maxMessages']));
    final page = sc['SessionEventsPage'] as Map<String, dynamic>;
    expect(requiredOf(page), <String>['cursor', 'records', 'hasMore']);
    expect(
      requiredOf((propsOf(page)['records'] as Map<String, dynamic>)['items']
          as Map<String, dynamic>),
      <String>['type', 'event'],
    );
    expect(sc.containsKey('SessionPage'), isFalse);
    // 子代理 history 地址仍带 parentSessionId/mode(谱系保留在地址里)。
    final addressArms = (propsOf(sc['SessionPageRequest'] as Map<String, dynamic>)['address']
            as Map<String, dynamic>)['anyOf'] as List;
    final subagentAddress = addressArms.cast<Map<String, dynamic>>().firstWhere(
        (v) => (propsOf(v)['kind'] as Map<String, dynamic>)['const'] == 'subagent');
    expect(requiredOf(subagentAddress),
        <String>['kind', 'parentSessionId', 'childSessionId', 'mode']);

    // ⑥ agentTeam 投影(0.2.1-rc.2/rc.3):{enabled, tasks, failure?} ——
    //   members 整体移除(TeamStore 面板只剩任务板;enabled=false 视同
    //   缺席);任务增可选 ownerId/ownerName,status 并入 'deleted' 墓碑。
    final projectionValues = ((propsOf(perSession)['values'] as Map<String, dynamic>)['allOf']
            as List)
        .cast<Map<String, dynamic>>()[0]['properties'] as Map<String, dynamic>;
    final team = projectionValues['agentTeam'] as Map<String, dynamic>;
    expect(requiredOf(team), <String>['enabled', 'tasks']);
    expect(propsOf(team).keys.toSet(), <String>{'enabled', 'tasks', 'failure'});
    final task = propsOf(team)['tasks'] as Map<String, dynamic>;
    final taskItem = task['items'] as Map<String, dynamic>;
    expect(propsOf(taskItem).keys.toSet(),
        containsAll(<String>['ownerId', 'ownerName', 'ready', 'writeScopeWarnings']));
    expect(
      (propsOf(taskItem)['status'] as Map<String, dynamic>)['anyOf'] as List,
      isNotNull,
    );
    final taskStatuses = <String>{
      for (final a in (propsOf(taskItem)['status'] as Map<String, dynamic>)['anyOf'] as List)
        ((a as Map<String, dynamic>)['const']) as String,
    };
    expect(taskStatuses, <String>{'completed', 'pending', 'in_progress', 'deleted'});
    expect(requiredOf(taskItem), isNot(contains('ownerName')));
    // ⑦ subagentCatalog 条目:external/continuable 支增可选 name(代理名;
    //   0.2.2-alpha.3),one-shot/unknown 不带。
    final catalogItems = (projectionValues['subagentCatalog'] as Map<String, dynamic>)['items']
        as Map<String, dynamic>;
    final nameByMode = <String, bool>{
      for (final arm in (catalogItems['anyOf'] as List).cast<Map<String, dynamic>>())
        (propsOf(arm)['mode'] as Map<String, dynamic>)['const'] as String:
            propsOf(arm).containsKey('name'),
    };
    expect(nameByMode, <String, bool>{
      'one-shot': false,
      'external': true,
      'continuable': true,
      'unknown': false,
    });
    for (final arm in (catalogItems['anyOf'] as List).cast<Map<String, dynamic>>()) {
      expect(requiredOf(arm), isNot(contains('name')), reason: 'name 历史条目缺席');
    }
    // ⑧ session/list 行 origin 自单值放宽为三值:普通 fork 自 0.2.1-rc.3
    //   不再记 parentSession、不再当 subagent;App 判子代理只看
    //   origin=='subagent',自然正确(side/rewind 当普通会话显示)。
    final listItem = (propsOf(sc['SessionListValue'] as Map<String, dynamic>)['items']
        as Map<String, dynamic>)['items'] as Map<String, dynamic>;
    expect(
      {
        for (final a in (propsOf(listItem)['origin'] as Map<String, dynamic>)['anyOf'] as List)
          (a as Map<String, dynamic>)['const'],
      },
      <String>{'subagent', 'side', 'rewind'},
    );
    // ⑨ session/projections 读值面**未变**:kind 判别(sequenced|
    //   migration-required)+ asOfSeq + values。0.2.3-alpha.4 的 meta/error
    //   (停机单元报告)只是宿主侧 ProjectionSnapshot API 的字段,wire 载荷
    //   显式只拷 asOfSeq/values —— 快照实证,App 防御读 values 不受影响。
    final projectionRead = (sc['SessionProjectionsValue'] as Map<String, dynamic>)['anyOf'] as List;
    // 变体之一是「投影整体缺席」(无 properties 的空/值变体),判别键须空安全读。
    String? kindOf(Map<String, dynamic> v) =>
        ((v['properties'] as Map<String, dynamic>?)?['kind'] as Map<String, dynamic>?)?['const']
            as String?;
    expect(
      {
        for (final v in projectionRead.cast<Map<String, dynamic>>())
          if (kindOf(v) case final String c) c,
      },
      <String>{'sequenced', 'migration-required'},
    );
    final sequenced = projectionRead.cast<Map<String, dynamic>>().firstWhere(
        (v) => kindOf(v) == 'sequenced');
    expect(propsOf(sequenced).keys.toSet(), <String>{'kind', 'asOfSeq', 'values'});
    expect(requiredOf(sequenced), containsAll(<String>['kind', 'asOfSeq', 'values']));
  });

  test('0.3.0-rc.2 drift: messageFeedback results lose their cold-read error arm', () {
    // 0.2.3-alpha.3:messageFeedback/list|put|delete 改经「活跃会话」解析
    // (冷会话由宿主自行恢复);list 结果只剩 ok 分支(原 session-not-found
    // 业务错改为拒绝的调用 → App 未知码折叠为业务错误,可见失败 + 重试)。
    // value 形状未变:{items:[{messageId, rating, note?, version,
    // createdAt, updatedAt}]}。幂等读白名单保留 messageFeedback/list:
    // 瞬态重发不产生重复效果(会话恢复是幂等的 attach/resume)。
    final mf = (jsonDecode(File('tool/codegen/schemas/message-feedback.json').readAsStringSync())
            as Map<String, dynamic>)['schemas'] as Map<String, dynamic>;
    final list = mf['MessageFeedbackListResult'] as Map<String, dynamic>;
    expect(list['anyOf'], isNull, reason: '不再有 {ok:false, error} 分支');
    expect(requiredKeys(list), <String>['ok', 'value']);
    final value = schemaProps(list)['value'] as Map<String, dynamic>;
    expect(requiredKeys(value), <String>['items']);
    final item = schemaProps(value)['items'] as Map<String, dynamic>;
    expect(requiredKeys(item['items'] as Map<String, dynamic>),
        <String>['messageId', 'rating', 'version', 'createdAt', 'updatedAt']);
    expect(schemaProps(item['items'] as Map<String, dynamic>).keys.toSet(), contains('note'));
    // 请求面未变:三端点仍带 request{sessionId…}。
    for (final ep in <String>['messageFeedback/list', 'messageFeedback/put', 'messageFeedback/delete']) {
      expect(byName[ep]!.params, <String>['request'], reason: ep);
      expect(byName[ep]!.mode, 'unary', reason: ep);
    }
  });

  test('0.1.5-alpha.1 session-controller schema loosening stays tolerable', () {
    // sourceEventSeqs 与 surfaceOp 由精确类型松化为 JsonValue(类型层精化,
    // wire 行为未变);projections.values 新增可选 inbox 键(web 收件箱面板)。
    // 钉住:App 依赖的其余必填字段不受影响。
    final domain = jsonDecode(
            File('tool/codegen/schemas/api-session-controller.json').readAsStringSync())
        as Map<String, dynamic>;
    final schemas = domain['schemas'] as Map<String, dynamic>;
    // 0.3.0-rc.2:SessionPage 更名 SessionEventsPage(值面多必填 cursor,
    // 见 0.3.0 drift 块);records→events 归一不受影响。
    final event = ((schemas['SessionEventsPage'] as Map<String, dynamic>)['properties']
            as Map<String, dynamic>)['records'] as Map<String, dynamic>;
    expect(event, isNotNull);
    final follow = (schemas['SessionFollowRequest'] as Map<String, dynamic>);
    expect((follow['required'] as List).cast<String>(), ['address']);
  });
}
