// RtcSession 的 flutter_webrtc 实现(iOS/Android/桌面/OHOS 由平台插件分发;
// OHOS 走 tool/pubspec_overrides.ohos.yaml 的 fluttertpc fork)。
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'package:singleman/connection/p2p/rtc_session.dart';
import 'package:singleman/connection/p2p/vstream_proxy.dart';

/// DataChannel 桥(flutter_webrtc RTCDataChannel → VstreamChannel)。
class _FlutterChannel implements VstreamChannel {
  _FlutterChannel(this._dc) {
    _sub = _dc.messageStream.listen((m) {
      if (m.binary && !_messages.isClosed) {
        _messages.add(m.binary as Uint8List);
      }
    }, onDone: _markClosed, onError: (_) => _markClosed());
    _stateSub = _dc.onDataChannelState.listen((state) {
      if (state == RTCDataChannelState.RTCDataChannelClosed) _markClosed();
    });
  }

  final RTCDataChannel _dc;
  final _messages = StreamController<Uint8List>.broadcast();
  final _closedCtrl = StreamController<void>.broadcast();
  late final StreamSubscription<dynamic> _sub;
  late final StreamSubscription<RTCDataChannelState> _stateSub;
  bool _closed = false;

  @override
  bool get isOpen =>
      !_closed && _dc.state == RTCDataChannelState.RTCDataChannelOpen;

  @override
  void send(Uint8List bytes) {
    _dc.send(RTCDataChannelMessage(binary: bytes));
  }

  @override
  Stream<Uint8List> get messages => _messages.stream;

  @override
  Stream<void> get closed => _closedCtrl.stream;

  void _markClosed() {
    if (_closed) return;
    _closed = true;
    _sub.cancel();
    _stateSub.cancel();
    _messages.close();
    _closedCtrl.add(null);
    _closedCtrl.close();
  }

  Future<void> dispose() => _dc.close();
}

/// flutter_webrtc answerer。
class FlutterRtcSession implements RtcSession {
  FlutterRtcSession({
    required void Function(String sdp) onAnswer,
    required void Function(Map<String, dynamic> candidate) onLocalCandidate,
  })  : _onAnswer = onAnswer,
        _onLocalCandidate = onLocalCandidate;

  final void Function(String sdp) _onAnswer;
  final void Function(Map<String, dynamic> candidate) _onLocalCandidate;

  RTCPeerConnection? _pc;
  _FlutterChannel? _channel;
  final _channelReady = Completer<VstreamChannel>();
  final _pendingRemote = <Map<String, dynamic>>[];
  bool _remoteSet = false;
  bool _closed = false;

  @override
  Future<VstreamChannel> get channel => _channelReady.future;

  @override
  Future<void> answer(
      String offerSdp, List<Map<String, dynamic>> iceServers) async {
    final pc = await createPeerConnection(RTCConfiguration(
      iceServers: [
        for (final s in iceServers)
          RTCIceServer(
            urls: s['urls'] is List
                ? List<String>.from(s['urls'] as List)
                : <String>[s['urls'] as String? ?? ''],
            username: s['username'] as String?,
            credential: s['credential'] as String?,
          ),
      ],
    ));
    if (_closed) {
      await pc.close();
      return;
    }
    _pc = pc;
    pc.onIceCandidate = (c) {
      _onLocalCandidate(<String, dynamic>{
        'candidate': c.candidate,
        'sdpMid': c.sdpMid,
        'sdpMLineIndex': c.sdpMLineIndex,
      });
    };
    pc.onDataChannel = (dc) {
      if (_channel != null) return; // 协议只建一条(dsh)
      _bindChannel(dc);
    };
    await pc.setRemoteDescription(RTCSessionDescription(offerSdp, 'offer'));
    _remoteSet = true;
    final answer = await pc.createAnswer(<String, dynamic>{
      'offerToReceiveAudio': 0,
      'offerToReceiveVideo': 0,
    });
    await pc.setLocalDescription(answer);
    final local = await pc.getLocalDescription();
    _onAnswer(local?.sdp ?? '');
    for (final c in List<Map<String, dynamic>>.from(_pendingRemote)) {
      await _applyRemote(c);
    }
    _pendingRemote.clear();
  }

  @override
  Future<void> addRemoteCandidate(Map<String, dynamic> candidate) async {
    if (_closed) return;
    if (!_remoteSet) {
      _pendingRemote.add(candidate);
      return;
    }
    await _applyRemote(candidate);
  }

  Future<void> _applyRemote(Map<String, dynamic> candidate) async {
    await _pc?.addIceCandidate(RTCIceCandidate(
      candidate['candidate'] as String?,
      candidate['sdpMid'] as String?,
      (candidate['sdpMLineIndex'] as num?)?.toInt(),
    ));
  }

  void _bindChannel(RTCDataChannel dc) {
    final channel = _FlutterChannel(dc);
    _channel = channel;
    if (!_channelReady.isCompleted) _channelReady.complete(channel);
  }

  @override
  Future<void> close() async {
    _closed = true;
    if (!_channelReady.isCompleted) {
      _channelReady.completeError(StateError('rtc session closed before channel'));
    }
    await _channel?.dispose();
    await _pc?.close();
    _pc = null;
  }
}
