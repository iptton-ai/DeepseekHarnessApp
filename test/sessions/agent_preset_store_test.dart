// AgentPresetStore 域测试:agentPreset.list|select 包格式、目录缓存、
// 代际翻转与 remote-event(agent-preset/selected)失效。
// 模式:自建最小假主机(describe + agent-presets/* + 双 WS 下行),
// 同 command_store_test,不 import 共享 helper。
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/alpha_mux_server.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/sessions/agent_preset_store.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

/// 最小假主机:describe + agentPreset.list|select(点命名路由,同真主机)+ 双 WS。
class _FakeHost with AlphaMuxServer {
  _FakeHost._(this._server);
  final HttpServer _server;

  List<Map<String, dynamic>> presets = <Map<String, dynamic>>[
    // 0.1.7-rc.2 活体形状:条目仅 id/order/isDefault(无 trust/name/
    // description;快照 AgentPresetRoster required 仅 id/isDefault)。
    _preset('standard', isDefault: true),
    _preset('ptc'),
    _preset('minimal'),
    // 0.1.7 optional 键可显式为 null(归一层须摘键,防模型 null-cast)。
    <String, dynamic>{'id': 'my-agent', 'isDefault': false, 'name': null},
  ];
  Map<String, dynamic>? lastSelectPayload;
  int listRequests = 0;

  /// true = 回 0.1.6 形状(带 authorable 顶层键);false = 0.1.7 只回
  /// {presets}(trust/authorable 退役,快照 AgentPresetRoster)。
  bool legacyShape = false;

  Uri get baseUri => Uri.parse('http://127.0.0.1:' + _server.port.toString());

  /// 推一条 host/remote-event 帧(host 流;server-request 信封)。
  void pushRemoteEvent(String event, [List<dynamic> args = const []]) {
    pushEmit(event, args);
  }

  static Map<String, dynamic> _preset(String id,
      {String? name, bool isDefault = false}) {
    // 0.1.7 宿主条目不发 trust(快照 required 仅 id/isDefault)。
    return <String, dynamic>{
      'id': id,
      'isDefault': isDefault,
      if (name != null) 'name': name,
    };
  }

  static Future<_FakeHost> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final host = _FakeHost._(server);
    server.listen((req) => host._handle(req));
    return host;
  }

  Future<void> _handle(HttpRequest req) async {
    final path = req.uri.path;
    if (req.method == 'POST' && path == '/api/models/catalog') {
      await handleProbe(req);
      return;
    }
    if (req.method == 'POST' && path == '/api/agentPresets/list') {
      listRequests += 1;
      final envelope = await _readJson(req);
      // 0.1.7 宿主 roster = {presets} 只此一键(快照 AgentPresetRoster;
      // trust/authorable/hasDocument 均归一层补形)。legacyShape 模拟
      // 0.1.6 宿主(带 authorable)。
      await _respond(req, {
        'type': 'server-response',
        'rpcId': envelope['rpcId'],
        'result': {
          'ok': true,
          'value': <String, dynamic>{
            'presets': presets,
            if (legacyShape) 'authorable': true,
          },
        },
      });
      return;
    }
    if (req.method == 'POST' && path == '/api/agentPresets/select') {
      final envelope = await _readJson(req);
      lastSelectPayload =
          ((envelope['payload'] as Map<String, dynamic>)['args'] as Map<String, dynamic>)
              .cast<String, dynamic>();
      // alpha 宿主回裸 string(选中的 preset id;归一层包 {agentPreset})。
      await _respond(req, {
        'type': 'server-response',
        'rpcId': envelope['rpcId'],
        'result': {
          'ok': true,
          'value': 'minimal',
        },
      });
      return;
    }
    if (path == '/api/remote.mux') {
      await handleRemoteMux(req);
      return;
    }
    req.response.statusCode = 404;
    await req.response.close();
  }

  Future<Map<String, dynamic>> _readJson(HttpRequest req) async {
    final body = await utf8.decoder.bind(req).join();
    return jsonDecode(body) as Map<String, dynamic>;
  }

  Future<void> _respond(HttpRequest req, Map<String, dynamic> body) async {
    req.response.statusCode = 200;
    req.response.headers.contentType = ContentType.json;
    req.response.write(jsonEncode(body));
    await req.response.close();
  }

  Future<void> stop() async {
    await closeMux();
    await _server.close(force: true);
  }
}

void main() {
  group('AgentPresetStore 域', () {
    late _FakeHost host;
    late ConnectionController controller;
    late ApiClient api;
    late AgentPresetStore store;

    setUp(() async {
      host = await _FakeHost.start();
      controller = ConnectionController(
        baseUri: host.baseUri,
        initialBackoff: const Duration(milliseconds: 30),
        maxBackoff: const Duration(milliseconds: 150),
        probeTimeout: const Duration(milliseconds: 400),
      );
      api = ApiClient(
        baseUri: host.baseUri,
        defaultTimeout: const Duration(milliseconds: 300),
      );
      store = AgentPresetStore(api: api);
      controller.start();
      await controller.snapshots
          .firstWhere((s) => s.phase == ConnectionPhase.ready)
          .timeout(const Duration(seconds: 3));
    });

    tearDown(() async {
      await controller.dispose();
      api.dispose();
      await host.stop();
    });

    test('list:0.1.7 裸 roster 归一(trust 推导/authorable·hasDocument 补 false/null 键摘除)', () async {
      final value = await store.list();
      expect(value.presets, hasLength(4));
      expect(value.presets[0].id, 'standard');
      expect(value.presets[0].isDefault, isTrue);
      // trust 宿主不发:内置 id 补 'system'(2026-10-01 用户实报
      // 「预设目录加载失败: type 'Null' is not a subtype of 'Object'」
      // —— 条目 trust 裸 Object 收 null 即炸,归一层推导补形)。
      expect(value.presets[0].trust, 'system');
      // ptc(0.1.2-alpha 起 code 改名)也命中内置;0.1.7 无 name,
      // 显示名全靠本地文案兜底。
      expect(value.presets[1].trust, 'system');
      expect(presetDisplayName('ptc', trust: value.presets[1].trust,
          name: value.presets[1].name), 'PTC 模式');
      expect(value.presets[2].trust, 'system');
      // 非内置 id → 'user';显式 null 的 name 键摘除(模型 containsKey
      // 守卫后 as String,null 值照炸)。
      expect(value.presets[3].trust, 'user');
      expect(value.presets[3].name, isNull);
      expect(value.presets[3].isDefault, isFalse);
      expect(value.authorable, isFalse);
      expect(value.hasDocument, isFalse);
      expect(store.listCalls, 1);
    });

    test('list:0.1.6 形状直通(条目带 trust、顶层 authorable)', () async {
      host.presets = <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'standard',
          'trust': 'system',
          'isDefault': true,
          'name': '标准模式',
        },
        <String, dynamic>{
          'id': 'my-agent',
          'trust': 'user',
          'isDefault': false,
        },
      ];
      host.legacyShape = true;
      addTearDown(() => host.legacyShape = false);
      final value = await store.list(force: true);
      expect(value.presets[0].trust, 'system');
      expect(value.presets[1].trust, 'user');
      expect(value.authorable, isTrue);
      // hasDocument 宿主不回(App 无消费方),归一层用 authorable 补形。
      expect(value.hasDocument, isTrue);
    });

    test('缓存:同代际第二次 list 不再发 HTTP;force 绕过', () async {
      await store.list();
      await store.list();
      expect(host.listRequests, 1);
      await store.list(force: true);
      expect(host.listRequests, 2);
    });

    test(r'select:载荷 {agentId, agentPreset}(alpha wire),值回流', () async {
      final value = await store.select('session-s1', 'minimal');
      expect(value.agentPreset, 'minimal');
      expect(host.lastSelectPayload, <String, dynamic>{
        'agentId': 'session-s1',
        'agentPreset': 'minimal',
      });
    });

    // 防回归:wire 方法名是 RpcMethodMap 的点命名(agentPreset.*)。
    // 斜杠名真主机 404 —— 曾因此「预设目录加载失败」而假主机镜像了同一
    // 错误路径照样全绿(2026-08-17 用户实报),此处钉死真实路由形状。
    test('wire 方法名点命名;斜杠路由必载波 404', () async {
      expect(RpcMethods.agentPresetList, 'agentPreset.list');
      expect(RpcMethods.agentPresetSelect, 'agentPreset.select');
      await expectLater(
        api.call('agent-presets/list', <String, dynamic>{},
            parse: AgentPresetListValue.fromJson),
        throwsA(isA<CarrierError>()),
      );
    });

    test('缓存进程级常驻:remote-event / 代际翻转均不再失效(2026-10-02)', () async {
      await store.list();
      expect(host.listRequests, 1);
      // agent-preset/selected 只是会话切了预设,目录不变;旧语义曾在此
      // 丢弃缓存 —— 现在进程内常驻,仅 App 重启(重建 store)后重拉。
      host.pushRemoteEvent(
          'agent-preset/selected', <dynamic>['session-s1', 'minimal']);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await store.list();
      expect(host.listRequests, 1, reason: 'remote-event 不应触发重拉');
      // 重连(代际翻转)同样不清缓存。
      await controller.dispose();
      controller = ConnectionController(
        baseUri: host.baseUri,
        initialBackoff: const Duration(milliseconds: 30),
        maxBackoff: const Duration(milliseconds: 150),
        probeTimeout: const Duration(milliseconds: 400),
      );
      controller.start();
      await controller.snapshots
          .firstWhere((s) => s.phase == ConnectionPhase.ready)
          .timeout(const Duration(seconds: 3));
      await store.list();
      expect(host.listRequests, 1, reason: '重连代际翻转不应触发重拉');
    });
  });

  // 切换拒绝的文案映射(纯函数;2026-08-21 用户实报「切换创造模式出错了
  // agentpresetinvalid」—— raw RpcBusinessError 字符串化成
  // Instance of 'RpcErrorAgentPresetInvalid',且 agent-preset-invalid 的
  // 根因在 host 侧需要透传给用户)。
  group('agentPreset 错误文案映射', () {
    const mountReason =
        'failed to apply loader entry tool-cordis (@deepseek-ai/dsh-tool-cordis): '
        'Host Cordis inspect provider "Service" is already registered '
        '(/config/agent-presets/cordis/agent.cordis.yml)';

    test('code 提取:业务错误取 code,非业务返回 null', () {
      final business = RpcBusinessError(RpcErrorAgentPresetInvalid(
        message: 'agent-presets: preset "cordis" failed to mount',
        details: const <String, dynamic>{'agentPreset': 'cordis', 'reason': mountReason},
      ));
      expect(agentPresetErrorCode(business), 'agent-preset-invalid');
      expect(agentPresetErrorCode(const CarrierError('http 500')), isNull);
      expect(agentPresetErrorCode(StateError('x')), isNull);
    });

    test('detail 提取:details.reason 优先于 message', () {
      final business = RpcBusinessError(RpcErrorAgentPresetInvalid(
        message: 'mount failed',
        details: const <String, dynamic>{'agentPreset': 'cordis', 'reason': mountReason},
      ));
      expect(agentPresetErrorDetail(business), mountReason);
      final noReason = RpcBusinessError(RpcErrorAgentPresetLocked(
        message: 'session has already started',
        details: const <String, dynamic>{'sessionId': 's1', 'agentPreset': 'cordis'},
      ));
      expect(agentPresetErrorDetail(noReason), 'session has already started');
      expect(agentPresetErrorDetail(const CarrierError('socket')), isNull);
    });

    test('invalid + already registered → 新旧代冲突提示 + 根因透传', () {
      final text = agentPresetErrorMessage('agent-preset-invalid',
          serverMessage: mountReason);
      expect(text, contains('该模式在主机上加载失败'));
      expect(text, contains('组合文件在主机运行期间变更过'));
      expect(text, contains('重启 dsh 主机'));
      expect(text, contains('is already registered'));
    });

    test('invalid + 普通根因 → 只拼根因,不出现互斥提示', () {
      final text = agentPresetErrorMessage('agent-preset-invalid',
          serverMessage: 'composition file is unreadable');
      expect(text, contains('composition file is unreadable'));
      expect(text, isNot(contains('进程级互斥')));
    });

    test('其余已知码/未知码/空码的文案', () {
      expect(
        agentPresetErrorMessage('agent-preset-locked'),
        contains('工作模式已固定'),
      );
      expect(
        agentPresetErrorMessage('agent-preset-not-found'),
        contains('不存在'),
      );
      expect(agentPresetErrorMessage(null), '切换失败');
      expect(agentPresetErrorMessage('whatever'), '切换失败(whatever)');
    });
  });
}
