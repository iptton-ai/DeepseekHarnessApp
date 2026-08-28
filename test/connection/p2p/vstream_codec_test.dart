// vstream 帧编解码单测:编码摆位 / 16KB 分片 / 流式解帧(任意分块 + 重同步)。
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/p2p/vstream_codec.dart';

void main() {
  test('编码摆位:magic/sid/cmd/len/payload 按 10 字节帧头', () {
    final out = encodeVstreamFrame(
        const VstreamFrame(sid: 0x01020304, op: VstreamOp.data, payload: [1, 2, 3]));
    expect(out.length, 13);
    expect(out[0], 0xD5);
    expect(ByteData.sublistView(out).getUint32(1, Endian.big), 0x01020304);
    expect(out[5], VstreamOp.data);
    expect(ByteData.sublistView(out).getUint32(6, Endian.big), 3);
    expect(out.sublist(10), [1, 2, 3]);
  });

  test('splitDataPayload:16KB 分片,空输入返回空列表(不发空 DATA)', () {
    expect(splitDataPayload(const []), isEmpty);
    final bytes = List<int>.generate(kVstreamMaxDataPayload * 2 + 5, (i) => i & 0xff);
    final chunks = splitDataPayload(bytes);
    expect(chunks.length, 3);
    expect(chunks[0].length, kVstreamMaxDataPayload);
    expect(chunks[1].length, kVstreamMaxDataPayload);
    expect(chunks[2].length, 5);
    expect(chunks.expand((c) => c), bytes);
  });

  test('解帧:单块喂入还原 OPEN/DATA/CLOSE', () {
    final d = VstreamDemuxer();
    d.add(encodeVstreamFrame(const VstreamFrame(sid: 7, op: VstreamOp.open)));
    d.add(encodeVstreamFrame(const VstreamFrame(sid: 7, op: VstreamOp.data, payload: [9, 9])));
    d.add(encodeVstreamFrame(const VstreamFrame(sid: 7, op: VstreamOp.close)));
    expect(d.frames.length, 3);
    expect(d.frames[0].op, VstreamOp.open);
    expect(d.frames[1].payload, [9, 9]);
    expect(d.frames[2].op, VstreamOp.close);
    expect(d.droppedBytes, 0);
  });

  test('解帧:任意字节分块(碎片喂入)仍还原帧序列', () {
    final all = <int>[
      ...encodeVstreamFrame(const VstreamFrame(sid: 1, op: VstreamOp.open)),
      ...encodeVstreamFrame(
          VstreamFrame(sid: 1, op: VstreamOp.data, payload: List.filled(40, 0xAB))),
      ...encodeVstreamFrame(const VstreamFrame(sid: 2, op: VstreamOp.open)),
    ];
    final d = VstreamDemuxer();
    // 逐字节喂入(最碎形态)。
    for (final b in all) {
      d.add([b]);
    }
    expect(d.frames.length, 3, reason: '逐字节喂入应还原 3 帧');
    expect(d.frames[1].payload.length, 40);
    expect(d.frames[2].sid, 2);
  });

  test('解帧:魔数前噪声字节被丢弃并重同步', () {
    final d = VstreamDemuxer();
    d.add([0x00, 0xFF]);
    d.add(encodeVstreamFrame(const VstreamFrame(sid: 3, op: VstreamOp.open)));
    expect(d.frames.length, 1);
    expect(d.frames.single.sid, 3);
    expect(d.droppedBytes, 2);
  });

  test('解帧:len 超界的伪帧按 1 字节丢弃(防护路径)', () {
    final d = VstreamDemuxer();
    final bogus = Uint8List(kVstreamHeaderBytes);
    bogus[0] = kVstreamMagic;
    ByteData.sublistView(bogus).setUint32(6, (1 << 24) + 1, Endian.big);
    d.add(bogus);
    d.add(encodeVstreamFrame(const VstreamFrame(sid: 4, op: VstreamOp.open)));
    expect(d.frames.single.sid, 4);
  });

  test('往返:40KB 业务字节经分片 + 解帧还原(对齐 live-smoke 载荷)', () {
    final msg = List<int>.generate(40000, (i) => i & 0xff);
    final d = VstreamDemuxer();
    var sid = 0;
    for (final chunk in splitDataPayload(msg)) {
      d.add(encodeVstreamFrame(VstreamFrame(sid: ++sid, op: VstreamOp.data, payload: chunk)));
    }
    final acc = <int>[];
    var sent = 0;
    for (final f in d.frames) {
      // 模拟 Mac 侧回显:收到的 DATA 原样作为响应帧(同 sid 回传)。
      acc.addAll(f.payload);
      sent += f.payload.length;
    }
    expect(sent, msg.length);
    expect(acc, msg);
  });
}
