// 网关设备令牌(JWT)的本地解读:只解 payload 读 exp,不验签(验签是网关
// 的事)。用途 = 连接前判定「令牌已过期」并给出明确提示 —— 否则手机拨
// 中转腿被网关 401 拒绝后只是无声退回配对页,用户看到的是「连不上」
// (2026-12-16 实锤:令牌 30 天 TTL 到期,三周后才被发现)。
import 'dart:convert';

import 'package:singleman/connection/remote_auth.dart';

/// 令牌过期时刻(UTC);非 JWT / 无 exp / 解析失败 → null。
DateTime? tokenExpiry(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return null;
  try {
    var payload = parts[1].replaceAll('=', '');
    payload += '=' * ((4 - payload.length % 4) % 4);
    final decoded = jsonDecode(utf8.decode(base64Url.decode(payload)));
    if (decoded is! Map<String, dynamic>) return null;
    final exp = decoded['exp'];
    if (exp is! num) return null;
    return DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true);
  } on Object {
    return null;
  }
}

/// 退回配对页的原因判定:本地能证明过期 → tokenExpired;否则 null
/// (未过期 / 不是 JWT,交给网关裁决)。
LoginBlockReason? tokenBlockReason(String token, {DateTime? now}) {
  final exp = tokenExpiry(token);
  if (exp == null) return null;
  return exp.isBefore(now ?? DateTime.now())
      ? LoginBlockReason.tokenExpired
      : null;
}

/// 过期日期的展示串(yyyy-MM-dd,本地时区;数字字形跨语言通用)。
String tokenExpiryLabel(DateTime exp) {
  final local = exp.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${local.year}-${two(local.month)}-${two(local.day)}';
}
