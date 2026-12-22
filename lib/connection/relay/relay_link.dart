// 中转链路(DSH-REMOTE 协议 v2 §3 手机半边,默认远程数据链路)。
//
//   ConnectionController/ApiClient(零改动)
//        ↓ baseUri = 本地回环代理(端口恒定)
//   VstreamProxy ──vstream 帧──→ RelayChannel ──wss──→ 网关 DO
//        网关按 rsid 配对透传二进制帧 ←──wss── 宿主 dsh-mobile 数据腿
//
// 与 P2pLink 的生命周期语义完全一致(整代重装架构对齐):
// - start() 即绑定本地端口并常驻;未就绪期间的表现 = 握手失败 →
//   控制器退避重试,上层无感
// - 每次重连生成新 rsid(网关按 rsid 建配对,重连 = 全新配对流)
// - 数据腿断开:代理杀桥接流(应用侧断线重连),本客户端退避重连
// - 升级被拒 401/403(令牌吊销/未绑定宿主)= rejected 终态 —— 上层须回
//   配对页;宿主不在线 = 升级前 503 host-offline,瞬时故障退避重试
// - 心跳由网关侧发起(20s ping),客户端只应答(与信令面共用模型);
//   客户端侧入站看门狗(lastInbound 静默超阈 → 断腿重连)兜住
//   「网关 ping 收不到 = 半开死腿」—— TCP 层对静默断流可能数分钟
//   无 RST,不等它。
//
// 手动 Upgrade 握手与 signal_client 同款:dart:io WebSocket.connect 对
// 一切升级失败抛同一 WebSocketException 且不带状态码,区分不了「吊销」
// 与「网关打嗝」—— 手动发起先读状态码再决定升级。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:singleman/connection/p2p/vstream_proxy.dart';
import 'package:singleman/connection/relay/relay_crypto.dart';
import 'package:singleman/connection/remote_link.dart';

/// 手动握手看到的非 101 状态(仅 401/403 是鉴权终态)。
class RelayUpgradeRefused implements Exception {
  const RelayUpgradeRefused(this.statusCode);
  final int statusCode;
  @override
  String toString() => 'relay upgrade refused: HTTP $statusCode';
}

/// vstream 帧的 WS 载体实现。**WS 的唯一订阅者**(dart:io WebSocket 是单
/// 订阅流,客户端不得再 listen):文本帧(ack/ready/ping)经 [texts] 内抛
/// 给 _RelayClient 处理;二进制帧即 vstream 帧,经 [messages] 交付代理。
class RelayChannel implements VstreamChannel {
  RelayChannel._(this._ws) {
    _wsSub = _ws.listen(
      (data) async {
        _lastInbound = DateTime.now();
        if (data is String) {
          if (!_texts.isClosed) _texts.add(data);
        } else if (_rxKey != null) {
          // 密文态:校验+解包失败 = 协议违例,断腿(closed 收口重连)。
          final bytes =
              data is Uint8List ? data : Uint8List.fromList(data as List<int>);
          if (_open && !_messages.isClosed) {
            try {
              final clear = await relayOpen(_rxKey!, _rxNext++, bytes);
              _messages.add(clear);
            } on Object {
              await _ws.close(1011, 'crypto frame rejected');
            }
          }
        } else {
          if (!_messages.isClosed) {
            _messages.add(
                data is Uint8List ? data : Uint8List.fromList(data as List<int>));
          }
        }
      },
      onDone: _onGone,
      onError: (_) => _onGone(),
      cancelOnError: true,
    );
  }

  final WebSocket _ws;
  final _messages = StreamController<Uint8List>.broadcast();
  final _texts = StreamController<String>.broadcast();
  final _closed = Completer<void>();
  StreamSubscription<dynamic>? _wsSub;
  bool _open = true;

  // 端到端加密态(crypto-ok 后置位):null = 明文(旧宿主/crypto-na 降级)。
  // tx/rx 计数器按方向独立单调;rx 乱序/校验失败 = 串音/篡改,断腿重连
  // (新腿 = 新 rsid = 新子密钥,与宿主侧语义一致)。
  Uint8List? _txKey;
  Uint8List? _rxKey;
  int _txCounter = 0;
  int _rxNext = 0;
  bool get isEncrypted => _txKey != null;

  /// 最近一次收到任何入站帧(文本控制面/二进制 vstream)的时刻 ——
  /// 客户端侧入站活性看门狗的采样源。网关健康时每 20s ping 一次,
  /// 该值持续老化即「网关不可达/腿已半开」的最早客户端可见证据。
  DateTime _lastInbound = DateTime.now();
  DateTime get lastInbound => _lastInbound;

  /// crypto-ok 后调用:此后二进制帧按方向信封加解密。
  void enableCrypto(RelayKeys keys) {
    _txKey = keys.c2h;
    _rxKey = keys.h2c;
    _txCounter = 0;
    _rxNext = 0;
  }

  /// 通道文本帧(协议控制面:ack/ready/ping;只给 _RelayClient 消费)。
  Stream<String> get texts => _texts.stream;

  static RelayChannel adopt(WebSocket ws) => RelayChannel._(ws);

  void sendText(String text) {
    if (!_open) return;
    try {
      _ws.add(text);
    } on Object {
      // 已断开的 ws add 抛错忽略(closed 事件会清场)。
    }
  }

  void _onGone() {
    if (!_open) return;
    _open = false;
    if (!_messages.isClosed) _messages.close();
    if (!_texts.isClosed) _texts.close();
    if (!_closed.isCompleted) _closed.complete();
  }

  @override
  bool get isOpen => _open;

  @override
  void send(Uint8List bytes) {
    if (!_open) return;
    Future<Uint8List> out;
    final txKey = _txKey;
    if (txKey != null) {
      final counter = _txCounter++;
      out = relaySeal(txKey, counter, bytes);
    } else {
      out = Future<Uint8List>.value(bytes);
    }
    unawaited(out.then((payload) {
      if (!_open) return;
      try {
        _ws.add(payload);
      } on Object {
        // 同 sendText:断开后的发送交给 closed 事件清场。
      }
    }));
  }

  @override
  Stream<Uint8List> get messages => _messages.stream;

  @override
  Stream<void> get closed => _closed.future.asStream();

  Future<void> close() async {
    _open = false;
    await _wsSub?.cancel();
    _wsSub = null;
    if (!_messages.isClosed) _messages.close();
    if (!_texts.isClosed) _texts.close();
    if (!_closed.isCompleted) _closed.complete();
    try {
      await _ws.close();
    } on Object {
      // 已断开的 ws close 抛错忽略。
    }
  }
}

/// 中转客户端状态机:每次 _open 用新 rsid 连 /relay/client,ready 交付
/// 通道;断开退避重连;401/403 终态。
class _RelayClient {
  _RelayClient({
    required Uri gatewayBase,
    required String? Function() token,
    String? Function()? psk,
    Future<WebSocket> Function(Uri uri)? connectOverride,
    Duration initialBackoff = const Duration(milliseconds: 500),
    Duration maxBackoff = const Duration(seconds: 10),
    this.watchdogSilence = const Duration(seconds: 45),
    this.watchdogTick = const Duration(seconds: 15),
  })  : _gatewayBase = gatewayBase,
        _token = token,
        _psk = psk,
        _connectOverride = connectOverride,
        _initialBackoff = initialBackoff,
        _maxBackoff = maxBackoff;

  final Uri _gatewayBase;
  final String? Function() _token;

  /// 入站静默阈值:超过即判腿半开、主动断腿重连。网关 20s ping,
  /// 45s ≈ 连失 2 个 ping(+1 个在途),不会误杀偶发抖动的健康腿。
  final Duration watchdogSilence;

  /// 看门狗检查周期。后台冻结期 Timer 停摆,回前台解冻即触发检查
  /// (= 恢复检测从「等 TCP 报错」变「立即可判」)。
  final Duration watchdogTick;

  /// 本宿主配对 PSK(b64url;扫码配对才有)。每腿拨号时现取 —— 重配对
  /// 换 PSK 后,下一条腿即用新钥。
  final String? Function()? _psk;
  final Future<WebSocket> Function(Uri uri)? _connectOverride;
  final Duration _initialBackoff;
  final Duration _maxBackoff;

  final _states = StreamController<LinkState>.broadcast();
  final _channels = StreamController<RelayChannel>.broadcast();

  RelayChannel? _channel;
  StreamSubscription<String>? _textsSub;
  StreamSubscription<void>? _closedSub;
  Timer? _retryTimer;
  Timer? _watchdogTimer;
  int _attempt = 0;
  bool _disposed = false;
  LinkPhase _phase = LinkPhase.connecting;

  Stream<LinkState> get states => _states.stream;
  Stream<RelayChannel> get channels => _channels.stream;

  Uri _endpoint(String rsid) {
    final scheme = _gatewayBase.scheme == 'https' ? 'wss' : 'ws';
    final token = _token() ?? '';
    return _gatewayBase
        .replace(scheme: scheme, path: '/relay/client')
        .replace(queryParameters: <String, String>{'token': token, 'rsid': rsid});
  }

  void start() {
    if (_disposed) return;
    _open();
  }

  /// 回前台快连:退避计时挂起时取消并立即重试(已通/在连不受影响)。
  /// isActive 判定 —— 计时器触发后字段仍持过期引用,非 active 即
  /// 「在连/已通」,此时重入 _open 会与在飞连接交错出双通道。
  void wake() {
    if (_disposed || _phase == LinkPhase.rejected) return;
    final timer = _retryTimer;
    if (timer == null || !timer.isActive) return;
    timer.cancel();
    _retryTimer = null;
    _attempt = 0;
    _open();
  }

  Future<void> dispose() async {
    _disposed = true;
    _emit(const LinkState(LinkPhase.disposed));
    _retryTimer?.cancel();
    _retryTimer = null;
    _watchdogTimer?.cancel();
    _watchdogTimer = null;
    await _teardownChannel();
    await _states.close();
    await _channels.close();
  }

  Future<void> _teardownChannel() async {
    _watchdogTimer?.cancel();
    _watchdogTimer = null;
    await _textsSub?.cancel();
    _textsSub = null;
    await _closedSub?.cancel();
    _closedSub = null;
    final channel = _channel;
    _channel = null;
    await channel?.close();
  }

  void _emit(LinkState s) {
    _phase = s.phase;
    if (!_states.isClosed) _states.add(s);
  }

  static final Random _keyRng = Random.secure();
  static final Random _rsidRng = Random.secure();

  static String _newRsid() {
    final b = List<int>.generate(16, (_) => _rsidRng.nextInt(256));
    return base64Url.encode(b).replaceAll(RegExp(r'[^A-Za-z0-9-]'), '');
  }

  Future<WebSocket> _connect(Uri uri) {
    final override = _connectOverride;
    if (override != null) return override(uri);
    return _connectWithStatus(uri);
  }

  /// 手动 WS 握手(与 signal_client._connectWithStatus 同款):非 101 先拿
  /// 状态码 —— 401/403 = 鉴权终态;503(host-offline)/5xx/52x/302 = 瞬时
  /// 故障退避重试。不协商 permessage-deflate。
  Future<WebSocket> _connectWithStatus(Uri uri) async {
    final key = base64Encode(List<int>.generate(16, (_) => _keyRng.nextInt(256)));
    final client = HttpClient();
    try {
      final req = await client.openUrl(
        'GET',
        uri.replace(scheme: uri.scheme == 'wss' ? 'https' : 'http'),
      );
      req.followRedirects = false;
      req.headers.set(HttpHeaders.connectionHeader, 'Upgrade');
      req.headers.set(HttpHeaders.upgradeHeader, 'websocket');
      req.headers.set('Sec-WebSocket-Key', key);
      req.headers.set('Sec-WebSocket-Version', '13');
      final res = await req.close();
      if (res.statusCode != HttpStatus.switchingProtocols) {
        throw RelayUpgradeRefused(res.statusCode);
      }
      final socket = await res.detachSocket();
      return WebSocket.fromUpgradedSocket(socket, serverSide: false);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _open() async {
    if (_disposed) return;
    _emit(const LinkState(LinkPhase.connecting));
    final rsid = _newRsid();
    final WebSocket ws;
    try {
      ws = await _connect(_endpoint(rsid));
    } on RelayUpgradeRefused catch (e) {
      if (e.statusCode == HttpStatus.unauthorized ||
          e.statusCode == HttpStatus.forbidden) {
        _emit(LinkState(LinkPhase.rejected, detail: e.toString()));
      } else {
        // 503 host-offline(常态:宿主未开)/ 网关打嗝 → 退避重试。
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
    // 通道是 WS 的唯一订阅者;客户端从 texts/closed 观察协议控制面。
    final channel = RelayChannel.adopt(ws);
    _channel = channel;
    var delivered = false;
    // 有 PSK 时通道交付延迟到加密定论(crypto-ok/crypto-na/超时)。
    final pskB64 = _psk?.call();
    var negotiated = pskB64 == null;
    void deliver() {
      if (delivered || _disposed) return;
      delivered = true;
      _attempt = 0;
      _emit(const LinkState(LinkPhase.tunnelUp));
      if (!_channels.isClosed) _channels.add(channel);
      _startWatchdog();
    }

    Future<void> startCryptoHandshake() async {
      if (negotiated || _disposed) return;
      final kid = await relayKidFor(pskB64!);
      channel.sendText('{"t":"crypto","v":1,"kid":"$kid"}');
      // 5s 无定论(旧宿主不认识 crypto 帧)= 明文降级,照常交付。
      Future<void>.delayed(const Duration(seconds: 5), () {
        if (!negotiated && !_disposed) {
          negotiated = true;
          deliver();
        }
      });
    }

    _textsSub = channel.texts.listen((text) {
      final dynamic decoded = _tryJson(text);
      if (decoded is! Map<String, dynamic>) return;
      switch (decoded['t']) {
        case 'ping':
          channel.sendText('{"t":"pong"}');
        case 'ack':
          break; // 配对受理,等宿主数据腿
        case 'ready':
          if (negotiated) {
            if (!delivered) deliver();
          } else {
            unawaited(startCryptoHandshake());
          }
        case 'crypto-ok':
          if (!negotiated && pskB64 != null) {
            negotiated = true;
            // 子密钥绑定本腿 rsid;派生在 async 落定后交付通道。
            unawaited(() async {
              final keys = await deriveRelayKeys(pskB64, rsid);
              channel.enableCrypto(keys);
              _emit(const LinkState(LinkPhase.tunnelUp, detail: 'e2e'));
              deliver();
            }());
          }
        case 'crypto-na':
          if (!negotiated) {
            negotiated = true;
            // 宿主无匹配 PSK(旧版插件/未扫码配对):明文中转,交付 + 标注。
            _emit(const LinkState(LinkPhase.tunnelUp, detail: 'plaintext'));
            deliver();
          }
        case 'error':
          final err = decoded['error']?.toString() ?? 'host-offline';
          _emit(LinkState(LinkPhase.down, detail: err));
          break; // host-offline 等:网关随即将关腿,closed 事件收口重试
      }
    });
    _closedSub = channel.closed.listen((_) {
      _retryLater('channel closed(${ws.closeCode})');
    });
  }

  static dynamic _tryJson(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  void _retryLater(String reason) {
    if (_disposed || _phase == LinkPhase.rejected) return;
    unawaited(_teardownChannel());
    _emit(LinkState(LinkPhase.down, detail: reason));
    if (_attempt > 20) _attempt = 20;
    final ms = (_initialBackoff.inMilliseconds * pow(2, _attempt)).toInt();
    _attempt += 1;
    _retryTimer?.cancel();
    _retryTimer = Timer(
      Duration(milliseconds: min(ms, _maxBackoff.inMilliseconds)),
      _open,
    );
  }

  /// 入站活性看门狗:隧道在通时周期检查 lastInbound。静默超阈 = 半开
  /// (NAT 映射过期/冻结期死腿/NAT 重绑定后旧腿黑洞)—— 此时 TCP 写
  /// 入本地缓冲「成功」,错误可能数分钟不浮现,上层只会反复吃 RPC
  /// 超时;主动断腿按退避重连(新 rsid),恢复收敛到 ≤ 阈值+一次重连。
  /// 健康腿由网关 20s ping 持续刷新 lastInbound,永不触发。
  void _startWatchdog() {
    _watchdogTimer?.cancel();
    _watchdogTimer = Timer.periodic(watchdogTick, (_) {
      if (_disposed || _phase == LinkPhase.rejected) return;
      final channel = _channel;
      if (channel == null) return;
      final silent = DateTime.now().difference(channel.lastInbound);
      if (silent > watchdogSilence) {
        _retryLater(
            'watchdog: inbound silent ${silent.inSeconds}s (gateway ping expected 20s)');
      }
    });
  }
}

/// 中转链路编排:VstreamProxy + 中转客户端。
class RelayLink implements RemoteLink {
  RelayLink._({required this.proxy, required _RelayClient client})
      : _client = client;

  final VstreamProxy proxy;
  final _RelayClient _client;

  final _states = StreamController<LinkState>.broadcast();
  StreamSubscription<RelayChannel>? _channelSub;
  StreamSubscription<LinkState>? _clientStatesSub;
  LinkState? _lastState;
  bool _disposed = false;

  @override
  Uri get proxyBase => proxy.base;

  @override
  Stream<LinkState> get states => _states.stream;

  @override
  LinkState? get currentState => _lastState;

  @override
  void wake() => _client.wake();

  /// 绑定代理并启动中转客户端。返回链路(业务 baseUri = proxyBase)。
  /// [psk] 每腿拨号时现取(重配对换钥后下一条腿即用新钥);null = 明文。
  /// [watchdogSilence]/[watchdogTick] 入站看门狗参数(测试注入用)。
  static Future<RelayLink> start({
    required Uri gatewayBase,
    required String? Function() token,
    String? Function()? psk,
    VstreamProxy? proxy,
    Duration watchdogSilence = const Duration(seconds: 45),
    Duration watchdogTick = const Duration(seconds: 15),
  }) async {
    final p = proxy ?? await VstreamProxy.bind();
    final client = _RelayClient(
      gatewayBase: gatewayBase,
      token: token,
      psk: psk,
      watchdogSilence: watchdogSilence,
      watchdogTick: watchdogTick,
    );
    final link = RelayLink._(proxy: p, client: client);
    link._start();
    return link;
  }

  void _start() {
    _clientStatesSub = _client.states.listen(_emit);
    _channelSub = _client.channels.listen((channel) {
      if (_disposed) return;
      proxy.attach(channel);
    });
    _client.start();
  }

  void _emit(LinkState s) {
    _lastState = s;
    if (!_states.isClosed) _states.add(s);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _emit(const LinkState(LinkPhase.disposed));
    await _clientStatesSub?.cancel();
    await _channelSub?.cancel();
    await _client.dispose();
    await proxy.dispose();
    await _states.close();
  }
}
