// vstream 帧编解码(DSH-REMOTE P2P 协议 v1 §2;规范见 dsh-mobile PROTOCOL.md)。
//
// DataChannel `dsh`(ordered + reliable)上跑虚拟字节流:二进制帧帧头 10 字节,
// payload 从偏移 10 起。发送侧自行把业务字节按 ≤16KB 分片成 DATA 帧
// (SCTP 舒适区间)。本文件纯 Dart(不 import Flutter)—— 便于 bin 探针与
// 单测直接复用。
import 'dart:typed_data';

/// 帧头魔数(u8)。
const int kVstreamMagic = 0xD5;

/// 帧头字节数。
const int kVstreamHeaderBytes = 10;

/// DATA 帧 payload 上限(发送侧分片单位)。
const int kVstreamMaxDataPayload = 16 * 1024;

/// 帧 cmd(u8)。
abstract final class VstreamOp {
  /// 打开一条虚拟流(payload 空)。发起侧自分配 sid(手机/Mac 各自递增,
  /// 帧方向已区分归属,无冲突)。
  static const int open = 1;

  /// 流上业务字节(payload ≤ [kVstreamMaxDataPayload])。
  static const int data = 2;

  /// 关闭流(对端断开/TCP 断时由持有侧发出)。
  static const int close = 3;

  /// 保活(接收方忽略)。
  static const int ping = 4;
}

/// 一条 vstream 帧。
class VstreamFrame {
  const VstreamFrame({required this.sid, required this.op, this.payload = const []});

  final int sid;
  final int op;
  final List<int> payload;

  @override
  String toString() =>
      'VstreamFrame(sid=$sid, op=$op, len=${payload.length})';
}

/// 编码单帧。payload 长度不做裁剪 —— >16KB 的分片是发送方职责
/// ([splitDataPayload]),这里只按协议摆位。
Uint8List encodeVstreamFrame(VstreamFrame frame) {
  final out = Uint8List(kVstreamHeaderBytes + frame.payload.length);
  final h = ByteData.sublistView(out);
  h.setUint8(0, kVstreamMagic);
  h.setUint32(1, frame.sid, Endian.big);
  h.setUint8(5, frame.op);
  h.setUint32(6, frame.payload.length, Endian.big);
  out.setAll(kVstreamHeaderBytes, frame.payload);
  return out;
}

/// 业务字节 → ≤16KB 的 DATA payload 序列(空字节序列 → 单个空分片,
/// 保证零字节 DATA 帧也可见 —— 桥接层用它表达「流方向有数据边界」)。
List<Uint8List> splitDataPayload(List<int> bytes) {
  if (bytes.isEmpty) return const <Uint8List>[];
  final chunks = <Uint8List>[];
  for (var off = 0; off < bytes.length; off += kVstreamMaxDataPayload) {
    final end = (off + kVstreamMaxDataPayload) < bytes.length
        ? off + kVstreamMaxDataPayload
        : bytes.length;
    chunks.add(Uint8List.fromList(bytes.sublist(off, end)));
  }
  return chunks;
}

/// 流式解帧器:喂任意分块的字节(单条 DataChannel message 或其碎片),
/// 吐完整帧。SCTP 保消息边界,正常情况一喂一帧;这里仍按字节流缓冲 +
/// 魔数重同步 —— 对端实现缺陷/未来协议改动不至撕裂整条会话。
class VstreamDemuxer {
  /// 未解析字节累积(跨 add 保序;单帧 ≤16KB+10,sublist 拷贝开销可忽略)。
  final List<int> _acc = <int>[];

  /// 已解析待取的帧。
  final frames = <VstreamFrame>[];

  /// 累计丢弃的无法解析字节(观测口;正常恒 0)。
  int droppedBytes = 0;

  /// 喂一段字节,解析出的帧追加进 [frames]。
  void add(List<int> bytes) {
    _acc.addAll(bytes);
    var pos = 0;
    while (_acc.length - pos >= kVstreamHeaderBytes) {
      if (_acc[pos] != kVstreamMagic) {
        // 魔数不对:丢一字节重同步(协议纪律:畸形不杀会话)。
        pos += 1;
        droppedBytes += 1;
        continue;
      }
      int u32(int at) =>
          (_acc[pos + at] << 24) |
          (_acc[pos + at + 1] << 16) |
          (_acc[pos + at + 2] << 8) |
          _acc[pos + at + 3];
      final sid = u32(1);
      final op = _acc[pos + 5];
      final len = u32(6);
      // len 上限防护:正常 DATA ≤16KB;超界视为伪帧,丢字节重同步。
      if (len > (1 << 24)) {
        pos += 1;
        droppedBytes += 1;
        continue;
      }
      if (_acc.length - pos < kVstreamHeaderBytes + len) break;
      frames.add(VstreamFrame(
        sid: sid,
        op: op,
        payload: Uint8List.fromList(
            _acc.sublist(pos + kVstreamHeaderBytes, pos + kVstreamHeaderBytes + len)),
      ));
      pos += kVstreamHeaderBytes + len;
    }
    if (pos > 0) _acc.removeRange(0, pos);
  }
}
