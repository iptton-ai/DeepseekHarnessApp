// 信令客户端(DSH-REMOTE P2P 协议 v1 §1 手机半边)。
//
// `wss://<gateway>/signal/client?token=<设备令牌>`,JSON 文本帧:
//   手机→网关  {"t":"connect"} → ack{sid,ice} / error{host-offline}
//   网关→手机  signal{sid,data:{type:"offer"|"candidate",..}}(offer 转发自 Mac
//              offerer);ping(20s)→ 必须回 pong;bye{sid}
// 重连:异常断开/连接失败按指数退避;升级被拒 **401/403**(令牌吊销/未绑定
// 宿主)→ rejected 终态(重试无意义,需重配对);其余非 101(网关 5xx/52x/
// 强制门户 302)= 瞬时故障,同样退避重试。dart:io 的 WebSocket.connect 对
// 一切升级失败抛同一 WebSocketException 且 message 不含状态码,区分不了
// 「吊销」与「网关打嗝」(真机实锤:瞬时 5xx 被当吊销踢回配对页)—— 故
// 手动发起 Upgrade 握手先读状态码(WebSocket.fromUpgradedSocket 文档范式)。
// 心跳由网关侧发起,客户端只应答 —— CF 边缘空闲 WS 掐断坑(AGENTS
// 「~126s」)不适用信令面。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

enum SignalPhase { idle, connecting, connected, rejected, disposed }

/// 手动握手看到的非 101 状态(仅 401/403 是鉴权终态,见 _open)。
class SignalUpgradeRefused implements Exception {
  const SignalUpgradeRefused(this.statusCode);
  final int statusCode;
  @override
  String toString() => 'signal upgrade refused: HTTP $statusCode';
}

/// 信令状态(链路编排与 UI 状态条共用)。
class SignalState {
  const SignalState(this.phase, {this.detail});
  final SignalPhase phase;
  final String? detail;
  @override
  String toString() => 'SignalState($phase${detail == null ? '' : ': $detail'})';
}

/// 上行事件(供 P2pLink 编排;网关不携带业务字节)。
sealed class SignalEvent {
  const SignalEvent();
}

/// 会话已受理:网关派 sid + ICE 服务器列表。
/// sid 形态随网关实现(rust=数字,CF Worker=UUID 字符串)—— 统一按原值
/// 回传,客户端不做类型断言(真机实锤:num 强转 UUID 串即崩,offer 永远
/// 无人应答,Mac 侧 ICE 恒停 connecting)。
class SignalAck extends SignalEvent {
  const SignalAck(this.sid, this.iceServers);
  final String sid;
  final List<Map<String, dynamic>> iceServers;
}

/// 对端(Mac offerer)的 SDP/ICE 转发。
class SignalOffer extends SignalEvent {
  const SignalOffer(this.sid, this.sdp);
  final String sid;
  final String sdp;
}

class SignalCandidate extends SignalEvent {
  const SignalCandidate(this.sid, this.candidate);
  final String sid;
  final Map<String, dynamic> candidate;
}

/// 对端断开该会话。
class SignalBye extends SignalEvent {
  const SignalBye(this.sid);
  final String sid;
}

/// 网关业务错误(host-offline 等;连接仍保持,按退避重发 connect)。
class SignalServerError extends SignalEvent {
  const SignalServerError(this.error);
  final String error;
}

class SignalClient {
  SignalClient({
    required Uri gatewayBase,
    required String? Function() token,
    Future<WebSocket> Function(Uri uri)? connectOverride,
    Duration initialBackoff = const Duration(milliseconds: 500),
    Duration maxBackoff = const Duration(seconds: 10),
  })  : _gatewayBase = gatewayBase,
        _token = token,
        _connectOverride = connectOverride,
        _initialBackoff = initialBackoff,
        _maxBackoff = maxBackoff;

  final Uri _gatewayBase;
  final String? Function() _token;
  final Future<WebSocket> Function(Uri uri)? _connectOverride;
  final Duration _initialBackoff;
  final Duration _maxBackoff;

  final _states = StreamController<SignalState>.broadcast();
  final _events = StreamController<SignalEvent>.broadcast();

  WebSocket? _ws;
  StreamSubscription<dynamic>? _wsSub;
  Timer? _retryTimer;
  int _attempt = 0;
  SignalPhase _phase = SignalPhase.idle;
  bool _disposed = false;

  Stream<SignalState> get states => _states.stream;
  Stream<SignalEvent> get events => _events.stream;
  SignalPhase get phase => _phase;

  Uri get _endpoint {
    final scheme = _gatewayBase.scheme == 'https' ? 'wss' : 'ws';
    final token = _token() ?? '';
    return _gatewayBase
        .replace(scheme: scheme, path: '/signal/client')
        .replace(queryParameters: <String, String>{'token': token});
  }

  void start() {
    if (_disposed || _phase == SignalPhase.connecting || _phase == SignalPhase.connected) {
      return;
    }
    _open();
  }

  Future<void> dispose() async {
    _disposed = true;
    _phase = SignalPhase.disposed;
    _retryTimer?.cancel();
    _retryTimer = null;
    await _wsSub?.cancel();
    _wsSub = null;
    final ws = _ws;
    _ws = null;
    try {
      await ws?.close();
    } on Object {
      // 已断开的 ws close 抛错忽略。
    }
    await _states.close();
    await _events.close();
  }

  void _emit(SignalState s) {
    _phase = s.phase;
    if (!_states.isClosed) _states.add(s);
  }

  static final Random _keyRng = Random.secure();

  Future<WebSocket> _connect(Uri uri) {
    final override = _connectOverride;
    if (override != null) return override(uri);
    return _connectWithStatus(uri);
  }

  /// 手动 WS 握手:HttpClient 发 Upgrade 请求,非 101 先拿到状态码再决定
  /// 升级 —— 见文件头注释(WebSocket.connect 的异常不带状态码,不可判)。
  /// 不协商 permessage-deflate(请求头由本函数拼,不含 extensions)。
  Future<WebSocket> _connectWithStatus(Uri uri) async {
    final key = base64Encode(List<int>.generate(16, (_) => _keyRng.nextInt(256)));
    final client = HttpClient();
    try {
      final req = await client.openUrl(
        'GET',
        uri.replace(scheme: uri.scheme == 'wss' ? 'https' : 'http'),
      );
      // 强制门户 302 不跟随:原样当一次失败上抛走退避(跟随会拿到 200 页面,
      // detachSocket 出来的是 HTML 字节流,死得更隐蔽)。
      req.followRedirects = false;
      req.headers.set(HttpHeaders.connectionHeader, 'Upgrade');
      req.headers.set(HttpHeaders.upgradeHeader, 'websocket');
      req.headers.set('Sec-WebSocket-Key', key);
      req.headers.set('Sec-WebSocket-Version', '13');
      final res = await req.close();
      if (res.statusCode != HttpStatus.switchingProtocols) {
        throw SignalUpgradeRefused(res.statusCode);
      }
      final socket = await res.detachSocket();
      // 本 SDK 的 fromUpgradedSocket 无 key 参数(不复核 Sec-WebSocket-
      // Accept;101 已判,鉴权真身是 query 里的令牌,可接受)。
      return WebSocket.fromUpgradedSocket(socket, serverSide: false);
    } finally {
      // 套接字已 detach(或握手失败),连接池强制丢弃不回收。
      client.close(force: true);
    }
  }

  Future<void> _open() async {
    if (_disposed) return;
    _emit(const SignalState(SignalPhase.connecting));
    final WebSocket ws;
    try {
      ws = await _connect(_endpoint);
    } on SignalUpgradeRefused catch (e) {
      // 401/403 = 令牌吊销/未绑定宿主:终态,重试无意义。其余非 101
      // (500/502/503/52x/302)= 网关瞬时故障,退避重试,不踢配对页。
      if (e.statusCode == HttpStatus.unauthorized ||
          e.statusCode == HttpStatus.forbidden) {
        _emit(SignalState(SignalPhase.rejected, detail: e.toString()));
      } else {
        _retryLater('upgrade refused: HTTP ${e.statusCode}');
      }
      return;
    } on Object catch (e) {
      _retryLater('connect failed: $e');
      return;
    }
    if (_disposed) {
      await ws.close();
      return;
    }
    _ws = ws;
    _emit(const SignalState(SignalPhase.connected));
    _attempt = 0;
    ws.add(jsonEncode(<String, dynamic>{'t': 'connect'}));
    _wsSub = ws.listen(
      (data) {
        // 信令面畸形帧纪律(与 DownlinkParser 同):解析失败不断链不崩
        // zone —— 网关版本差异/未来字段不至撕裂重连循环。
        if (data is String) {
          try {
            _onText(data);
          } on Object catch (e) {
            _retryLater('frame handling failed: $e');
          }
        }
      },
      onError: (Object e) => _retryLater('socket error: $e'),
      onDone: () => _retryLater('socket closed(${ws.closeCode})'),
      cancelOnError: true,
    );
  }

  /// sid 提取:数字/字符串原样归一为 String(不做类型强转,见类注释)。
  static String _sidOf(dynamic v) => switch (v) {
        final String s => s,
        final num n => n.toString(),
        _ => '',
      };

  void _onText(String text) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      return; // 畸形帧忽略(信令面无业务语义,不必上报)
    }
    if (decoded is! Map<String, dynamic>) return;
    switch (decoded['t']) {
      case 'ping':
        _ws?.add(jsonEncode(<String, dynamic>{'t': 'pong'}));
      case 'ack':
        final sid = _sidOf(decoded['sid']);
        final ice = <Map<String, dynamic>>[
          if (decoded['ice'] is List)
            for (final e in decoded['ice'] as List)
              if (e is Map<String, dynamic>) e,
        ];
        if (!_events.isClosed) _events.add(SignalAck(sid, ice));
      case 'signal':
        final sid = _sidOf(decoded['sid']);
        final data = decoded['data'];
        if (data is! Map<String, dynamic>) return;
        switch (data['type']) {
          case 'offer':
            if (!_events.isClosed) _events.add(SignalOffer(sid, data['sdp'] as String? ?? ''));
          case 'candidate':
            if (!_events.isClosed) {
              _events.add(SignalCandidate(sid, <String, dynamic>{
                'candidate': data['candidate'],
                'sdpMid': data['sdpMid'],
                'sdpMLineIndex': data['sdpMLineIndex'],
              }));
            }
        }
      case 'bye':
        if (!_events.isClosed) {
          _events.add(SignalBye(_sidOf(decoded['sid'])));
        }
      case 'error':
        if (!_events.isClosed) {
          _events.add(SignalServerError(decoded['error'] as String? ?? 'unknown'));
        }
        // host-offline:宿主不在线 —— 退避后重发 connect(等宿主信令恢复)。
        _retryLater('gateway error: ${decoded['error']}');
    }
  }

  /// 上行:answer / ICE candidate(信封统一 signal{sid,data})。
  void _sendSignal(String sid, Map<String, dynamic> data) {
    final ws = _ws;
    if (ws == null || _phase != SignalPhase.connected) return;
    ws.add(jsonEncode(<String, dynamic>{
      't': 'signal',
      'sid': sid,
      'data': data,
    }));
  }

  void sendAnswer(String sid, String sdp) =>
      _sendSignal(sid, <String, dynamic>{'type': 'answer', 'sdp': sdp});

  void sendCandidate(String sid, Map<String, dynamic> candidate) =>
      _sendSignal(sid, <String, dynamic>{
        'type': 'candidate',
        'candidate': candidate['candidate'],
        'sdpMid': candidate['sdpMid'],
        'sdpMLineIndex': candidate['sdpMLineIndex'],
      });

  void _retryLater(String reason) {
    if (_disposed || _phase == SignalPhase.rejected) return;
    final ws = _ws;
    _ws = null;
    unawaited(_wsSub?.cancel());
    _wsSub = null;
    try {
      unawaited(ws?.close());
    } on Object {
      // 忽略已断开 socket 的 close 异常。
    }
    if (_phase == SignalPhase.connected || _phase == SignalPhase.idle) {
      _emit(SignalState(SignalPhase.connecting, detail: reason));
    }
    if (_attempt > 20) _attempt = 20;
    final ms = (_initialBackoff.inMilliseconds * pow(2, _attempt)).toInt();
    _attempt += 1;
    _retryTimer?.cancel();
    _retryTimer = Timer(
      Duration(milliseconds: min(ms, _maxBackoff.inMilliseconds)),
      _open,
    );
  }
}
