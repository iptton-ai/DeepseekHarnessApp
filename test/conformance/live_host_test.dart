// Conformance test: live dsh host at http://127.0.0.1:3080(dsh 0.1.2-alpha 形态)。
// 验证 alpha 传输适配的活体契约:cookie 铸造链路 → modelCatalog 探测 →
// session/list → remote.mux 单流($events ready + session/follow 快照 +
// workspace/follow 基线)→ 未知端点 404 载波纪律。
// 活体不可达时自动 skip(CI 只跑 fixture)。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/alpha_wire.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/host_auth.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/workspace_store.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

const base = 'http://127.0.0.1:3080';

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
  final skip = hostUp ? false : 'no live dsh host on 3080 (or dsh-mobile plugin absent)';

  test('cookie mint: /pair/api/auth-url + GET /?token= → dsh-auth cookie', () async {
    final auth = HostAuth(baseUri: Uri.parse(base));
    addTearDown(auth.dispose);
    await auth.ensure().timeout(const Duration(seconds: 5));
    expect(auth.hasCookie, isTrue);
    expect(auth.headers()['Cookie'], contains('dsh-auth-'));
  }, skip: skip);

  test('session/modelCatalog probe round trip (host.describe 的 alpha 归宿)', () async {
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
    final target = sessions.first.sessionId;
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
