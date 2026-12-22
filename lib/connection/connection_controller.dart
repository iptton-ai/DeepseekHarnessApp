// ConnectionController — 整代重建状态机(M1 核心;dsh 0.1.2-alpha 形态)。
//
// 语义(DSH-PROTOCOL §2):
// - 就绪握手 = cookie 就绪 + remote.mux WS 打开 **且** $events ready 帧到达。
//   HTTP 探测腿(modelCatalog)与 WS 腿并行竞速:**先败先停** —— 探测失败
//   先到(401/载波)即判握手失败;ready 帧先到即就绪,探测结果作废
//   (同一把 cookie 已过 WS 升级鉴权,HTTP 腿不再携带新信息;宿主忙时
//   modelCatalog 慢不再拖住就绪)。
// - 任一腿断(socket done / 流错误)→ 当前代际失效 → 重建 + 重新握手
// - 重取 history 是上层(M2)的职责;控制器只广播代际翻转
// - 旧双下行(events.mux/events.host)在 alpha 已删除:控制器在
//   $events / session/control 之上**合成**旧 MuxFrame/HostFrame union
//   (两代词表逐字段核对过同形,见 alpha_wire.dart),下游 store 零改动;
//   approval/question waterfall 以 eventId 充当旧 rpcId 流入
//   addressedMuxFrames,应答改走 $events/result(见 InteractorStore)。
//
// 接口冻结自本文件(详见 connection/README.md)。
import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/alpha_wire.dart';
import 'package:singleman/connection/host_auth.dart';
import 'package:singleman/connection/remote_mux.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

enum ConnectionPhase { connecting, ready, down }

/// session/follow 是否显式请求后台激活冷会话的 Agent。dsh 0.2.1-rc.3 起
/// follow 不再隐式激活(只读快照 + 追加事件);显式 activate 保持升级前的
/// 打开行为 —— 打开即后台恢复(web 客户端 transport 对每条 follow 都发
/// activate:true)。快照到达**不代表** Agent 就绪:激活在快照算出后才
/// 开始;App 的写端点(prompt/selectModel/updateQueue/goals/commands/…)
/// 本就经 typert lookup 自行解析或恢复会话,不依赖此标志的正确性。
/// subagent 地址宿主侧自动忽略该标志(与 web 一致,故无条件携带)。
const bool _kFollowActivate = true;

class ConnectionSnapshot {
  const ConnectionSnapshot({
    required this.generation,
    required this.phase,
    this.describe,
    this.failureReason,
  });
  final int generation;
  final ConnectionPhase phase;
  final HostDescribeValue? describe;
  final String? failureReason;
  @override
  String toString() =>
      'ConnectionSnapshot(gen=$generation, $phase${failureReason == null ? '' : ', ' + failureReason!})';
}

/// 鉴权被拒(host 401):cookie/令牌失效,重试无意义,需重新铸造或重配对。
/// 由 [ConnectionController.authBlocked] 区别于普通网络故障。
class AuthBlockedError implements Exception {
  const AuthBlockedError();
  @override
  String toString() => 'AuthBlockedError(token rejected by gateway)';
}

/// api-session/activity(sessionId, updatedAt) — 侧栏「最后会话时间」信号。
/// 旧形态由 mux 的 user/message 事件推导;alpha 有专门的广播事件。
class AlphaActivity {
  const AlphaActivity({required this.sessionId, required this.updatedAt});
  final String sessionId;
  final double updatedAt;
}

class ConnectionController {
  ConnectionController({
    required Uri baseUri,
    Duration initialBackoff = const Duration(milliseconds: 300),
    Duration maxBackoff = const Duration(seconds: 8),
    Duration probeTimeout = const Duration(seconds: 10),
    Duration activeTrafficWindow = const Duration(seconds: 10),
    ApiClient? apiClient,
    Map<String, String> Function()? authHeaders,
    HostAuth? hostAuth,
  }) : _baseUri = baseUri,
       _initialBackoff = initialBackoff,
       _maxBackoff = maxBackoff,
       _probeTimeout = probeTimeout,
       _activeTrafficWindow = activeTrafficWindow,
       _authHeaders = authHeaders {
    // cookie 供给默认与内置 ApiClient 共享(探测腿也过同一道鉴权;
    // 显式传入的 apiClient 由调用方负责接同一把 —— main.boot 即如此)。
    _hostAuth = hostAuth ?? HostAuth(baseUri: baseUri, bearer: authHeaders);
    _api =
        apiClient ??
        ApiClient(
          baseUri: baseUri,
          authHeaders: authHeaders,
          hostAuth: _hostAuth,
        );
  }

  final Uri _baseUri;
  final Duration _initialBackoff;
  final Duration _maxBackoff;
  final Duration _probeTimeout;

  /// wake 活性探测的免打扰窗:窗口内有入站 mux 帧即免探测(帧在流动
  /// = 链路活着;宿主忙时 modelCatalog 慢不再误拆健康连接)。
  final Duration _activeTrafficWindow;

  /// 远程网关形态:请求携带 Authorization(M6;alpha 宿主忽略它,
  /// dsh-mobile 的 /pair/api/* 仍按它做鉴权语义)。
  final Map<String, String> Function()? _authHeaders;

  /// alpha browser-session cookie 铸造(HTTP + WS 共用)。
  late final HostAuth _hostAuth;
  HostAuth get hostAuth => _hostAuth;
  late final ApiClient _api;
  ApiClient get apiClient => _api;

  /// WS 专用直连 client(WebSocket.connect 不吃 ApiClient 的 HttpClient,
  /// 必须显式注入,否则系统代理会拦截 upgrade 请求)。
  final HttpClient _wsClient = createDirectHttpClient();

  final _snapshots = StreamController<ConnectionSnapshot>.broadcast();
  final _muxFrames = StreamController<MuxFrame>.broadcast();
  final _hostFrames = StreamController<HostFrame>.broadcast();
  final _protocolErrors = StreamController<Object>.broadcast();
  final _addressedMux = StreamController<AddressedMuxFrame>.broadcast();
  final _waterfallCancels = StreamController<String>.broadcast();
  final _activity = StreamController<AlphaActivity>.broadcast();

  int _generation = 0;
  int _attempt = 0;
  bool _disposed = false;
  bool _started = false;
  bool _authBlocked = false;
  _LiveGeneration? _live;
  Timer? _retryTimer;

  /// 网关已拒绝当前凭据(401)。为 true 时重试循环已停,
  /// 重新登录(刷新令牌)后调 [resume] 恢复。
  bool get authBlocked => _authBlocked;

  /// 鉴权恢复后重新启动连接(与 start 等价;语义显式)。
  void resume() {
    if (_disposed) return;
    _started = false;
    _authBlocked = false;
    start();
  }

  /// 回前台快连(AppLifecycle resumed / 网络可达性变化;调用方:
  /// main._LifecycleHost、ConnectivityWake)。
  ///
  /// - down:取消挂起的退避计时、退避清零、立即重建代际 —— 移动端
  ///   退后台回前台不必再等指数退避(最长 8s)。
  /// - ready:廉价活性探测(5s modelCatalog)。OS 冻结期的半开连接
  ///   不会立刻触发 socket.done,假 ready 要等用户下次操作才暴露;
  ///   探测失败立即走代际失效(退避重建),健康连接只花一次只读 RPC。
  ///   流式活跃(_activeTrafficWindow 内有入站帧)时免探测:帧在流动
  ///   即链路活着,顺带规避宿主忙时 RPC 慢被误判死亡。
  /// - connecting:在飞握手自会出结果,不动。
  /// isActive 判定:计时器触发后字段仍持过期引用,非 active 即视为
  /// 在飞/已通,此时重入 _spawnGeneration 会叠代际。
  void wake() {
    if (_disposed || _authBlocked || !_started) return;
    final cur = _current;
    if (cur == null) return;
    switch (cur.phase) {
      case ConnectionPhase.down:
        final timer = _retryTimer;
        if (timer != null && timer.isActive) {
          timer.cancel();
          _retryTimer = null;
        }
        _attempt = 0;
        _spawnGeneration();
      case ConnectionPhase.ready:
        final lastFrameAt = _live?.lastFrameAt;
        if (lastFrameAt != null &&
            DateTime.now().difference(lastFrameAt) < _activeTrafficWindow) {
          break;
        }
        unawaited(_probeLiveness());
      case ConnectionPhase.connecting:
        break;
    }
  }

  /// 活性探测:失败 → 代际失效(退避重建)。探测腿与握手共用
  /// models/catalog(dsh 0.2.3-alpha.3 起自 session/modelCatalog 迁入 models
  /// 命名空间;幂等只读);期间代际已翻转则放弃(新代自会收敛)。
  /// 超时 5s:比握手腿(10s)严 —— 探测的目的是「判死」,但也不至于
  /// 严到把慢而健康的链路(宿主忙/网络瞬慢)误判成死亡。
  ///
  /// 探测腿用斜杠端点直连(不经翻译表):端点改名必须两处同步(握手腿
  /// [_spawnGeneration] + 本方法),endpoint_registry_test 钉其在册。
  static const String kProbeEndpoint = 'models/catalog';

  Future<void> _probeLiveness() async {
    final gen = _current?.generation;
    if (gen == null) return;
    try {
      await apiClient.callValue<dynamic>(
        kProbeEndpoint,
        <String, dynamic>{},
        parse: (dynamic v) => v,
        timeout: const Duration(seconds: 5),
      );
    } on Object catch (e) {
      if (_disposed || _authBlocked) return;
      final cur = _current;
      if (cur == null || cur.generation != gen) return;
      _invalidate(gen, 'liveness probe failed: ' + e.toString());
    }
  }

  /// 代际快照流(connecting → ready → down → connecting ...)。
  Stream<ConnectionSnapshot> get snapshots => _snapshots.stream;

  /// 当前代际的 mux 帧(合成:session/control + waterfall + follow 事件)。
  Stream<MuxFrame> get muxFrames => _muxFrames.stream;

  /// 当前代际的 host 帧(合成:$events emit)。
  Stream<HostFrame> get hostFrames => _hostFrames.stream;

  /// 协议级畸形帧上报(不杀连接)。
  Stream<Object> get protocolErrors => _protocolErrors.stream;

  /// 可应答帧(rpcId 槽 = waterfall eventId):审批/问答 UI 的数据源。
  Stream<AddressedMuxFrame> get addressedMuxFrames => _addressedMux.stream;

  /// waterfall 被 host 取消(eventId):应答侧清场信号
  /// (对应旧 approval/resolved、question/resolved 的清场职责)。
  Stream<String> get waterfallCancels => _waterfallCancels.stream;

  /// api-session/activity 广播(侧栏时间推进)。
  Stream<AlphaActivity> get activity => _activity.stream;

  /// 当前 $events 代际的 clientId($events/result 应答必须回带)。
  String? get eventClientId => _live?.clientId;

  ConnectionSnapshot? get current => _current;
  ConnectionSnapshot? _current;

  Uri _wsUri(String path) => _baseUri.replace(
    scheme: _baseUri.scheme == 'https' ? 'wss' : 'ws',
    path: path,
  );

  void start() {
    if (_started || _disposed) return;
    _started = true;
    _spawnGeneration();
  }

  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    _retryTimer = null;
    await _live?.teardown('disposed');
    await _snapshots.close();
    await _muxFrames.close();
    await _hostFrames.close();
    await _protocolErrors.close();
    await _addressedMux.close();
    await _waterfallCancels.close();
    await _activity.close();
    apiClient.dispose();
    hostAuth.dispose();
    _wsClient.close();
  }

  void _emit(ConnectionSnapshot snap) {
    _current = snap;
    if (!_snapshots.isClosed) _snapshots.add(snap);
  }

  void _spawnGeneration() async {
    if (_disposed) return;
    _retryTimer = null; // 由计时器触发的重建:清过期引用(wake 判 isActive)
    _generation += 1;
    final gen = _generation;
    _emit(
      ConnectionSnapshot(generation: gen, phase: ConnectionPhase.connecting),
    );
    debugPrint('connection: gen $gen spawn');

    // 各腿错误旁路登记:eagerError 只抛先到的错,晚到的 401(如探测)
    // 会被吞掉 —— 401 判定必须看全部腿。
    final legErrors = <Object>[];
    Future<T> tracked<T>(Future<T> f) => f.catchError((Object e) {
      legErrors.add(e);
      throw e;
    });

    // cookie 就绪(alpha 前置鉴权)。铸造失败**不阻断**代际:宿主可能
    // 不需要 cookie(旧版宿主/无鉴权形态);真需要时探测腿 401 →
    // ApiClient 重铸重试一次 → 仍 401 走 unauthorized 停循环。
    final Future<void> authFuture = hostAuth.ensure().then(
      (_) {},
      onError: (Object e) {
        if (!_protocolErrors.isClosed) _protocolErrors.add(e);
      },
    );

    // HTTP 探测:过鉴权的廉价 unary(alpha 无 host.describe,以
    // models/catalog 充当探测腿;401 → unauthorized 停循环)。
    final probeFuture = tracked(
      authFuture.then(
        (_) => apiClient.callValue<dynamic>(
          kProbeEndpoint,
          <String, dynamic>{},
          parse: (dynamic v) => v,
          timeout: _probeTimeout,
        ),
      ),
    );

    // WS 腿:cookie 就绪后连 remote.mux;socket 一开即等 $events ready
    // —— 与探测腿并行竞速,不再等探测先完成。
    final socketFuture = tracked(
      authFuture.then(
        (_) => RemoteMuxSocket.connect(
          _wsUri('/api/remote.mux'),
          customClient: _wsClient,
          headers: {...?_authHeaders?.call(), ...hostAuth.headers()},
        ),
      ),
    );
    // 立即挂 no-op 监听:WS 腿(单往返)常先于探测腿(含 401 重铸重试)
    // 拒绝 —— rejected future 长时间无监听者会触发 zone 未处理错误报告,
    // 判死测试/污染生产日志。正式消费在下方 try 与 catch 中。
    socketFuture.ignore();

    // ready-wins 竞速腿:socket → live → $events ready。失败在闭包内
    // 自行 teardown(live 不外泄),再原样上抛。
    final wsReadyFuture = socketFuture.then((socket) async {
      final live = _LiveGeneration(
        gen,
        socket,
        _muxFrames,
        _hostFrames,
        _addressedMux,
        _waterfallCancels,
        _activity,
        _protocolError,
      );
      try {
        final ready = await live.awaitReady(_probeTimeout);
        return (live, ready);
      } on Object {
        await live.teardown('ready failed');
        rethrow;
      }
    });

    try {
      await authFuture;
      // 竞速:探测失败(401/载波)先到 → 抛(握手失败);ready 先到 →
      // 就绪,探测结果作废(同一把 cookie 已过 WS 升级鉴权,HTTP 腿的
      // 迟到失败只剩诊断价值 —— 挂 no-op 监听防孤儿错误即可)。
      // 探测腿映射为 null 哨兵:其真实返回值(modelCatalog 值)与
      // ready-wins 记录类型不可区分。
      final first = await Future.any<Object?>([
        probeFuture.then((_) => null),
        wsReadyFuture,
      ]);
      final (_LiveGeneration live, AlphaEventReady ready) = first == null
          ? await wsReadyFuture
          : first as (_LiveGeneration, AlphaEventReady);
      probeFuture.ignore();
      if (_disposed || _generation != gen) {
        await live.teardown('superseded');
        return;
      }
      _live = live;
      _attempt = 0;
      debugPrint('connection: gen $gen ready');
      _emit(
        ConnectionSnapshot(
          generation: gen,
          phase: ConnectionPhase.ready,
          // describe 已无 RPC 对应物:home 来自 ready 帧,其余字段给
          // 恒真占位(消费方仅剩 attachedSessions >= 0 的兜底判定)。
          describe: HostDescribeValue(
            version: 'alpha',
            cwd: '/',
            attachedSessions: 0,
            home: ready.home,
            canOpenPath: false,
          ),
        ),
      );
      live.watchInvalidations(
        (reason) => _invalidate(gen, reason, legErrors: const []),
      );
    } catch (e) {
      // 握手失败:WS 腿可能已开/在飞,拆掉退避重试。teardown 不阻塞
      // (WebSocket.close 的 future 在对端不完成挥手时可长期悬置,
      // 不能让它卡住退避重建)。
      unawaited(
        wsReadyFuture.then(
          (r) => r.$1.teardown('handshake failed'),
          onError: (Object _) {},
        ),
      );
      _invalidate(
        gen,
        'handshake failed: ' + e.toString(),
        legErrors: legErrors,
      );
      return;
    }
  }

  void _protocolError(Object e) {
    if (!_protocolErrors.isClosed) _protocolErrors.add(e);
  }

  void _invalidate(
    int gen,
    String reason, {
    List<Object> legErrors = const [],
  }) {
    if (_disposed || _generation != gen) return;
    // 诊断锚点(release 亦进 logcat `flutter` tag):代际失效原因是远程
    // 形态排障的唯一一手证据(2026-12-16 隧道 401/停更排障实锤缺位)。
    debugPrint(
      'connection: gen $gen invalidated: $reason'
      '${legErrors.isEmpty ? '' : ' legs=${legErrors.map((e) => e.toString()).join(' | ')}'}',
    );
    // 401:凭据被拒(cookie 失效/令牌吊销),退避重试没有意义 ——
    // 停循环等重新铸造(ApiClient 已重试过一次)或重新登录。
    if (_isAuthRejection(reason, legErrors)) {
      _authBlocked = true;
      _emit(
        ConnectionSnapshot(
          generation: gen,
          phase: ConnectionPhase.down,
          failureReason: 'unauthorized',
        ),
      );
      return;
    }
    _emit(
      ConnectionSnapshot(
        generation: gen,
        phase: ConnectionPhase.down,
        failureReason: reason,
      ),
    );
    final backoff = _nextBackoff();
    _retryTimer?.cancel();
    _retryTimer = Timer(backoff, _spawnGeneration);
  }

  /// 401 判定:任一腿的 CarrierError 带 httpStatus 401,或失败串/腿错误
  /// 里含 WS 升级 401(dart:io 的 WebSocketException 不携带状态码字段,
  /// 文本里带「HTTP status code: 401」—— 探测腿与 WS 腿谁先到都成立)。
  bool _isAuthRejection(String reason, List<Object> legErrors) {
    for (final e in legErrors) {
      if (e is CarrierError && e.httpStatus == 401) return true;
      if (e.toString().contains('HTTP status code: 401')) return true;
    }
    return reason.contains('http 401') ||
        reason.contains('HTTP status code: 401');
  }

  /// 测试钩子:模拟网络拔线 —— 主动关闭 socket(不通知服务端),
  /// 触发与真实断网相同的整代重建路径。生产代码不得调用。
  Future<void> debugDropDownlinks() async {
    await _live?._dropSocket();
  }

  // ── 逻辑流 API(follow 等;整代重建时各 handle 的 frames 被 close)─────

  int _streamSeq = 0;

  /// 开一条 session/follow 流(快照 + 追加事件)。消费方负责在代际翻转后
  /// 重开(订阅 snapshots;与旧「重连=上层重取」同纪律)。
  ///
  /// 追加事件同时合成为旧 MuxFrameSessionEvent 流入 muxFrames ——
  /// SessionStore/SubagentStore 的懒注册投递(只向已打开日志追加)照旧。
  AlphaStreamHandle<AlphaFollowFrame> openFollow(
    String sessionId, {
    int? maxMessages,
  }) {
    final live = _live;
    if (live == null) {
      return AlphaStreamHandle<AlphaFollowFrame>.closed();
    }
    final id = 'f${_streamSeq += 1}';
    final request = <String, dynamic>{
      'address': <String, dynamic>{'kind': 'session', 'sessionId': sessionId},
      // 见 [_kFollowActivate]。
      'activate': _kFollowActivate,
      if (maxMessages != null) 'maxMessages': maxMessages,
    };
    final handle = live.openStream<AlphaFollowFrame>(
      id,
      'session/follow',
      <String, dynamic>{
        'args': <String, dynamic>{'request': request},
      },
      decodeAlphaFollow,
    );
    live._watchers.add(
      handle.frames.listen(
        (frame) {
          if (frame is AlphaFollowEvent) {
            live._emitMux(
              MuxFrameSessionEvent(sessionId: sessionId, event: frame.event),
            );
          }
        },
        onError: (Object _) {
          // 错误由消费方句柄处理;合成订阅只吞掉,防未处理广播错误。
        },
      ),
    );
    return handle;
  }

  /// 开一条 subagent 地址的 session/follow 流(子会话实时增量;
  /// address = {kind:'subagent', parentSessionId, childSessionId, mode})。
  AlphaStreamHandle<AlphaFollowFrame> openFollowAddress(
    Map<String, dynamic> address, {
    int? maxMessages,
  }) {
    final live = _live;
    if (live == null) {
      return AlphaStreamHandle<AlphaFollowFrame>.closed();
    }
    final id = 'f${_streamSeq += 1}';
    final owner =
        (address['kind'] == 'subagent'
                ? address['childSessionId']
                : address['sessionId'])
            as String? ??
        '';
    final request = <String, dynamic>{
      'address': address,
      // 见 [_kFollowActivate]。
      'activate': _kFollowActivate,
      if (maxMessages != null) 'maxMessages': maxMessages,
    };
    final handle = live.openStream<AlphaFollowFrame>(
      id,
      'session/follow',
      <String, dynamic>{
        'args': <String, dynamic>{'request': request},
      },
      decodeAlphaFollow,
    );
    live._watchers.add(
      handle.frames.listen(
        (frame) {
          if (frame is AlphaFollowEvent) {
            live._emitMux(
              MuxFrameSessionEvent(sessionId: owner, event: frame.event),
            );
          }
        },
        onError: (Object _) {
          // 同上:错误由消费方句柄处理。
        },
      ),
    );
    return handle;
  }

  /// 开一条 workspace/follow 流(基线 + 增量)。
  AlphaStreamHandle<AlphaWorkspaceFrame> openWorkspaceFollow() {
    final live = _live;
    if (live == null) {
      return AlphaStreamHandle<AlphaWorkspaceFrame>.closed();
    }
    final id = 'w${_streamSeq += 1}';
    return live.openStream<AlphaWorkspaceFrame>(
      id,
      'workspace/follow',
      const <String, dynamic>{'args': <String, dynamic>{}},
      decodeAlphaWorkspace,
    );
  }

  /// 开一条 job/list 流(0.1.7-alpha.2:session/control baseline 不再带
  /// jobs,后台任务快照迁至 job/* 域;rows 帧整帧收敛,语义同旧 session/jobs)。
  /// 帧保持原始 Map(防御解析在 JobStore 侧)。
  AlphaStreamHandle<Map<String, dynamic>> openJobList(String sessionId) {
    final live = _live;
    if (live == null) {
      return AlphaStreamHandle<Map<String, dynamic>>.closed();
    }
    final id = 'jl${_streamSeq += 1}';
    return live.openStream<Map<String, dynamic>>(
      id,
      'job/list',
      <String, dynamic>{
        'args': <String, dynamic>{
          'request': <String, dynamic>{'sessionId': sessionId},
        },
      },
      (Object? v) => v is Map<String, dynamic> ? v : null,
    );
  }

  Duration _nextBackoff() {
    if (_attempt > 20) _attempt = 20;
    final ms = _initialBackoff.inMilliseconds * pow(2, _attempt).toInt();
    _attempt += 1;
    final capped = min(ms, _maxBackoff.inMilliseconds);
    return Duration(milliseconds: capped);
  }
}

/// 带 rpcId 的 mux 帧(rpcId 在信封层,payload 变体里没有)。
class AddressedMuxFrame {
  const AddressedMuxFrame({required this.rpcId, required this.frame});
  final String rpcId;
  final MuxFrame frame;
}

/// 一次代际的活体资源:remote.mux socket + 流路由 + 旧帧合成。
class _LiveGeneration {
  _LiveGeneration(
    this.generation,
    this._socket,
    this._muxSink,
    this._hostSink,
    this._addressedSink,
    this._waterfallCancelSink,
    this._activitySink,
    this._onProtocolError,
  ) {
    _readyCompleter = Completer<AlphaEventReady>();
  }

  final int generation;
  final RemoteMuxSocket _socket;
  final StreamController<MuxFrame> _muxSink;
  final StreamController<HostFrame> _hostSink;
  final StreamController<AddressedMuxFrame> _addressedSink;
  final StreamController<String> _waterfallCancelSink;
  final StreamController<AlphaActivity> _activitySink;
  final void Function(Object) _onProtocolError;

  late final Completer<AlphaEventReady> _readyCompleter;
  final _watchers = <StreamSubscription<void>>[];
  final _streams = <String, StreamController<Object?>>{};
  bool _tearingDown = false;

  /// 本代 $events clientId($events/result 应答回带)。
  String? clientId;

  /// 最近一次收到 remote.mux 帧的时刻(wake 活性探测的免打扰判定:
  /// 窗口内有帧 = 流式活跃 = 链路活着)。
  DateTime _lastFrameAt = DateTime.now();
  DateTime get lastFrameAt => _lastFrameAt;

  /// 握手:开 $events + session/control,等 ready 帧。
  Future<AlphaEventReady> awaitReady(Duration timeout) async {
    _socket.open('ev', r'$events', const <String, dynamic>{
      'args': <String, dynamic>{},
    });
    _socket.open('ctl', 'session/control', const <String, dynamic>{
      'args': <String, dynamic>{},
    });
    _watchers.add(_socket.frames.listen(_onFrame, onError: _onProtocolError));
    _watchers.add(
      _socket.done
          .then((_) {
            if (!_readyCompleter.isCompleted) {
              _readyCompleter.completeError(
                _socket.failure ?? const CarrierError('remote.mux closed'),
              );
            }
            _notify('remote.mux down');
          })
          .asStream()
          .listen((_) {}),
    );
    return _readyCompleter.future.timeout(
      timeout,
      onTimeout: () {
        throw CarrierError('events ready timeout');
      },
    );
  }

  void watchInvalidations(void Function(String reason) onInvalid) {
    _onInvalidated = onInvalid;
  }

  void Function(String reason)? _onInvalidated;

  void _notify(String reason) {
    if (_tearingDown) return;
    _onInvalidated?.call(reason);
  }

  void _onFrame(RemoteMuxFrame frame) {
    if (_tearingDown) return;
    _lastFrameAt = DateTime.now();
    switch (frame) {
      case RemoteMuxItem(:final streamId, :final value):
        if (streamId == 'ev') {
          _onEventItem(value);
        } else if (streamId == 'ctl') {
          _onControlItem(value);
        } else {
          final sink = _streams[streamId];
          if (sink != null && !sink.isClosed) sink.add(value);
        }
      case RemoteMuxStreamError(:final streamId, :final error):
        if (streamId == 'ev' || streamId == 'ctl') {
          // 握手腿的流错误 = 代际失效(host 拒绝/内部错)。
          final code = error['code'];
          _onProtocolError(
            CarrierError('stream $streamId error: ' + code.toString()),
          );
          _notify('stream $streamId error: ' + code.toString());
        } else {
          final sink = _streams[streamId];
          if (sink != null && !sink.isClosed) {
            // 业务码原样携带(store 侧折叠为 RpcBusinessError)。
            sink.addError(
              CarrierError(
                (error['code']?.toString() ?? 'stream-error') +
                    ':' +
                    (error['message']?.toString() ?? ''),
              ),
            );
          }
        }
      case RemoteMuxEnd(:final streamId):
        if (streamId == 'ev' || streamId == 'ctl') {
          _notify('stream $streamId ended');
        } else {
          final sink = _streams.remove(streamId);
          if (sink != null && !sink.isClosed) sink.close();
        }
    }
  }

  // ── $events 帧路由 + 旧帧合成 ─────────────────────────────────────────

  void _onEventItem(Object? value) {
    final decoded = decodeAlphaEvent(value);
    if (decoded == null) {
      _onProtocolError(const CarrierError(r'malformed $events frame'));
      return;
    }
    switch (decoded) {
      case AlphaEventReady(:final clientId):
        this.clientId = clientId;
        if (!_readyCompleter.isCompleted) {
          _readyCompleter.complete(decoded);
        }
      case AlphaEventEmit(:final event, :final args):
        _routeEmit(event, args);
      case AlphaEventWaterfall(
        :final event,
        :final eventId,
        :final agentId,
        :final request,
      ):
        _routeWaterfall(event, eventId, agentId, request);
      case AlphaEventCancel(:final eventId):
        if (!_waterfallCancelSink.isClosed) _waterfallCancelSink.add(eventId);
    }
  }

  void _routeEmit(String event, List<dynamic> args) {
    try {
      switch (event) {
        case 'api-session/added':
          final summary = args.isNotEmpty && args[0] is Map<String, dynamic>
              ? args[0] as Map<String, dynamic>
              : const <String, dynamic>{};
          _emitHost(
            HostFrameHostSessionAdded(
              sessionId: summary['sessionId'] as String? ?? '',
              blank: summary['blank'] as bool? ?? true,
              parentSessionId: summary['parentSessionId'] as String?,
              origin: summary['origin'] as String?,
              cwd: summary['cwd'] as String?,
              agentPreset: summary['agentPreset'] as String?,
            ),
          );
        case 'api-session/removed':
          _emitHost(
            HostFrameHostSessionRemoved(
              sessionId: args.isNotEmpty ? args[0].toString() : '',
            ),
          );
        case 'api-session/status':
          _emitHost(
            HostFrameHostSessionStatus(
              sessionId: args.isNotEmpty ? args[0].toString() : '',
              running: args.length > 1 && args[1] == true,
            ),
          );
        case 'api-session/error':
          _emitHost(
            HostFrameHostAgentError(
              sessionId: args.isNotEmpty ? args[0].toString() : '',
              message: args.length > 1 ? args[1].toString() : '',
            ),
          );
        case 'api-session/activity':
          if (!_activitySink.isClosed &&
              args.length >= 2 &&
              args[0] is String &&
              args[1] is num) {
            _activitySink.add(
              AlphaActivity(
                sessionId: args[0] as String,
                updatedAt: (args[1] as num).toDouble(),
              ),
            );
          }
        default:
          // settings/document-updated、credentials/reference-updated、
          // llm/adapters-updated、commands/change、agent-preset/selected、
          // cordis/*:旧 host/remote-event 同形(event + 位置参数)。
          _emitHost(HostFrameHostRemoteEvent(event: event, args: args));
      }
    } on Object catch (e) {
      _onProtocolError(CarrierError('emit $event synth: ' + e.toString()));
    }
  }

  void _routeWaterfall(
    String event,
    String eventId,
    String agentId,
    Map<String, dynamic> request,
  ) {
    try {
      // eventId 充当旧 rpcId(应答回显);agentId = 会话身份。
      switch (event) {
        case 'approval/request':
          final frame = MuxFrameApprovalRequested(
            sessionId: agentId,
            approvalId: eventId,
            toolName: request['toolName'] as String? ?? '',
            callId: request['callId'] as String?,
            reason: request['reason'] as String?,
          );
          _emitMux(frame);
          _emitAddressed(eventId, frame);
        case 'user-questions/request':
          final questions = request['questions'];
          final frame = MuxFrameQuestionRequested(
            sessionId: agentId,
            questions: [
              for (final q in questions is List ? questions : const <dynamic>[])
                if (q is Map<String, dynamic>) AskUserQuestionItem.fromJson(q),
            ],
          );
          _emitMux(frame);
          _emitAddressed(eventId, frame);
        default:
          _onProtocolError(CarrierError('unknown waterfall event ' + event));
      }
    } on Object catch (e) {
      _onProtocolError(CarrierError('waterfall $event synth: ' + e.toString()));
    }
  }

  // ── session/control 帧路由 + 旧 mux 帧合成 ────────────────────────────

  void _onControlItem(Object? value) {
    final decoded = decodeAlphaControl(value);
    if (decoded == null) {
      _onProtocolError(const CarrierError('malformed session/control frame'));
      return;
    }
    try {
      switch (decoded) {
        case AlphaControlBaseline(:final value):
          final queues = value['queues'];
          if (queues is Map<String, dynamic>) {
            queues.forEach((sid, items) {
              _emitMux(
                MuxFrameSessionQueue(
                  sessionId: sid,
                  items: [
                    for (final e in items is List ? items : const <dynamic>[])
                      if (e is Map<String, dynamic>) e,
                  ],
                ),
              );
            });
          }
          final jobs = value['jobs'];
          if (jobs is Map<String, dynamic>) {
            jobs.forEach((sid, list) {
              _emitMux(
                MuxFrameSessionJobs(
                  sessionId: sid,
                  jobs: [
                    for (final e in list is List ? list : const <dynamic>[])
                      if (e is Map<String, dynamic>) TaskView.fromJson(e),
                  ],
                ),
              );
            });
          }
          final projections = value['projections'];
          if (projections is Map<String, dynamic>) {
            projections.forEach((sid, perSession) {
              if (perSession is! Map<String, dynamic>) return;
              final asOf = perSession['asOfSeq'];
              final values = perSession['values'];
              if (asOf is num && values is Map<String, dynamic>) {
                values.forEach((key, v) {
                  _emitProjection(
                    sessionId: sid,
                    key: key,
                    value: v,
                    seq: asOf.toInt(),
                  );
                });
              }
            });
          }
        case AlphaControlQueue(:final sessionId, :final items):
          _emitMux(MuxFrameSessionQueue(sessionId: sessionId, items: items));
        case AlphaControlJobs(:final sessionId, :final jobs):
          _emitMux(
            MuxFrameSessionJobs(
              sessionId: sessionId,
              jobs: [for (final j in jobs) TaskView.fromJson(j)],
            ),
          );
        case AlphaControlProjection(
          :final sessionId,
          :final seq,
          :final changes,
        ):
          // dsh 0.2.2-alpha.2 起一帧携带同一事件改动的全部键:逐键下发
          // (同 seq),下游按键整值收敛 —— 与旧「一帧一键、同 seq 多帧」
          // 的可观测行为等价。
          for (final change in changes) {
            _emitProjection(
              sessionId: sessionId,
              key: change.key,
              value: change.value,
              seq: seq,
            );
          }
      }
    } on Object catch (e) {
      _onProtocolError(CarrierError('control synth: ' + e.toString()));
    }
  }

  /// 投影帧下发 + dsh 0.1.6-alpha.2 的 'inbox' 投影 → 旧 queue 帧合成。
  /// alpha.2 把 'queue' 控制帧退役(web 收件箱统一走持久 inbox 投影:
  /// `{'next-turn': [...], 'next-step': [...]}`),这里在合成层映射回旧
  /// MuxFrameSessionQueue(next-turn=queued、next-step=steering),item 形状
  /// 保持 {id, placement, message}(QueueDock 预览读 message.content,动作
  /// 用 id 打 session/updateQueue —— wire 语义未变)。整值收敛语义与旧
  /// queue 帧一致:每次投影更新整表替换,空 inbox 也发 = 清场。
  void _emitProjection({
    required String sessionId,
    required String key,
    required Object? value,
    required int seq,
  }) {
    _emitMux(
      MuxFrameSessionProjection(
        sessionId: sessionId,
        key: key,
        value: value,
        seq: seq,
      ),
    );
    if (key != 'inbox' || value is! Map<String, dynamic>) return;
    final items = <Map<String, dynamic>>[
      ..._inboxItems(value['next-turn'], 'queued'),
      ..._inboxItems(value['next-step'], 'steering'),
    ];
    _emitMux(MuxFrameSessionQueue(sessionId: sessionId, items: items));
  }

  static List<Map<String, dynamic>> _inboxItems(
    Object? list,
    String placement,
  ) {
    if (list is! List) return const [];
    return [
      for (final m in list)
        if (m is Map<String, dynamic> && m['id'] is String)
          <String, dynamic>{
            'id': m['id'],
            'placement': placement,
            'message': m,
          },
    ];
  }

  void _emitHost(HostFrame frame) {
    if (!_hostSink.isClosed) _hostSink.add(frame);
  }

  void _emitMux(MuxFrame frame) {
    if (!_muxSink.isClosed) _muxSink.add(frame);
    // control 合成帧同步进 addressed 流(InteractorStore 的队列消费走
    // addressedMuxFrames;rpcId 槽留空 —— 队列帧不可应答)。
    if (frame is MuxFrameSessionQueue || frame is MuxFrameSessionJobs) {
      _emitAddressed('', frame);
    }
  }

  void _emitAddressed(String rpcId, MuxFrame frame) {
    if (!_addressedSink.isClosed) {
      _addressedSink.add(AddressedMuxFrame(rpcId: rpcId, frame: frame));
    }
  }

  // ── 逻辑流句柄 ────────────────────────────────────────────────────────

  AlphaStreamHandle<T> openStream<T>(
    String streamId,
    String endpoint,
    Map<String, dynamic> payload,
    T? Function(Object?) decode,
  ) {
    // broadcast:控制器内部(follow 事件合成)与消费方句柄各自订阅。
    final controller = StreamController<Object?>.broadcast();
    _streams[streamId] = controller;
    _socket.open(streamId, endpoint, payload);
    return AlphaStreamHandle<T>(
      streamId: streamId,
      frames: controller.stream.map((v) {
        final decoded = decode(v);
        if (decoded == null) {
          throw CarrierError('malformed $endpoint frame');
        }
        return decoded;
      }),
      onCancel: _cancelStream,
    );
  }

  void _cancelStream(String streamId) {
    final sink = _streams.remove(streamId);
    sink?.close();
    _socket.cancel(streamId);
  }

  /// 只关 socket、不动订阅:watchInvalidations 会照常触发代际翻转。
  Future<void> _dropSocket() async {
    await _socket.close();
  }

  Future<void> teardown(String reason) async {
    if (_tearingDown) return;
    _tearingDown = true;
    for (final w in _watchers) {
      await w.cancel();
    }
    _watchers.clear();
    for (final sink in _streams.values) {
      if (!sink.isClosed) await sink.close();
    }
    _streams.clear();
    await _socket.close();
  }
}
