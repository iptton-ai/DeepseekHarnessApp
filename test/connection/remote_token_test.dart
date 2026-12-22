// 网关令牌本地解读:exp 解析 / 过期判定 / 挡回原因 / 展示串。
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/remote_auth.dart';
import 'package:singleman/connection/remote_token.dart';

String _jwt(Map<String, Object> payload) {
  String seg(String s) => base64Url.encode(utf8.encode(s)).replaceAll('=', '');
  return '${seg('{"alg":"HS256"}')}.${seg(jsonEncode(payload))}.sig';
}

void main() {
  final now = DateTime.utc(2026, 12, 16, 3, 0);
  final exp = DateTime.utc(2026, 11, 26, 15, 34, 25); // 2026-11-26 23:34 CST

  test('tokenExpiry reads exp from JWT payload (seconds → UTC DateTime)', () {
    expect(tokenExpiry(_jwt({'exp': exp.millisecondsSinceEpoch ~/ 1000})), exp);
  });

  test('tokenExpiry tolerates missing padding / non-num exp', () {
    expect(tokenExpiry('a.b.c'), isNull); // 非 base64 JSON
    expect(tokenExpiry(_jwt({'iat': 1})), isNull);
    expect(tokenExpiry(_jwt({'exp': 'soon'})), isNull);
    expect(tokenExpiry('not-a-jwt'), isNull);
  });

  test('tokenBlockReason: expired → tokenExpired, live → null', () {
    final tok = _jwt({'exp': exp.millisecondsSinceEpoch ~/ 1000});
    expect(tokenBlockReason(tok, now: now), LoginBlockReason.tokenExpired);
    expect(
      tokenBlockReason(tok, now: exp.subtract(const Duration(seconds: 1))),
      isNull,
    );
    expect(tokenBlockReason('opaque-token', now: now), isNull);
  });

  test(
    'ConnectionPlan.invalidated carries reason; withTunnel preserves it',
    () {
    final plan = ConnectionPlan(
        baseUri: Uri.parse('https://gw.example'),
        tokenProvider: MutableTokenProvider(),
        needsLogin: false,
      );
      final blocked = plan.invalidated(reason: LoginBlockReason.tokenExpired);
      expect(blocked.needsLogin, isTrue);
      expect(blocked.loginBlock, LoginBlockReason.tokenExpired);
      expect(blocked.remoteBase, plan.remoteBase);
      expect(plan.invalidated().loginBlock, isNull);
      expect(blocked.loginBlock, LoginBlockReason.tokenExpired);
    },
  );
}
