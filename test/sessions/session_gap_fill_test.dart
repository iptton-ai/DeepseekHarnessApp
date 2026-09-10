// 事件日志缺口回填测试(冷启动缓存 + 热重连两触发面):
// - 缓存尾巴与 follow 快照窗口之间的中段缺口 → 以窗口头为锚逐页补齐
// - 热重连(代际翻转)期间 >50 事件的存量缺口隐患 → 重开 follow 自动补
// - 空日志首页不触发回填(loadOlder 手动路径不受影响)
// - 回填页数上限:病态 hasMore 不失控
//
// 本文件用专用假主机(AlphaMuxServer mixin):session/page 按 maxMessages
// 真实开窗(FakeDshHost 的 page 是全量倾倒,测不了逐页循环)。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/sessions/session_store.dart';

import '../helpers/alpha_mux_server.dart';

Map<String, dynamic> _eventOf(int seq) => <String, dynamic>{
      'type': 'user/message',
      'seq': seq,
      'time': 1786723605000 + seq,
      'data': <String, dynamic>{'n': seq},
    };

/// 开窗假主机:follow 快照 + session/page 都按 maxMessages 截尾
/// (缺省窗口 50,镜像真实宿主;FakeDshHost 的无参快照/page 是全量
/// 倾倒,测不了逐页循环与缺省窗口下的缺口)。
class _WindowedHost with AlphaMuxServer {
  _WindowedHost._(this._server);

  final HttpServer _server;
  final sessions = <String, List<Map<String, dynamic>>>{};
  final summaries = <Map<String, dynamic>>[];
  final pageRequests = <Map<String, dynamic>>[];

  /// 病态模式:page 永远回 3 条且 hasMore=true(测页数上限)。
  bool pathologicalPage = false;

  @override
  int? get followSnapshotDefaultWindow => 50;

  static Future<_WindowedHost> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final host = _WindowedHost._(server);
    server.listen((req) => host._handle(req));
    return host;
  }

  Uri get baseUri => Uri.parse('http://127.0.0.1:${_server.port}');

  @override
  List<Map<String, dynamic>> sessionEventsOf(String sessionId) =>
      sessions[sessionId] ?? const <Map<String, dynamic>>[];

  Future<void> stop() => _server.close(force: true);

  void unplugMux() {
    for (final ws in muxSockets.toList()) {
      ws.close(1001, 'unplugged');
    }
  }

  Future<void> _handle(HttpRequest req) async {
    final path = req.uri.path;
    if (await handleAlphaCommon(req)) return;
    if (req.method == 'POST' && path == '/api/session/modelCatalog') {
      await handleProbe(req);
      return;
    }
    final body = await utf8.decoder.bind(req).join();
    final envelope = jsonDecode(body) as Map<String, dynamic>;
    final rpcId = envelope['rpcId'] as String;
    final args = (envelope['payload'] as Map<String, dynamic>)['args']
        as Map<String, dynamic>? ??
        const <String, dynamic>{};
    final request = args['request'] as Map<String, dynamic>? ?? args;
    switch (path) {
      case '/api/session/list':
        await _ok(req, rpcId, {'items': summaries});
      case '/api/session/page':
        final address = request['address'] as Map<String, dynamic>;
        final sessionId = address['sessionId'] as String;
        final beforeSeq = request['beforeSeq'] as int?;
        final maxMessages = ((request['maxMessages'] as num?)?.toInt()) ?? 50;
        pageRequests.add(<String, dynamic>{
          'beforeSeq': beforeSeq,
          'maxMessages': maxMessages,
        });
        if (pathologicalPage) {
          final base = (beforeSeq ?? 1000) - 1;
          await _ok(req, rpcId, {
            'records': [
              for (var i = 0; i < 3; i++)
                <String, dynamic>{'type': 'event', 'event': _eventOf(base - i)},
            ],
            'hasMore': true,
            'projections': null,
          });
          return;
        }
        final all = sessionEventsOf(sessionId)
            .where((e) => beforeSeq == null || (e['seq'] as int) < beforeSeq)
            .toList(growable: false);
        final window = all.length > maxMessages
            ? all.sublist(all.length - maxMessages)
            : all;
        await _ok(req, rpcId, {
          'records': [
            for (final e in window)
              <String, dynamic>{'type': 'event', 'event': e},
          ],
          'hasMore': all.length > window.length,
          'projections': null,
        });
      default:
        req.response.statusCode = 404;
        await req.response.close();
    }
  }

  Future<void> _ok(HttpRequest req, String rpcId, Map<String, dynamic>? value) async {
    req.response.statusCode = 200;
    req.response.headers.contentType = ContentType.json;
    req.response.write(jsonEncode({
      'type': 'server-response',
      'rpcId': rpcId,
      'result': {
        'ok': true,
        if (value != null) 'value': value,
      },
    }));
    await req.response.close();
  }
}

/// 一段可水合的 sessions 截面(带指定事件尾巴)。
Map<String, dynamic> _cachedSection(String sessionId, List<int> seqs) =>
    <String, dynamic>{
      'summaries': <Map<String, dynamic>>[
        <String, dynamic>{
          'sessionId': sessionId,
          'updatedAt': 1786723600000,
          'running': false,
          'blank': false,
          'cwd': '/tmp/$sessionId',
        },
      ],
      'projectionValues': <String, dynamic>{},
      'projectionSeqs': <String, dynamic>{},
      'logs': <Map<String, dynamic>>[
        <String, dynamic>{
          'sessionId': sessionId,
          'events': [for (final s in seqs) _eventOf(s)],
          'cursor': seqs.reduce((a, b) => a > b ? a : b) + 1,
          'hasOlder': false,
          'projectionWatermark': -1,
          'projections': <String, dynamic>{},
        },
      ],
    };

void main() {
  late _WindowedHost host;
  late ConnectionController controller;
  late ApiClient api;
  late SessionStore store;

  setUp(() async {
    host = await _WindowedHost.start();
    host.summaries.add(<String, dynamic>{
      'sessionId': 's',
      'updatedAt': 1786723600000,
      'running': false,
      'blank': false,
      'cwd': '/tmp/s',
    });
    controller = ConnectionController(
      baseUri: host.baseUri,
      initialBackoff: const Duration(milliseconds: 30),
      maxBackoff: const Duration(milliseconds: 150),
      probeTimeout: const Duration(milliseconds: 400),
    );
    api = ApiClient(baseUri: host.baseUri);
    store = SessionStore(api: api, connection: controller);
  });

  tearDown(() async {
    await store.dispose();
    await controller.dispose();
    api.dispose();
    await host.stop();
  });

  test('缓存尾巴 + follow 快照缺口 → 以窗口头为锚逐页回填衔接', () async {
    // 宿主日志 1..160;缓存尾巴只有 1..10;快照窗口(50)= 111..160
    // → 缺口 11..110:page(beforeSeq=111) 补 61..110,
    // page(beforeSeq=61) 补 11..60 → contains(11) 衔接,停。
    host.sessions['s'] = [for (var i = 1; i <= 160; i++) _eventOf(i)];
    expect(store.hydrateFromCache(_cachedSection('s', [1, 2, 3, 4, 5, 6, 7, 8, 9, 10])), isTrue);

    controller.start();
    store.start();
    await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));
    await store.loadHistory('s').timeout(const Duration(seconds: 5));

    expect(
      host.pageRequests.map((r) => r['beforeSeq']).toList(),
      [111, 61],
      reason: '回填锚点 = 上一页窗口头,逐页向前,衔接即停',
    );
    final seqs = store.logFor('s').events.map((e) => e.seq).toList();
    expect(seqs.length, 160);
    expect(seqs, List<int>.generate(160, (i) => i + 1), reason: '中段无洞');
  });

  test('热重连(代际翻转)期间 >50 事件 → 重开 follow 快照自动补中段', () async {
    // 第一段:装载 1..60(快照窗口 11..60 + loadOlder... 直接灌 60 条宿主)。
    host.sessions['s'] = [for (var i = 1; i <= 60; i++) _eventOf(i)];
    controller.start();
    store.start();
    await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));
    // 空日志首页:快照窗口=11..60,无既有尾巴 → 不触发回填,
    // 中段 1..10 靠 loadOlder 手动路径(此为既有语义,回归钉死)。
    await store.loadHistory('s').timeout(const Duration(seconds: 5));
    expect(host.pageRequests, isEmpty, reason: '空日志首页不得自动翻页');
    await store.loadOlder('s'); // 1..10
    expect(store.logFor('s').events.length, 60);

    // 断线窗口:宿主涨到 160(> 窗口 50)。
    host.sessions['s'] = [for (var i = 1; i <= 160; i++) _eventOf(i)];
    host.unplugMux();
    // 代际翻转 → _reopenFollows → 新快照 111..160,缺口 61..110 自动补。
    await store.logFor('s').eventStream
        .firstWhere((events) => events.length == 160)
        .timeout(const Duration(seconds: 5));

    final seqs = store.logFor('s').events.map((e) => e.seq).toList();
    expect(seqs, List<int>.generate(160, (i) => i + 1),
        reason: '重连后日志必须连续(存量缺口隐患修复)');
  });

  test('回填页数上限:病态 hasMore 不失控、不抛错', () async {
    host.sessions['s'] = [for (var i = 1; i <= 120; i++) _eventOf(i)];
    host.pathologicalPage = true;
    expect(store.hydrateFromCache(_cachedSection('s', [1])), isTrue);

    controller.start();
    store.start();
    await controller.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 3));
    await store.loadHistory('s').timeout(const Duration(seconds: 5));

    // 20 页 × 3 条后停;每页 beforeSeq 严格递减(有进展但不收敛)。
    expect(host.pageRequests.length, 20);
    final anchors = host.pageRequests.map((r) => r['beforeSeq'] as int).toList();
    for (var i = 1; i < anchors.length; i++) {
      expect(anchors[i], lessThan(anchors[i - 1]));
    }
  });
}
