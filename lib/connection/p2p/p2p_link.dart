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
      case SignalCandidate(:final sid, :final candidate):
        if (_session != null) {
          unawaited(_session!.addRemoteCandidate(candidate));
        }
      case SignalBye():
        // 对端断开会话:通道随之关闭,代理清账;信令仍在,等下一次 connect。
        _dropSession('peer bye');
      case SignalServerError():
        // host-offline 等:信令层已退避重发 connect;状态回落 signaling。
        _emit(P2pState(P2pPhase.signaling, detail: 'gateway: host-offline'));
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
    unawaited(session.answer(offerSdp, _iceServers));
    VstreamChannel channel;
    try {
      channel = await session.channel.timeout(const Duration(seconds: 30));
    } on Object {
      if (_disposed || gen != _sessionGen || !identical(_session, session)) return;
      _emit(const P2pState(P2pPhase.down, detail: 'datachannel 超时/失败'));
      if (identical(_session, session)) {
        _session = null;
        unawaited(session.close());
      }
      return;
    }
    if (_disposed || gen != _sessionGen || !identical(_session, session)) {
      unawaited(session.close());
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
    await session?.close();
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
    unawaited(session?.close());
    await _signal.dispose();
    await proxy.dispose();
    await _states.close();
  }
}
