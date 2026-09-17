// Conformance: App 的 alpha 端点翻译层 ↔ tool/codegen/schemas 导出的 typert
// 端点注册表(dsh 0.1.6-alpha.2,stage 1 export-schemas.mjs 从安装版 dsh 的
// lib/typert.host.js 运行时贡献导出)。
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
import 'package:singleman/wire/generated/wire_generated.dart';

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

  test('registry pin: exported from the installed dsh (bump on upgrade)', () {
    expect(manifest['dshVersion'] as String, '0.1.6-alpha.2');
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
    // terminal/follow(web 终端面板后端,新包 dsh-api-terminal-controller);
    // 0.1.6-alpha.2 新增 terminal/retain(终端保留流,帧 type:'retained')。
    expect(streams, [
      'session/control',
      'session/follow',
      'terminal/follow',
      'terminal/retain',
      'workspace/follow',
      'workspaceFiles/changes',
    ]);
  });

  test('translation table: every mapped target is a registered endpoint', () {
    // llmModels/workspaceList 在 alpha 已退役且无翻译(调用面不存在);
    // 其余旧点命名方法的翻译目标必须在册且为 unary。
    const retired = <String>{
      RpcMethods.llmModels,
      RpcMethods.workspaceList,
    };
    for (final method in kAllRpcMethods) {
      if (retired.contains(method)) continue;
      final target = alphaWireMethod(method);
      final entry = byName[target];
      expect(entry, isNotNull, reason: '$method -> $target not in registry');
      expect(entry!.mode, 'unary', reason: '$method -> $target must be unary');
    }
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

  test('subagents/prompt delivery is required (0.1.3-alpha.2 wire)', () {
    final domain = jsonDecode(
            File('tool/codegen/schemas/subagent.json').readAsStringSync())
        as Map<String, dynamic>;
    final req = (domain['schemas'] as Map<String, dynamic>)['SubagentPromptRequest']
        as Map<String, dynamic>;
    expect((req['required'] as List).cast<String>(),
        containsAll(<String>['requestId', 'mode', 'delivery', 'content']));
    final delivery =
        (req['properties'] as Map<String, dynamic>)['delivery'] as Map<String, dynamic>;
    expect(
      (delivery['anyOf'] as List)
          .cast<Map<String, dynamic>>()
          .map((b) => b['const'])
          .toList(),
      <String>['queue', 'steer'],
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
      'workspaceFiles/changes': ('stream', <String>['workspaceFileScopeId']),
      'workspaceFiles/list': ('unary', <String>['workspaceFileScopeId', 'path']),
      'workspaceFiles/read':
          ('unary', <String>['workspaceFileScopeId', 'path', 'range']),
      'workspaceFiles/readBytes':
          ('unary', <String>['workspaceFileScopeId', 'path', 'range']),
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
    // 新增 3 端点:sessionFeedback/record(新包 dsh-command-feedback,会话级
    // 文本反馈;与 messageFeedback 逐条点评不同面)+ workspaceFiles
    // readAll/readRelated(web 文件面板整读/关联读)。App 均无调用方。
    final additions = <String, (String, List<String>)>{
      'sessionFeedback/record': ('unary', <String>['request']),
      'workspaceFiles/readAll':
          ('unary', <String>['workspaceFileScopeId', 'path']),
      'workspaceFiles/readRelated':
          ('unary', <String>['workspaceFileScopeId', 'path', 'relativePath']),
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
    // ① session/openWorkspacePath 增可选 action:'reveal'(文件管理器中显示);
    //   required 仍只有 path → App 现行 {path} 信封继续合法。
    // ② projections.values 增可选 subagentCatalog(子代理目录投影)——
    //   values 值对象无 required 键,App 透传 Map、UI 只读已知键。
    // ③ llm/discoverModels 模型项增可选 error;messageFeedback 条目增可选
    //   category(七值枚举)—— 均为响应侧可选字段,解析层宽松忽略。
    final domain = jsonDecode(
            File('tool/codegen/schemas/api-session-controller.json').readAsStringSync())
        as Map<String, dynamic>;
    final schemas = domain['schemas'] as Map<String, dynamic>;
    final open = schemas['SessionOpenWorkspacePathRequest'] as Map<String, dynamic>;
    expect((open['required'] as List).cast<String>(), ['path']);
    expect(
      ((open['properties'] as Map<String, dynamic>)['action']
          as Map<String, dynamic>)['const'],
      'reveal',
    );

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
    // 新增 14 端点:agentTeams/*(experimental 包正式进 typert 注册表;
    // wire 参数名 agentId,App 团队面板已手写翻译)、officeToPdf/*(office
    // 转 PDF)、pluginManager/*(插件安装管理八件)、terminal/retain(终端保留
    // pluginManager/setPluginEnabled etc 八件)、terminal/retain(终端保留
    // 流,帧 type:'retained')。App 均无调用方,只钉在册。
    final additions = <String, (String, List<String>)>{
      'agentTeams/createTask': ('unary', <String>['agentId', 'request']),
      'agentTeams/updateTask': ('unary', <String>['agentId', 'request']),
      'agentTeams/view': ('unary', <String>['agentId']),
      'officeToPdf/generation': ('unary', <String>[]),
      'officeToPdf/render':
          ('unary', <String>['workspaceFileScopeId', 'path', 'priority']),
      'pluginManager/cancelInstall': ('unary', <String>['requestId']),
      'pluginManager/inspect': ('unary', <String>['spec']),
      'pluginManager/installBundle': ('unary', <String>['spec', 'options']),
      'pluginManager/listBundles': ('unary', <String>[]),
      'pluginManager/listPlugins': ('unary', <String>[]),
      'pluginManager/removeBundle': ('unary', <String>['name']),
      'pluginManager/setBundleEnabled': ('unary', <String>['name', 'enabled']),
      'pluginManager/setPluginEnabled': ('unary', <String>['id', 'enabled']),
      'terminal/retain': ('stream', <String>['sessionId', 'id']),
    };
    for (final e in additions.entries) {
      final entry = byName[e.key];
      expect(entry, isNotNull, reason: '${e.key} expected in registry');
      expect(entry!.mode, e.value.$1, reason: e.key);
      expect(entry.params, e.value.$2, reason: '${e.key} wire params drifted');
    }
  });

  test('0.1.6-alpha.2 breaking drift: queue control frames retired, inbox projection', () {
    // SessionControlFrame baseline 的 value 不再含 queues,anyOf 也删掉了
    // type:'queue' 变体 —— pending 输入改走持久 inbox 投影
    // ({'next-turn': [...], 'next-step': [...]})。App 在 connection 合成层
    // 把 inbox 投影映射回旧 MuxFrameSessionQueue(next-turn=queued、
    // next-step=steering),下游 store/UI 零改动。本测试钉死新形状。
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
    expect(valueProps.containsKey('jobs'), isTrue);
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
    // 新增 12 端点:terminal/* 九件(web 终端面板后端,新包
    // dsh-api-terminal-controller,含 terminal/follow 流)+
    // permissionPresets/catalog(新包 dsh-permission-presets,权限预设目录;
    // App 现行 permission 预设走 commands/execute 装饰命令,未动)+
    // workspace/unarchiveSession(归档逆操作)。App 均无调用方,只钉在册。
    final additions = <String, (String, List<String>)>{
      'permissionPresets/catalog': ('unary', <String>[]),
      'terminal/close': ('unary', <String>['agentId', 'id']),
      'terminal/create': ('unary', <String>['agentId', 'request']),
      'terminal/environment': ('unary', <String>['agentId']),
      'terminal/follow': ('stream', <String>['agentId', 'id', 'attachmentId']),
      'terminal/list': ('unary', <String>['sessionId']),
      'terminal/rename': ('unary', <String>['agentId', 'id', 'title']),
      'terminal/resize':
          ('unary', <String>['agentId', 'id', 'attachmentId', 'cols', 'rows']),
      'terminal/shells': ('unary', <String>['agentId']),
      'terminal/write': ('unary', <String>['agentId', 'id', 'attachmentId', 'data']),
      'workspace/unarchiveSession': ('unary', <String>['request']),
    };
    for (final e in additions.entries) {
      final entry = byName[e.key];
      expect(entry, isNotNull, reason: '${e.key} expected in registry');
      expect(entry!.mode, e.value.$1, reason: e.key);
      expect(entry.params, e.value.$2, reason: '${e.key} wire params drifted');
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
    final event = ((schemas['SessionPage'] as Map<String, dynamic>)['properties']
        as Map<String, dynamic>)['records'] as Map<String, dynamic>;
    expect(event, isNotNull);
    final follow = (schemas['SessionFollowRequest'] as Map<String, dynamic>);
    expect((follow['required'] as List).cast<String>(), ['address']);
  });
}
