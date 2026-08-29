// P2pLink — 手机侧 P2P 链路编排:信令 + WebRTC answerer + 本地回环代理。
//
//   SignalClient(信令)──offer──→ RtcSession(answer)──DataChannel──→ VstreamProxy
//                                                                        ↑
//                                              ConnectionController/ApiClient(零改动)
//
// 生命周期语义(与整代重装架构对齐):
// - start() 即绑定本地端口并常驻;baseUri 恒定 → 上层对"隧道是否在线"无感,
//   未就绪期间的表现就是握手失败 → 控制器退避重试
// - 每个 offer 建新 RtcSession(旧会话关闭);DataChannel 打开 → attach 代理
// - 通道死亡:代理杀桥接流(应用侧断线重连),信令重连后拿新 offer 重建
// - 信令被拒(令牌吊销):P2pPhase.rejected 终态 —— 上层须回配对页
import 'dart:async';

import 'package:singleman/connection/p2p/rtc_session.dart';
import 'package:singleman/connection/p2p/signal_client.dart';
import 'package:singleman/connection/p2p/vstream_proxy.dart';

export 'package:singleman/connection/p2p/rtc_session.dart' show RtcSessionFactory;

/// 链路状态(设置页/连接门卫的「移动接入」状态条数据源)。
enum P2pPhase { connecting, signaling, tunnelUp, down, rejected, disposed }

class P2pState {
  const P2pState(this.phase, {this.detail});
  final P2pPhase phase;
  final String? detail;
  @override
  String toString() => 'P2pState($phase${detail == null ? '' : ': $detail'})';
}

/// 原生 close 兜底:flutter_webrtc 插件通道对已死会话/OHOS fork API 漂移会
/// 同步 throw,不吞就是未处理 zone 异常(71eb747 实证此类异常撕裂链路循环)。
/// 关闭路径上的失败没有可上报的状态,静默即可。
Future<void> _closeQuietly(RtcSession? session) async {
  if (session == null) return;
  try {
    await session.close();
  } on Object {
    // 已在关闭/原生面已死。
  }
}

class P2pLink {
  P2pLink._({
    required this.proxy,
    required SignalClient signal,
    required RtcSessionFactory rtc,
  })  : _signal = signal,
        _rtc = rtc;

  /// 代理由调用方 bind 后注入(测试可注入假端口);baseUri 恒定。
  final VstreamProxy proxy;
  final SignalClient _signal;
  final RtcSessionFactory _rtc;

  final _states = StreamController<P2pState>.broadcast();
  StreamSubscription<SignalState>? _signalSub;
  StreamSubscription<SignalEvent>? _eventsSub;
  StreamSubscription<void>? _channelClosedSub;

  RtcSession? _session;
  int _sessionGen = 0;
  List<Map<String, dynamic>> _iceServers = const <Map<String, dynamic>>[];
  bool _disposed = false;

  /// App 侧业务 baseUri(http://127.0.0.1:<port>;恒定)。
  Uri get proxyBase => proxy.base;

  Stream<P2pState> get states => _states.stream;

  /// 绑定代理并启动信令。返回业务 baseUri。
  static Future<P2pLink> start({
    required Uri gatewayBase,
    required String? Function() token,
    required RtcSessionFactory rtc,
    VstreamProxy? proxy,
  }) async {
    final p = proxy ?? await VstreamProxy.bind();
    final link = P2pLink._(
      proxy: p,
      signal: SignalClient(gatewayBase: gatewayBase, token: token),
      rtc: rtc,
    );
    link._start();
    return link;
  }

  void _start() {
    _signalSub = _signal.states.listen((s) {
      switch (s.phase) {
        case SignalPhase.connected:
          _emit(P2pState(P2pPhase.signaling));
        case SignalPhase.rejected:
          _emit(P2pState(P2pPhase.rejected, detail: s.detail));
        case SignalPhase.connecting:
        case SignalPhase.idle:
        case SignalPhase.disposed:
          break;
      }
    });
    _eventsSub = _signal.events.listen(_onSignalEvent);
    _signal.start();
  }

  // ── 本地 TCP 侧:桥接全在 VstreamProxy 内,无额外逻辑 ──────────────────

  void _emit(P2pState s) {
    if (!_states.isClosed) _states.add(s);
  }

  void _onSignalEvent(SignalEvent e) {
    if (_disposed) return;
    switch (e) {
      case SignalAck(:final iceServers):
        if (iceServers.isNotEmpty) _iceServers = iceServers;
      case SignalOffer(:final sid, :final sdp):
        _answerOffer(sid, sdp);
      case SignalCandidate(:final candidate):
        if (_session != null) {
          // 候选注入同属原生面:畸形候选/会话已死只丢这一条,由 ICE 重启
          // 或宿主侧重发 offer 自愈,不撕链路。
          unawaited(_addCandidateQuiet(_session!, candidate));
        }
      case SignalBye():
        // 对端断开会话:通道随之关闭,代理清账;信令仍在,等下一次 connect。
        _dropSession('peer bye');
      case SignalServerError():
        // host-offline 等:信令层已退避重发 connect;状态回落 signaling。
        _emit(P2pState(P2pPhase.signaling, detail: 'gateway: host-offline'));
    }
  }

  Future<void> _addCandidateQuiet(
      RtcSession session, Map<String, dynamic> candidate) async {
    try {
      await session.addRemoteCandidate(candidate);
    } on Object {
      // 见调用点注释。
    }
  }

  Future<void> _answerOffer(String sid, String offerSdp) async {
    final gen = ++_sessionGen;
    await _dropSession('superseded');
    if (_disposed || gen != _sessionGen) return;
    var session = _rtc(
      onAnswer: (sdp) => _signal.sendAnswer(sid, sdp),
      onLocalCandidate: (c) => _signal.sendCandidate(sid, c),
    );
    _session = session;
    // answer 是原生长链路(畸形 SDP/OHOS fork API 漂移会 throw)—— 旧实现
    // 裸 unawaited,炸错即 zone 未处理异常且不发 down 态,只能干等 30s
    // channel 超时。失败收口 = down 态 + 关会话(与 channel 超时同款)。
    unawaited(session.answer(offerSdp, _iceServers).then(
      (void _) {},
      onError: (Object e) {
        if (_disposed || gen != _sessionGen || !identical(_session, session)) {
          return;
        }
        _session = null;
        _emit(P2pState(P2pPhase.down, detail: 'answer 失败: $e'));
        unawaited(_closeQuietly(session));
      },
    ));
    VstreamChannel channel;
    try {
      channel = await session.channel.timeout(const Duration(seconds: 30));
    } on Object {
      if (_disposed || gen != _sessionGen || !identical(_session, session)) return;
      _emit(const P2pState(P2pPhase.down, detail: 'datachannel 超时/失败'));
      if (identical(_session, session)) {
        _session = null;
        unawaited(_closeQuietly(session));
      }
      return;
    }
    if (_disposed || gen != _sessionGen || !identical(_session, session)) {
      unawaited(_closeQuietly(session));
      return;
    }
    proxy.attach(channel);
    _channelClosedSub?.cancel();
    _channelClosedSub = channel.closed.listen((_) {
      if (!identical(_session, session)) return;
      _emit(const P2pState(P2pPhase.down, detail: 'datachannel closed'));
    });
    _emit(const P2pState(P2pPhase.tunnelUp));
  }

  Future<void> _dropSession(String reason) async {
    final session = _session;
    _session = null;
    await _channelClosedSub?.cancel();
    _channelClosedSub = null;
    await _closeQuietly(session);
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _sessionGen += 1;
    _emit(const P2pState(P2pPhase.disposed));
    await _signalSub?.cancel();
    await _eventsSub?.cancel();
    await _channelClosedSub?.cancel();
    final session = _session;
    _session = null;
    unawaited(_closeQuietly(session));
    await _signal.dispose();
    await proxy.dispose();
    await _states.close();
  }
}
