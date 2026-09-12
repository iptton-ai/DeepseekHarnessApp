// 中转数据腿端到端加密(手机半边,与宿主 dsh-mobile lib/relay-crypto.js
// 逐字节互操作;固定向量 test/relay-crypto-vectors.json 双仓同源)。
//
// 密钥层次:配对二维码 fragment 带外携带 32B PSK(k= 参数,不落网关)
// → 每条数据腿 HKDF-SHA256 派生方向子密钥(salt 绑定 rsid):
//   c2h = HKDF(PSK, "dsh-relay-v1:"+rsid, "dsh-c2h")   手机→宿主
//   h2c = HKDF(PSK, "dsh-relay-v1:"+rsid, "dsh-h2c")   宿主→手机
// 帧封装(WS 二进制消息):[0x01][12B nonce][密文][16B GCM tag];
// nonce = 4B 零 + u64 BE 计数器,每方向从 0 单调递增,收方严格校验
// 连续性(乱序/重放/跳号 = 断腿重连)。kid = SHA-256(PSK) b64url 前 8 字符。
import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

const int kRelayEnvelopeVersion = 1;
const int kRelayNonceLen = 12;
const int kRelayTagLen = 16;
const int kRelayHeaderLen = kRelayEnvelopeVersion + kRelayNonceLen;

/// 一条数据腿的方向子密钥(c2h:手机→宿主;h2c:宿主→手机)。
class RelayKeys {
  const RelayKeys({required this.c2h, required this.h2c});
  final Uint8List c2h;
  final Uint8List h2c;
}

/// 密钥提示(不泄露密钥材料):SHA-256(PSK) 的 b64url 前 8 字符。
Future<String> relayKidFor(String pskB64) async {
  final digest = await Sha256().hash(_decodeB64Url(pskB64));
  return base64Url.encode(digest.bytes).replaceAll('=', '').substring(0, 8);
}

Future<RelayKeys> deriveRelayKeys(String pskB64, String rsid) async {
  final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
  final ikm = SecretKey(_decodeB64Url(pskB64));
  final salt = utf8.encode('dsh-relay-v1:$rsid');
  Future<Uint8List> derive(String info) async {
    final key = await hkdf.deriveKey(
      secretKey: ikm,
      nonce: salt,
      info: utf8.encode(info),
    );
    return Uint8List.fromList(await key.extractBytes());
  }

  return RelayKeys(c2h: await derive('dsh-c2h'), h2c: await derive('dsh-h2c'));
}

Uint8List _nonceFor(int counter) {
  final n = Uint8List(kRelayNonceLen);
  // u64 BE:前 4 字节恒 0(计数器 < 2^32;一亿帧也用不满),计数字在 n[8..11]。
  n[8] = (counter >>> 24) & 0xFF;
  n[9] = (counter >>> 16) & 0xFF;
  n[10] = (counter >>> 8) & 0xFF;
  n[11] = counter & 0xFF;
  return n;
}

final AesGcm _aesGcm = AesGcm.with256bits();

/// 明文 vstream 帧 → 密文信封。
Future<Uint8List> relaySeal(Uint8List key, int counter, Uint8List frame) async {
  final nonce = _nonceFor(counter);
  final box = await _aesGcm.encrypt(
    frame,
    secretKey: SecretKey(key),
    nonce: nonce,
  );
  return Uint8List.fromList([
    kRelayEnvelopeVersion,
    ...nonce,
    ...box.cipherText,
    ...box.mac.bytes,
  ]);
}

/// 密文信封 → 明文帧;版本/计数器/认证标签任一不符即抛错(调用方断腿)。
Future<Uint8List> relayOpen(Uint8List key, int counter, Uint8List envelope) async {
  if (envelope.length < kRelayHeaderLen + kRelayTagLen ||
      envelope[0] != kRelayEnvelopeVersion) {
    throw const FormatException('bad envelope version/length');
  }
  final nonce = Uint8List.sublistView(envelope, 1, 1 + kRelayNonceLen);
  final expected = _nonceFor(counter);
  for (var i = 0; i < expected.length; i++) {
    if (nonce[i] != expected[i]) {
      throw const FormatException('nonce/counter out of order');
    }
  }
  final clear = await _aesGcm.decrypt(
    SecretBox(
      Uint8List.sublistView(envelope, kRelayHeaderLen, envelope.length - kRelayTagLen),
      nonce: nonce,
      mac: Mac(Uint8List.sublistView(envelope, envelope.length - kRelayTagLen)),
    ),
    secretKey: SecretKey(key),
  );
  return Uint8List.fromList(clear);
}

Uint8List _decodeB64Url(String s) {
  final normalized = base64Url.normalize(s);
  return Uint8List.fromList(base64Url.decode(normalized));
}
