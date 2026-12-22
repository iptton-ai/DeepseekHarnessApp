// 直连模式(dshapp-direct 邀请 → 主机簿 → 启动计划 → 鉴权头)纯函数测试。
//
// 直连形态:dsh-mobile 直连桥(局域网/Tailnet 可达地址),App 全部 HTTP/WS
// 携带 `x-dshapp-direct` 桥钥匙,不经中转网关、无网关令牌、不装配隧道。
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/credentials.dart';
import 'package:singleman/connection/host_book.dart';
import 'package:singleman/connection/pairing.dart';
import 'package:singleman/connection/remote_auth.dart';

const _kKey = 'aA1-bB2_cC3-dD4_eE5-fF6_gG7-hH8_iI9-jJ0-kK1'; // 43 字符 b64url(32B)

Uri _bridgeBase() => Uri.parse('http://100.64.0.5:47816');

String _inviteText({String? u, String? k, String? l}) {
  final base = u ?? 'http%3A%2F%2F100.64.0.5%3A47816';
  final key = k ?? _kKey;
  final label = l == null ? '' : '&l=$l';
  return 'dshapp-direct://connect?u=$base&k=$key$label';
}

void main() {
  group('parseDirectInvite', () {
    test('valid invite with label', () {
      final inv = parseDirectInvite(_inviteText(l: 'mac-mini'));
      expect(inv, isNotNull);
      expect(inv!.base, _bridgeBase());
      expect(inv.key, _kKey);
      expect(inv.label, 'mac-mini');
    });

    test('valid invite without label', () {
      final inv = parseDirectInvite(_inviteText());
      expect(inv, isNotNull);
      expect(inv!.label, '');
    });

    test('label is sanitized and clamped', () {
      final inv = parseDirectInvite(_inviteText(l: 'a%2Fb%3Fc'));
      expect(inv!.label, isNot(contains('/')));
    });

    test('rejects wrong scheme / wrong host', () {
      expect(parseDirectInvite('https://host/connect?u=x&k=$_kKey'), isNull);
      expect(parseDirectInvite('dshapp-direct://pair?u=x&k=$_kKey'), isNull);
      expect(parseDirectInvite(''), isNull);
    });

    test('rejects malformed key and bad base', () {
      expect(parseDirectInvite(_inviteText(k: 'short-key')), isNull);
      expect(parseDirectInvite(_inviteText(u: '100.64.0.5%3A47816')), isNull);
      expect(parseDirectInvite(_inviteText(u: 'ftp%3A%2F%2Fh%3A1')), isNull);
    });
  });

  group('direct plan / auth headers', () {
    test('planForBook direct entry: isDirect, no login, key header only', () {
      final entry = StoredCredentials(
        id: 'direct',
        baseUri: _bridgeBase(),
        hostLabel: 'mac-mini',
        directKey: _kKey,
      );
      final plan = planForBook(HostBook(hosts: [entry]));
      expect(plan.isDirect, isTrue);
      expect(plan.needsLogin, isFalse);
      expect(plan.baseUri, _bridgeBase());
      expect(plan.remoteBase, _bridgeBase());
      expect(plan.seedMachine, 'mac-mini');
      final headers = plan.tokenProvider.authHeaders();
      expect(headers['x-dshapp-direct'], _kKey);
      expect(headers.containsKey('Authorization'), isFalse);
    });

    test('planForBook relay entry unaffected', () {
      final entry = StoredCredentials(
        id: 'relay',
        baseUri: Uri.parse('https://gw.example.com'),
        token: 'tok',
      );
      final plan = planForBook(HostBook(hosts: [entry]));
      expect(plan.isDirect, isFalse);
      final headers = plan.tokenProvider.authHeaders();
      expect(headers['Authorization'], 'Bearer tok');
      expect(headers.containsKey('x-dshapp-direct'), isFalse);
    });

    test('credentials json roundtrip keeps directKey', () {
      final entry = StoredCredentials(
        id: 'direct',
        baseUri: _bridgeBase(),
        directKey: _kKey,
        hostLabel: 'mac',
      );
      final parsed =
          parseHostBookJson(encodeHostBookJson(HostBook(hosts: [entry], activeId: 'direct')));
      expect(parsed!.active!.directKey, _kKey);
      expect(parsed.active!.isDirect, isTrue);
    });

    test('legacy v2 json without directKey parses as relay', () {
      final raw =
          '{"version":2,"hosts":[{"id":"r","baseUri":"https://gw.example.com","token":"t"}]}';
      final parsed = parseHostBookJson(raw);
      expect(parsed!.active!.directKey, isNull);
      expect(parsed.active!.isDirect, isFalse);
    });
  });

  group('host coordinator adopt direct', () {
    test('direct success: token normalized to null, key persisted', () async {
      final store = MemoryCredentialStore();
      final hosts = HostCoordinator(store);
      final stored = await hosts.adopt(
        RemoteLoginSuccess(
          baseUri: _bridgeBase(),
          token: '',
          hostLabel: 'mac-mini',
          directKey: _kKey,
        ),
      );
      expect(stored.token, isNull);
      expect(stored.directKey, _kKey);
      // 簿重载后仍在(文件实现同构;内存实现同路径)。
      final book = await store.load();
      expect(book.active!.directKey, _kKey);
    });

    test('plan rebuilt from book after adopt is direct', () async {
      final store = MemoryCredentialStore();
      final hosts = HostCoordinator(store);
      await hosts.adopt(
        RemoteLoginSuccess(
          baseUri: _bridgeBase(),
          token: '',
          directKey: _kKey,
        ),
      );
      final plan = planForBook(hosts.book.value);
      expect(plan.isDirect, isTrue);
      expect(plan.needsLogin, isFalse);
    });
  });
}
