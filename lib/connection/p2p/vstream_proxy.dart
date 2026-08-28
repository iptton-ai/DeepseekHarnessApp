// vstream 本地回环代理(DSH-REMOTE P2P 协议 v1 §2 手机侧):
//
//   App(HttpClient/WS,零改动)──TCP──→ ServerSocket(127.0.0.1:P)
//        每条 accepted 连接 = 一条 vstream(OPEN→DATA*→CLOSE)
//        VstreamChannel(抽象)= WebRTC DataChannel(测试注入假通道)
//
// 端口在 P2pLink 生命周期内恒定:DataChannel 断开只杀死桥接流(应用侧
// 双 WS/HTTP 随之报错,由 ConnectionController 既有退避重建自愈),代理
// 本身不换端口 → 上层 baseUri 无需变化。
//
// 语法与协议见 vstream_codec.dart;架构结论见 PROGRESS.md 2026-08-28 条。
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:singleman/connection/p2p/vstream_codec.dart';

/// DataChannel 侧最小抽象(真实实现包 flutter_webrtc DataChannel;测试用
/// 内存假件)。send = 单条 ordered+reliable binary message。
abstract class VstreamChannel {
  bool get isOpen;
  void send(Uint8List bytes);
  Stream<Uint8List> get messages;
  Stream<void> get closed;
}

/// 一条桥接中的虚拟流:本地 TCP socket + 对端 sid。
class _BridgedStream {
  _BridgedStream(this.sid, this.socket);
  final int sid;
  final Socket socket;
  bool remoteClosed = false; // 收到对端 CLOSE/通道死亡 → 不再向 dc 发送
}

/// 本地回环代理。bind 后 [attach] 接入(重连后可再 attach 新通道替换旧的);
/// baseUri 恒定,dispose 才释放端口。
class VstreamProxy {
  VstreamProxy._(this._server, this._acceptTimeout) {
    _startAccepting();
  }

  final ServerSocket _server;
  final Duration _acceptTimeout;

  final _demuxer = VstreamDemuxer();
  final _bridged = <int, _BridgedStream>{};
  final _pending = <Socket>{};
  StreamSubscription<Uint8List>? _channelSub;
  StreamSubscription<void>? _channelClosedSub;
  StreamSubscription<Socket>? _acceptSub;
  VstreamChannel? _channel;
  int _nextSid = 0;
  bool _disposed = false;

  /// 绑定回环端口(默认 ephemeral)。
  static Future<VstreamProxy> bind({
    int port = 0,
    Duration acceptTimeout = const Duration(seconds: 15),
  }) async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, port);
    return VstreamProxy._(server, acceptTimeout);
  }

  /// App 侧 baseUri(HttpClient/WS 直接连这里;Host 头天然 loopback)。
  Uri get base => Uri.parse('http://127.0.0.1:${_server.port}');

  int get port => _server.port;

  /// 当前桥接流数(观测口)。
  int get streamCount => _bridged.length;

  /// 接入 DataChannel。重复调用 = 重连后的新通道替换(旧通道的流已随
  /// 通道死亡清理)。通道未就绪期间 accepted 的连接会挂起到
  /// [_acceptTimeout] 或通道打开。
  void attach(VstreamChannel channel) {
    if (_disposed) return;
    _detachChannel();
    _channel = channel;
    _channelSub = channel.messages.listen(_onChannelBytes);
    _channelClosedSub = channel.closed.listen((_) => _onChannelGone(channel));
    if (channel.isOpen) _flushPending();
  }

  Future<void> dispose() async {
    _disposed = true;
    _detachChannel();
    await _acceptSub?.cancel();
    _acceptSub = null;
    for (final s in _bridged.values) {
      _kill(s, notifyRemote: false);
    }
    _bridged.clear();
    for (final s in _pending) {
      s.destroy();
    }
    _pending.clear();
    await _server.close();
  }

  void _detachChannel() {
    _channelSub?.cancel();
    _channelClosedSub?.cancel();
    _channelSub = null;
    _channelClosedSub = null;
    _channel = null;
  }

  // ── 本地 TCP 侧 ────────────────────────────────────────────────────────

  void _startAccepting() {
    _acceptSub = _server.listen((socket) {
      if (_disposed) {
        socket.destroy();
        return;
      }
      _pending.add(socket);
      Timer(_acceptTimeout, () {
        if (_pending.remove(socket)) {
          // 通道迟迟未就绪:放弃这条连接(应用侧表现为连接被拒/超时)。
          socket.destroy();
        }
      });
      final channel = _channel;
      if (channel != null && channel.isOpen) {
        _openStream(channel, socket);
      }
    });
  }

  void _openStream(VstreamChannel channel, Socket socket) {
    if (!_pending.remove(socket)) {
      // 超时定时器已放弃它(destroy 已排队)——不再桥接。
      return;
    }
    final sid = ++_nextSid;
    final bridged = _BridgedStream(sid, socket);
    _bridged[sid] = bridged;
    channel.send(encodeVstreamFrame(VstreamFrame(sid: sid, op: VstreamOp.open)));
    socket.listen(
      (data) {
        final c = _channel;
        if (c == null || !c.isOpen || bridged.remoteClosed) return;
        for (final chunk in splitDataPayload(data)) {
          c.send(encodeVstreamFrame(VstreamFrame(sid: sid, op: VstreamOp.data, payload: chunk)));
        }
      },
      onDone: () {
        _bridged.remove(sid);
        _sendClose(channel, sid);
      },
      onError: (_) {
        _bridged.remove(sid);
        _sendClose(channel, sid);
      },
      cancelOnError: true,
    );
  }

  void _sendClose(VstreamChannel channel, int sid) {
    if (!channel.isOpen) return;
    channel.send(
        encodeVstreamFrame(VstreamFrame(sid: sid, op: VstreamOp.close)));
  }

  void _kill(_BridgedStream s, {required bool notifyRemote}) {
    final channel = _channel;
    if (notifyRemote && channel != null && channel.isOpen && !s.remoteClosed) {
      _sendClose(channel, s.sid);
    }
    s.socket.destroy();
  }

  // ── DataChannel 侧 ─────────────────────────────────────────────────────

  void _onChannelBytes(Uint8List bytes) {
    _demuxer.add(bytes);
    for (final frame in _demuxer.frames) {
      switch (frame.op) {
        case VstreamOp.data:
          _bridged[frame.sid]?.socket.add(frame.payload);
        case VstreamOp.close:
          final s = _bridged.remove(frame.sid);
          if (s != null) {
            s.remoteClosed = true;
            // 先冲刷已排队字节再断,防响应被 destroy 截断。
            s.socket.flush().then((_) => s.socket.destroy());
          }
        case VstreamOp.open:
        case VstreamOp.ping:
          break; // Mac 侧不发起流;PING 忽略(协议 §2)
      }
    }
    _demuxer.frames.clear();
  }

  void _onChannelGone(VstreamChannel channel) {
    // 只处理「当前」通道的死亡:会话更替时旧通道的 close 事件迟到,
    // 不得误杀新会话的桥接流。
    if (!identical(channel, _channel)) return;
    // 通道死亡:全部桥接流立即杀死(应用侧 socket 断 → 控制器代际重建);
    // pending 队列保留到 accept 超时,等新通道 attach 后继续服务。
    for (final s in _bridged.values) {
      _kill(s, notifyRemote: false);
    }
    _bridged.clear();
  }

  void _flushPending() {
    final channel = _channel;
    if (channel == null || !channel.isOpen) return;
    for (final socket in _pending.toList()) {
      _openStream(channel, socket);
    }
  }
}
