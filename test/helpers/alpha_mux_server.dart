// 测试共享:最小 alpha 形态 remote.mux 服务 mixin(dsh 0.1.2-alpha 路由)。
// 各测试文件自建假主机时 `with AlphaMuxServer` 组合:
// - handleProbe:/api/models/catalog 探测腿(原 host.describe 的归宿);
// - handleRemoteMux:/api/remote.mux 单流 WS($events ready / control /
//   follow / workspace/follow baseline);
// - pushEmit/pushControl/pushFollowEvent:推帧辅助($events / control / follow)。
// host 帧(旧 host/session-status 等)经 [pushLegacyHostFrame] 映射到
// alpha 广播事件。
import 'dart:convert';
import 'dart:io';

mixin AlphaMuxServer {
  final List<WebSocket> muxSockets = <WebSocket>[];
  final List<WebSocket> hostSockets = <WebSocket>[];

  /// follow 快照下发计数(首页装载走快照,不走 HTTP page —— 测试断言用)。
  int followSnapshotCalls = 0;
  final _eventStreams = <String>[];
  final _controlStreams = <String>[];
  final _workspaceStreams = <String>[];
  final _jobStreams = <String, List<String>>{};
  final _followStreams = <String, String>{};
  int _streamNo = 0;

  /// job/list 初始 rows(组合方可选覆写;sessionId → jobs 列表)。
  Map<String, List<Map<String, dynamic>>> jobListRows() =>
      const <String, List<Map<String, dynamic>>>{};

  /// workspace/follow 基线数据提供方(组合方按自己的 workspace 状态实现)。
  Map<String, dynamic> workspaceBaseline() => const <String, dynamic>{};

  /// follow 快照数据提供方:sessions[owner] 事件表(组合方实现)。
  List<Map<String, dynamic>> sessionEventsOf(String sessionId) =>
      const <Map<String, dynamic>>[];

  /// follow 快照缺省窗口:请求未带 maxMessages 时的开窗大小。
  /// null = 不开窗(全量倾倒,历史行为);真实宿主带缺省窗口的假
  /// 主机覆写此钩子(如 50)。
  int? get followSnapshotDefaultWindow => null;

  /// follow 快照投影覆写(组合方可选)。
  Map<String, dynamic>? followProjectionOverride(String sessionId) => null;

  /// follow 快照错误注入(组合方可选;返回错误码即不发快照)。
  String? followErrorFor(String sessionId) => null;

  /// /api/models/catalog:探测腿。[rpcId] 缺席时自读 body(调用方
  /// 已读过 body 的传进来,避免二次监听请求流)。
  Future<void> handleProbe(HttpRequest req, {String? rpcId}) async {
    rpcId ??=
        (jsonDecode(await utf8.decoder.bind(req).join())
                as Map<String, dynamic>)['rpcId']
            as String;
    req.response.statusCode = 200;
    req.response.headers.contentType = ContentType.json;
    req.response.write(
      jsonEncode({
        'type': 'server-response',
        'rpcId': rpcId,
        'result': {
          'ok': true,
          'value': {
            'default': {'provider': 'fake', 'model': 'fake-model'},
            'routableProviders': ['fake'],
            'groups': <Map<String, dynamic>>[],
            'failures': <Map<String, dynamic>>[],
          },
        },
      }),
    );
    await req.response.close();
  }

  /// 公共前置:cookie 铸造链路(/pair/api/auth-url + GET /?token=)与
  /// remote.mux WS。命中返回 true(调用方立即 return,勿再读 body ——
  /// GET/mint 无 body,upgrade 请求读 body 会破坏握手)。
  Future<bool> handleAlphaCommon(HttpRequest req) async {
    final path = req.uri.path;
    if (req.method == 'GET' && path == '/pair/api/auth-url') {
      final origin = 'http://${req.headers.host ?? '127.0.0.1:0'}';
      req.response.statusCode = 200;
      req.response.headers.contentType = ContentType.json;
      req.response.write(
        jsonEncode({'ok': true, 'url': '$origin/?token=fake-launch-token'}),
      );
      await req.response.close();
      return true;
    }
    if (req.method == 'GET' &&
        path == '/' &&
        req.uri.queryParameters['token'] != null) {
      req.response.statusCode = 303;
      req.response.headers.set('Location', '/');
      req.response.headers.set(
        'Set-Cookie',
        'dsh-auth-fake=v1.fake; Max-Age=2592000; Path=/; HttpOnly; SameSite=Strict',
      );
      await req.response.close();
      return true;
    }
    if (path == '/api/remote.mux') {
      await handleRemoteMux(req);
      return true;
    }
    return false;
  }

  /// /api/remote.mux:单流 WS。
  Future<void> handleRemoteMux(HttpRequest req) async {
    final ws = await WebSocketTransformer.upgrade(req);
    muxSockets.add(ws);
    hostSockets.add(ws);
    ws.listen(
      (data) => _onOpen(ws, data),
      onDone: () {
        muxSockets.remove(ws);
        hostSockets.remove(ws);
      },
    );
  }

  void _onOpen(WebSocket ws, Object data) {
    if (data is! String) return;
    final Map<String, dynamic> msg;
    try {
      msg = jsonDecode(data) as Map<String, dynamic>;
    } on Object {
      return;
    }
    if (msg['type'] != 'open') return;
    final streamId = msg['streamId'] as String;
    final endpoint = msg['endpoint'] as String;
    final payload = msg['payload'] as Map<String, dynamic>?;
    switch (endpoint) {
      case r'$events':
        _streamNo += 1;
        _eventStreams.add(streamId);
        item(ws, streamId, {
          'type': 'ready',
          'clientId': 'fake-client-$_streamNo',
          'host': {'home': '/tmp/fake'},
        });
      case 'session/control':
        _controlStreams.add(streamId);
      case 'job/list':
        // 0.1.7-alpha.2:jobs 快照迁至 job/* 域(rows 帧整帧收敛)。
        final args = payload?['args'] as Map<String, dynamic>?;
        final request = args?['request'] as Map<String, dynamic>?;
        final sessionId = request?['sessionId'] as String?;
        if (sessionId is String) {
          _jobStreams.putIfAbsent(sessionId, () => []).add(streamId);
          item(ws, streamId, {
            'type': 'rows',
            'jobs': jobListRows()[sessionId] ?? const <Map<String, dynamic>>[],
          });
        }
      case 'workspace/follow':
        _workspaceStreams.add(streamId);
        item(ws, streamId, {'type': 'baseline', 'value': workspaceBaseline()});
      case 'session/follow':
        final args = payload?['args'] as Map<String, dynamic>?;
        final request = args?['request'] as Map<String, dynamic>?;
        final address = request?['address'] as Map<String, dynamic>?;
        final owner = address == null
            ? null
            : address['kind'] == 'subagent'
            ? address['childSessionId']
            : address['sessionId'];
        if (owner is String) {
          final injected = followErrorFor(owner);
          if (injected != null) {
            ws.add(
              jsonEncode({
                'type': 'error',
                'streamId': streamId,
                'error': {
                  'code': injected,
                  'message': injected,
                  'details': <String, dynamic>{},
                },
              }),
            );
            return;
          }
          _followStreams[owner] = streamId;
          followSnapshotCalls += 1;
          var events = sessionEventsOf(owner);
          final max =
              (request?['maxMessages'] as num?)?.toInt() ??
              followSnapshotDefaultWindow;
          var hasMore = false;
          if (max != null && events.length > max) {
            events = events.sublist(events.length - max);
            hasMore = true;
          }
          item(ws, streamId, {
            'type': 'snapshot',
            'header': {'sessionId': owner},
            'cursor':
                (sessionEventsOf(owner).isEmpty
                    ? 0
                    : (sessionEventsOf(owner).last['seq'] as int)) +
                1,
            'records': [
              for (final e in events)
                <String, dynamic>{'type': 'event', 'event': e},
            ],
            'hasMore': hasMore,
            if (followProjectionOverride(owner) != null)
              'projections': followProjectionOverride(owner),
          });
        }
      default:
        break;
    }
  }

  void item(WebSocket ws, String streamId, Map<String, dynamic> value) {
    ws.add(jsonEncode({'type': 'item', 'streamId': streamId, 'value': value}));
  }

  /// 推 $events emit(位置参数)。
  void pushEmit(String event, [List<dynamic> args = const []]) {
    for (final ws in muxSockets.toList()) {
      for (final streamId in _eventStreams.toList()) {
        item(ws, streamId, {'type': 'emit', 'event': event, 'args': args});
      }
    }
  }

  /// 推 session/control 帧(queue/jobs/projection/baseline)。
  void pushControl(Map<String, dynamic> value) {
    for (final ws in muxSockets.toList()) {
      for (final streamId in _controlStreams.toList()) {
        item(ws, streamId, value);
      }
    }
  }

  /// 推 follow 追加事件(owner 的 follow 流)。
  void pushFollowEvent(String owner, Map<String, dynamic> event) {
    final streamId = _followStreams[owner];
    if (streamId == null) return;
    for (final ws in muxSockets.toList()) {
      item(ws, streamId, {'type': 'event', 'event': event});
    }
  }

  /// 推 workspace/follow 帧(upsert/remove/order/archived)。
  void pushWorkspace(Map<String, dynamic> value) {
    for (final ws in muxSockets.toList()) {
      for (final streamId in _workspaceStreams.toList()) {
        item(ws, streamId, value);
      }
    }
  }

  /// 宿主主动结束 owner 的 follow 流(alpha `end` 帧;快照后终止 =
  /// SessionStore 自愈重开的靶)。
  void endFollow(String owner) {
    final streamId = _followStreams.remove(owner);
    if (streamId == null) return;
    for (final ws in muxSockets.toList()) {
      ws.add(jsonEncode({'type': 'end', 'streamId': streamId}));
    }
  }

  /// 推 job/list rows 帧(该会话的全部已开流)。
  void pushJobRows(String sessionId, List<Map<String, dynamic>> jobs) {
    final streams = _jobStreams[sessionId];
    if (streams == null) return;
    for (final ws in muxSockets.toList()) {
      for (final streamId in streams.toList()) {
        item(ws, streamId, {'type': 'rows', 'jobs': jobs});
      }
    }
  }

  /// 旧 host 帧 → alpha 广播(测试语义不变)。
  void pushLegacyHostFrame(Map<String, dynamic> payload) {
    switch (payload['type'] as String) {
      case 'host/session-status':
        pushEmit('api-session/status', [
          payload['sessionId'],
          payload['running'],
        ]);
      case 'host/session-added':
        pushEmit('api-session/added', [payload]);
      case 'host/session-removed':
        pushEmit('api-session/removed', [payload['sessionId']]);
      case 'host/agent-error':
        pushEmit('api-session/error', [
          payload['sessionId'],
          payload['message'],
        ]);
      case 'host/remote-event':
        pushEmit(
          payload['event'] as String,
          (payload['args'] as List? ?? const []).toList(),
        );
      default:
        throw UnsupportedError('legacy frame ' + (payload['type'] as String));
    }
  }

  Future<void> closeMux() async {
    for (final ws in muxSockets.toList()) {
      try {
        await ws.close();
      } catch (_) {}
    }
    muxSockets.clear();
    hostSockets.clear();
    _eventStreams.clear();
    _controlStreams.clear();
    _workspaceStreams.clear();
    _jobStreams.clear();
    _followStreams.clear();
  }
}
