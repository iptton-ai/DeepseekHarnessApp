// 内存假 DataChannel(成对互联)+ 假 Mac 侧 HTTP echo:vstream 代理与
// P2pLink 测试共用。
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:singleman/connection/p2p/vstream_codec.dart';
import 'package:singleman/connection/p2p/vstream_proxy.dart';

/// 内存 DataChannel:成对互联(a.send → b 的 messages,反之亦然)。
class FakeChannel implements VstreamChannel {
  final _incoming = StreamController<Uint8List>.broadcast();
  final _closed = StreamController<void>.broadcast();
  FakeChannel? _peer;
  bool open = true;
  final sentLog = <Uint8List>[];

  static (FakeChannel, FakeChannel) pair() {
    final a = FakeChannel._();
    final b = FakeChannel._();
    a._peer = b;
    b._peer = a;
    return (a, b);
  }

  FakeChannel._();

  @override
  bool get isOpen => open;

  @override
  void send(Uint8List bytes) {
    sentLog.add(bytes);
    _peer?._incoming.add(bytes);
  }

  @override
  Stream<Uint8List> get messages => _incoming.stream;

  @override
  Stream<void> get closed => _closed.stream;

  void die() {
    open = false;
    _closed.add(null);
  }
}

/// 假 Mac 侧 HTTP echo:每个 sid 独立累积请求(头 + content-length 长度的
/// body),收齐后回 `HTTP/1.1 200 OK` + echo body + CLOSE。
class FakeMacHttp {
  final demuxer = VstreamDemuxer();
  final openSids = <int>[];
  final _pending = <int, List<int>>{};
  final FakeChannel mac;

  FakeMacHttp(this.mac) {
    mac.messages.listen(_onBytes);
  }

  void _onBytes(Uint8List bytes) {
    demuxer.add(bytes);
    for (final f in demuxer.frames) {
      switch (f.op) {
        case VstreamOp.open:
          openSids.add(f.sid);
        case VstreamOp.data:
          final acc = _pending.putIfAbsent(f.sid, () => <int>[]);
          acc.addAll(f.payload);
          _maybeRespond(f.sid, acc);
        case VstreamOp.close:
          _pending.remove(f.sid);
        case VstreamOp.ping:
          break;
      }
    }
    demuxer.frames.clear();
  }

  void _maybeRespond(int sid, List<int> acc) {
    final headEnd = _findHeadEnd(acc);
    if (headEnd < 0) return;
    final head = latin1.decode(acc.sublist(0, headEnd));
    final lenMatch =
        RegExp(r'content-length:\s*(\d+)', caseSensitive: false).firstMatch(head);
    final contentLength = int.parse(lenMatch?.group(1) ?? '0');
    final total = headEnd + contentLength;
    if (acc.length < total) return;
    // echo 整段请求字节(头+body),测试断言请求行/头可达对端。
    final body = acc.sublist(0, total);
    final headBack =
        'HTTP/1.1 200 OK\r\ncontent-type: text/plain\r\ncontent-length: ${body.length}\r\n\r\n';
    final payload = <int>[...latin1.encode(headBack), ...body];
    for (final chunk in splitDataPayload(payload)) {
      mac.send(encodeVstreamFrame(VstreamFrame(sid: sid, op: VstreamOp.data, payload: chunk)));
    }
    _pending.remove(sid);
    mac.send(encodeVstreamFrame(VstreamFrame(sid: sid, op: VstreamOp.close)));
  }

  static int _findHeadEnd(List<int> acc) {
    for (var i = 0; i + 3 < acc.length; i++) {
      if (acc[i] == 0x0D &&
          acc[i + 1] == 0x0A &&
          acc[i + 2] == 0x0D &&
          acc[i + 3] == 0x0A) {
        return i + 4;
      }
    }
    return -1;
  }
}

