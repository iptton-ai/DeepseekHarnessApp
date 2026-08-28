// link_launcher 单测:协议白名单 + 外开/复制降级(fake launcher,零平台通道)。
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/ui/link_launcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('isSafeExternalLink', () {
    test('白名单协议放行', () {
      expect(isSafeExternalLink('https://example.com/a?b=1'), isTrue);
      expect(isSafeExternalLink('http://127.0.0.1:3080/x'), isTrue);
      expect(isSafeExternalLink('mailto:someone@example.com'), isTrue);
      expect(isSafeExternalLink('HTTPS://EXAMPLE.COM/UPPER'), isTrue);
    });

    test('非白名单/畸形拒绝', () {
      expect(isSafeExternalLink('javascript:alert(1)'), isFalse);
      expect(isSafeExternalLink('data:text/html,hi'), isFalse);
      expect(isSafeExternalLink('file:///etc/passwd'), isFalse);
      expect(isSafeExternalLink('ftp://example.com'), isFalse);
      expect(isSafeExternalLink(''), isFalse);
      expect(isSafeExternalLink(null), isFalse);
      expect(isSafeExternalLink('://no-scheme'), isFalse);
    });
  });

  group('openExternalLink', () {
    test('外开成功 → opened', () async {
      final calls = <String>[];
      final original = urlLauncherImpl;
      urlLauncherImpl = (url) async {
        calls.add(url);
        return true;
      };
      addTearDown(() => urlLauncherImpl = original);
      final r = await openExternalLink('https://example.com/doc');
      expect(r.opened, isTrue);
      expect(r.copied, isFalse);
      expect(calls, ['https://example.com/doc']);
    });

    test('外开失败 → 复制降级', () async {
      final original = urlLauncherImpl;
      urlLauncherImpl = (_) async => false;
      addTearDown(() => urlLauncherImpl = original);
      final clipboard = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard.add(call.arguments['text'] as String);
        }
        return null;
      });
      final r = await openExternalLink('mailto:a@b.c');
      expect(r.opened, isFalse);
      expect(r.copied, isTrue);
      expect(r.message, contains('已复制'));
      expect(clipboard, ['mailto:a@b.c']);
    });

    test('平台通道异常 → 同样复制降级', () async {
      final original = urlLauncherImpl;
      urlLauncherImpl = (_) async => throw PlatformException(code: 'x');
      addTearDown(() => urlLauncherImpl = original);
      final r = await openExternalLink('https://example.com');
      expect(r.opened, isFalse);
      expect(r.copied, isTrue);
    });

    test('非白名单 → 拒绝且不动剪贴板', () async {
      var launched = false;
      final original = urlLauncherImpl;
      urlLauncherImpl = (_) async {
        launched = true;
        return true;
      };
      addTearDown(() => urlLauncherImpl = original);
      final r = await openExternalLink('javascript:alert(1)');
      expect(r.opened, isFalse);
      expect(r.copied, isFalse);
      expect(launched, isFalse);
      expect(r.message, contains('不支持'));
    });
  });
}
