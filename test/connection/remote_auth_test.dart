// 启动计划决策测试(planFromCredentials/planForBook)。
// 密码登录通道已拆除(2026-10-24:CF 网关恒 403 的死 UI),登录用例随拆除移除。
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/credentials.dart';
import 'package:singleman/connection/remote_auth.dart';

void main() {
  group('planFromCredentials', () {
    test('no stored credentials → loopback default, no login', () async {
      final plan = await planFromCredentials(MemoryCredentialStore());
      expect(plan.baseUri, Uri.parse('http://127.0.0.1:3080'));
      expect(plan.needsLogin, isFalse);
      expect(plan.tokenProvider.hasToken, isFalse);
    });

    test(
      'mobileFirst: no credentials → gateway login plan (loopback 永不可达)',
      () async {
        final plan = await planFromCredentials(
          MemoryCredentialStore(),
          mobileFirst: true,
        );
        expect(plan.baseUri, Uri.parse(kDefaultGatewayBase));
        expect(plan.needsLogin, isTrue, reason: '手机首启必须直接见到配对页');
        expect(plan.tokenProvider.hasToken, isFalse);
      },
    );

    test('mobileFirst: 已存凭证不受影响(静默连/loopback 语义不变)', () async {
      final remote = MemoryCredentialStore()
        ..seedHost(_host(Uri.parse('https://dsh.example.com'), token: 'tok'));
      final planRemote = await planFromCredentials(remote, mobileFirst: true);
      expect(planRemote.needsLogin, isFalse);

      final loop = MemoryCredentialStore()
        ..seedHost(_host(Uri.parse('http://127.0.0.1:3080')));
      final planLoop = await planFromCredentials(loop, mobileFirst: true);
      expect(planLoop.needsLogin, isFalse);
      expect(planLoop.baseUri, Uri.parse('http://127.0.0.1:3080'));
    });

    test(
      'loopback stored (even with token) → no login, token dropped',
      () async {
        final store = MemoryCredentialStore()
          ..seedHost(_host(Uri.parse('http://localhost:3080'), token: 'stale'));
        final plan = await planFromCredentials(store);
        expect(plan.needsLogin, isFalse);
        expect(
          plan.tokenProvider.hasToken,
          isFalse,
          reason: 'loopback 直连不带令牌头',
        );
      },
    );

    test('remote without token → needs login', () async {
      final store = MemoryCredentialStore()
        ..seedHost(_host(Uri.parse('https://dsh.example.com')));
      final plan = await planFromCredentials(store);
      expect(plan.needsLogin, isTrue);
      expect(plan.baseUri, Uri.parse('https://dsh.example.com'));
    });

    test('remote with token → silent connect', () async {
      final store = MemoryCredentialStore()
        ..seedHost(_host(Uri.parse('https://dsh.example.com'), token: 'tok'));
      final plan = await planFromCredentials(store);
      expect(plan.needsLogin, isFalse);
      expect(plan.tokenProvider.hasToken, isTrue);
    });

    test('planForBook 多主机簿:活动指针决定启动目标,seedMachine 随活动条目', () async {
      final h1 = _host(
        Uri.parse('https://a.example.com'),
        token: 't1',
        hostLabel: 'MacA',
      );
      final h2 = _host(
        Uri.parse('https://b.example.com'),
        token: 't2',
        hostLabel: 'MacB',
      );
      final planA = planForBook(HostBook(hosts: [h1, h2], activeId: h1.id));
      expect(planA.baseUri, h1.baseUri);
      expect(planA.seedMachine, 'MacA');

      final planB = planForBook(HostBook(hosts: [h1, h2], activeId: h2.id));
      expect(planB.baseUri, h2.baseUri);
      expect(planB.tokenProvider.hasToken, isTrue);
    });
  });
}

StoredCredentials _host(Uri base, {String? token, String hostLabel = ''}) =>
    StoredCredentials(
      id: hostIdForBase(base),
      baseUri: base,
      token: token,
      hostLabel: hostLabel,
    );

/// 测试便利:同步播种内存主机簿(单条,活动)。
extension on MemoryCredentialStore {
  void seedHost(StoredCredentials c) =>
      seed(HostBook(hosts: [c], activeId: c.id));
}
