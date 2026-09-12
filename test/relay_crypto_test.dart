// 中转端到端加密互操作对拍(与宿主 dsh-mobile tools/crypto-vectors.mjs
// 共用同一份固定向量 test/relay-crypto-vectors.json,由 Node 侧生成):
// 1. 解密对拍:Dart 用 relayOpen 解 Node 造的密文,明文逐字节一致;
// 2. 加密对拍:Dart 用 relaySeal 以同密钥/同计数器重造,AEAD 确定性
//    输出与 Node 信封逐字节一致(双向互操作实锤);
// 3. kid 派生一致;4. 自造帧往返;5. 篡改/乱序拒收。
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/relay/relay_crypto.dart';

Uint8List _hexToBytes(String hex) => Uint8List.fromList(
      List<int>.generate(
        hex.length ~/ 2,
        (i) => int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16),
      ),
    );

String _bytesToHex(Uint8List b) =>
    b.map((e) => e.toRadixString(16).padLeft(2, '0')).join();

List<Map<String, dynamic>> _cases(Map<String, dynamic> v) =>
    (v['cases'] as List).whereType<Map<String, dynamic>>().toList();

void main() {
  final vectors = jsonDecode(
    File('test/relay-crypto-vectors.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('kid 派生与 Node 一致', () async {
    expect(await relayKidFor(vectors['psk'] as String), vectors['kid']);
  });

  test('解密对拍:Node 密文 → Dart 明文', () async {
    final keys = await deriveRelayKeys(vectors['psk'] as String, vectors['rsid'] as String);
    for (final c in _cases(vectors)) {
      final key = c['dir'] == 'p2h' ? keys.c2h : keys.h2c;
      final clear = await relayOpen(
        key,
        c['counter'] as int,
        _hexToBytes(c['envelope_hex'] as String),
      );
      expect(clear, _hexToBytes(c['plaintext_hex'] as String),
          reason: '${c['dir']}#${c['counter']}');
    }
  });

  test('加密对拍:Dart 密文 → 与 Node 信封逐字节一致', () async {
    final keys = await deriveRelayKeys(vectors['psk'] as String, vectors['rsid'] as String);
    for (final c in _cases(vectors)) {
      final key = c['dir'] == 'p2h' ? keys.c2h : keys.h2c;
      final sealed = await relaySeal(
        key,
        c['counter'] as int,
        _hexToBytes(c['plaintext_hex'] as String),
      );
      expect(_bytesToHex(sealed), c['envelope_hex'],
          reason: '${c['dir']}#${c['counter']}');
    }
  });

  test('自造帧往返', () async {
    final keys = await deriveRelayKeys(vectors['psk'] as String, vectors['rsid'] as String);
    final frame = Uint8List.fromList(utf8.encode('dart roundtrip'));
    final sealed = await relaySeal(keys.h2c, 42, frame);
    expect(await relayOpen(keys.h2c, 42, sealed), frame);
  });

  test('篡改与乱序拒收', () async {
    final keys = await deriveRelayKeys(vectors['psk'] as String, vectors['rsid'] as String);
    final frame = Uint8List.fromList(utf8.encode('tamper me'));
    final sealed = await relaySeal(keys.c2h, 0, frame);
    final tampered = Uint8List.fromList(sealed);
    tampered[tampered.length - 1] ^= 0x01;
    await expectLater(relayOpen(keys.c2h, 0, tampered), throwsA(anything));
    // 计数器乱序(重放/跳号)拒绝
    await expectLater(relayOpen(keys.c2h, 1, sealed), throwsA(anything));
  });
}
