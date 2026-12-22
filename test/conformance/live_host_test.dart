// Conformance test: live dsh host(地址取环境变量 DSH_LIVE_BASE,缺省
// http://127.0.0.1:3080;桌面 App 重启后端口漂移)。验证 alpha 传输适配的
// 活体契约:cookie 铸造链路 → models/catalog 探测(dsh 0.2.3-alpha.3 前为
// session/modelCatalog)→
// session/list → remote.mux 单流($events ready + session/follow 快照 +
// workspace/follow 基线)→ 未知端点 404 载波纪律。
// 活体不可达时自动 skip(CI 只跑 fixture)。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/host_auth.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/workspace_store.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

final base =
    Platform.environment['DSH_LIVE_BASE'] ?? 'http://127.0.0.1:3080';

Future<void> main() async {
  // NOTE: no TestWidgetsFlutterBinding here — it stubs HttpClient with a fake
  // that returns 400 for every request. These are pure-IO contract tests.
  // 探测先于注册:插件缺席(无 auth-url)或主机不在 → 全组 skip。
  var hostUp = true;
  final probeAuth = HostAuth(baseUri: Uri.parse(base));
  try {
    await probeAuth.ensure().timeout(const Duration(seconds: 5));
  } on Object {
    hostUp = false;
  }
  probeAuth.dispose();
  final skip =
      hostUp ? false : 'no live dsh host on ' + base + ' (or dsh-mobile plugin absent)';

  test('cookie mint: /pair/api/auth-url + GET /?token= → dsh-auth cookie', () async {
    final auth = HostAuth(baseUri: Uri.parse(base));
    addTearDown(auth.dispose);
    await auth.ensure().timeout(const Duration(seconds: 5));
    expect(auth.hasCookie, isTrue);
    expect(auth.headers()['Cookie'], contains('dsh-auth-'));
  }, skip: skip);

  test('models/catalog probe round trip (host.describe 的 alpha 归宿;0.2.3-alpha.3 起 models 命名空间)', () async {
    final auth = HostAuth(baseUri: Uri.parse(base));
    addTearDown(auth.dispose);
    final api = ApiClient(baseUri: Uri.parse(base), hostAuth: auth);
    final value = await api.call(
      RpcMethods.hostDescribe,
      <String, dynamic>{},
      parse: SessionModelsValue.fromJson,
      timeout: const Duration(seconds: 10),
    );
    expect(value.current.provider, isNotEmpty);
    expect(value.current.model, isNotEmpty);
  }, skip: skip);

  test('session/list via translation layer (dot→slash + args wrap)', () async {
    final auth = HostAuth(baseUri: Uri.parse(base));
    addTearDown(auth.dispose);
    final api = ApiClient(baseUri: Uri.parse(base), hostAuth: auth);
    final value = await api.call(
      RpcMethods.sessionList,
      <String, dynamic>{},
      parse: SessionListValue.fromJson,
      timeout: const Duration(seconds: 10),
    );
    expect(value.items, isA<List<SessionSummary>>());
    for (final item in value.items) {
      expect(item.sessionId, isNotEmpty);
      expect(item.running, isA<bool>());
    }
  }, skip: skip);

  test(r'remote.mux handshake: $events ready → snapshot describe shape', () async {
    final uri = Uri.parse(base);
    final hostAuth = HostAuth(baseUri: uri);
    addTearDown(hostAuth.dispose);
    final connection = ConnectionController(
      baseUri: uri,
      hostAuth: hostAuth,
      initialBackoff: const Duration(milliseconds: 300),
      maxBackoff: const Duration(seconds: 3),
    );
    addTearDown(connection.dispose);
    connection.start();
    final ready = await connection.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 10));
    expect(ready.describe?.home, isNotEmpty);
    expect(connection.eventClientId, isNotEmpty);
  }, skip: skip);

  test('session/follow snapshot opens (首页窗口 + cursor)', () async {
    final uri = Uri.parse(base);
    final hostAuth = HostAuth(baseUri: uri);
    addTearDown(hostAuth.dispose);
    final api = ApiClient(baseUri: uri, hostAuth: hostAuth);
    final connection = ConnectionController(
      baseUri: uri,
      hostAuth: hostAuth,
      initialBackoff: const Duration(milliseconds: 300),
      maxBackoff: const Duration(seconds: 3),
    );
    final store = SessionStore(api: api, connection: connection);
    addTearDown(connection.dispose);
    connection.start();
    store.start();
    await connection.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 10));
    await store.refresh();
    final sessions = store.currentSummaries;
    expect(sessions, isNotEmpty,
        reason: '活体主机应至少有一个会话(手动开一个再跑)');
    // 子会话必须用 durable parent address 寻址(否则 agent-busy),普通
    // session/follow 只认非 subagent 会话 —— 目录顺序随宿主状态变化,
    // 不能假定首行可用。
    final ordinary = sessions
        .where((s) => s.origin != 'subagent')
        .map((s) => s.sessionId)
        .toList();
    expect(ordinary, isNotEmpty,
        reason: '活体主机应至少有一个非 subagent 会话');
    final target = ordinary.first;
    await store.loadHistory(target).timeout(const Duration(seconds: 20));
    final log = store.logFor(target);
    expect(log.events, isNotEmpty);
    expect(log.cursor, greaterThan(0));
  }, skip: skip);

  test('workspace/follow baseline lands (workspace.list 的 alpha 归宿)', () async {
    final uri = Uri.parse(base);
    final hostAuth = HostAuth(baseUri: uri);
    addTearDown(hostAuth.dispose);
    final api = ApiClient(baseUri: uri, hostAuth: hostAuth);
    final connection = ConnectionController(
      baseUri: uri,
      hostAuth: hostAuth,
      initialBackoff: const Duration(milliseconds: 300),
      maxBackoff: const Duration(seconds: 3),
    );
    final store = WorkspaceStore(api: api, connection: connection);
    addTearDown(connection.dispose);
    connection.start();
    store.start();
    final wss = await store.workspaces.first.timeout(const Duration(seconds: 10));
    expect(wss, isA<List<WorkspaceView>>());
  }, skip: skip);

  test('commands/execute accepts submittedAttachments (0.1.3-alpha.2 rename)', () async {
    // 0.1.3-alpha.2 把该端点的必填参数 images 改名为 submittedAttachments
    // (项也变为 {type:'image'|'file'} 判别联合)。未知命令在参数描述符校验
    // **之后**由处理器返回 undefined(ok:true 无 value),不写任何日志 ——
    // 因此这条探针既能真实校验参数面,又零副作用。
    //
    // 候选遍历(0.1.5-rc.1 活体实锤):描述符校验先于会话处理器 ——
    // gateway/arguments-invalid(App 侧未知码折叠为 bad-request,原文保留在
    // message)= 真契约漂移,必须 fail loud;会话级业务错(首行常被 web 端
    // 持有的写句柄占用 → resume failed/SessionAlreadyOwned;另有 preset 缺
    // 席/not-found 等)只说明**该候选**当前不可执行,换下一个。目录顺序随宿
    // 主状态变化,不能假定首行可执行;全部候选都不可执行 → skip(环境不具
    // 备,非契约漂移)。
    final auth = HostAuth(baseUri: Uri.parse(base));
    addTearDown(auth.dispose);
    final api = ApiClient(baseUri: Uri.parse(base), hostAuth: auth);
    final sessions = await api.call(
      RpcMethods.sessionList,
      <String, dynamic>{},
      parse: SessionListValue.fromJson,
      timeout: const Duration(seconds: 10),
    );
    // subagent 会话必须用 durable parent address 投递(否则 agent-busy),
    // 这里只挑普通会话寻址。
    final ordinary = sessions.items
        .where((s) => s.origin != 'subagent')
        .map((s) => s.sessionId)
        .toList();
    if (ordinary.isEmpty) {
      markTestSkipped('no ordinary session on the live host');
      return;
    }
    var accepted = false;
    String? descriptorDrift;
    for (final agentId in ordinary.take(10)) {
      try {
        await api.callValue<void>(
          'commands/execute',
          <String, dynamic>{
            'args': <String, dynamic>{
              'agentId': agentId,
              'line': '/__conformance_noop__',
              'submittedAttachments': <dynamic>[],
            },
          },
          parse: (dynamic _) {},
          timeout: const Duration(seconds: 10),
        );
        accepted = true;
        break;
      } on RpcBusinessError catch (e) {
        final message = '${e.error.toJson()['message'] ?? ''}';
        if (message.contains('arguments-invalid') || message.contains('descriptor')) {
          descriptorDrift = message;
          break;
        }
      }
    }
    if (descriptorDrift != null) {
      fail('commands/execute args descriptor drifted: $descriptorDrift');
    }
    if (!accepted) {
      markTestSkipped(
          'no executable ordinary session (all candidates failed at session level, not descriptor)');
    }
  }, skip: skip);

  test('unknown endpoint fails loud at the HTTP carrier (404, no envelope)', () async {
    // Unknown methods never reach envelope parsing: the gateway 404s the route
    // itself(先过 cookie 鉴权门,无 cookie 时是 401 —— 这里带 cookie 验证
    // 路由层 404)。The client must surface this as a carrier error, never
    // parse it.
    final auth = HostAuth(baseUri: Uri.parse(base));
    addTearDown(auth.dispose);
    await auth.ensure().timeout(const Duration(seconds: 5));
    final client = createDirectHttpClient();
    try {
      final req = await client.postUrl(Uri.parse(base + '/api/no/such/method'));
      req.headers.contentType = ContentType.json;
      req.headers.set(HttpHeaders.cookieHeader, auth.headers()['Cookie']!);
      req.write(jsonEncode({
        'type': 'client-request',
        'rpcId': 'conformance-unknown',
        'method': 'no/such/method',
        'payload': {'args': <String, dynamic>{}},
      }));
      final res = await req.close();
      await res.drain<void>();
      expect(res.statusCode, 404);
    } finally {
      client.close();
    }
  }, skip: skip);
}
