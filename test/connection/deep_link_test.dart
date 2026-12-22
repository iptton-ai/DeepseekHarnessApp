import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/deep_link.dart';

const _kKey = 'aA1-bB2_cC3-dD4_eE5-fF6_gG7-hH8_iI9-jJ0-kK1';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parseAppDeepLink parses valid dshapp-direct invite', () {
    final parsed = parseAppDeepLink(
      'dshapp-direct://connect?u=http%3A%2F%2F100.64.0.5%3A47816&k=$_kKey&l=mac',
    );
    expect(parsed, isNotNull);
    expect(parsed!.kind, DeepLinkKind.direct);
    expect(parsed.directInvite?.base, Uri.parse('http://100.64.0.5:47816'));
    expect(parsed.directInvite?.key, _kKey);
  });

  test('parseAppDeepLink parses dshapp pairing scheme', () {
    final parsed = parseAppDeepLink('dshapp://pair?c=ABCDEFGHJK');
    expect(parsed, isNotNull);
    expect(parsed!.kind, DeepLinkKind.pairing);
  });

  test('parseAppDeepLink rejects unknown schemes and bad keys', () {
    expect(parseAppDeepLink('https://example.com'), isNull);
    expect(
      parseAppDeepLink('dshapp-direct://connect?u=http://1.2.3.4:1&k=short'),
      isNull,
    );
    expect(parseAppDeepLink(''), isNull);
    expect(parseAppDeepLink(null), isNull);
  });

  test('DeepLinkChannel degrades silently on MissingPluginException', () async {
    final channel = DeepLinkChannel(
      channel: const MethodChannel('test/deep_link_missing'),
    );
    final initial = await channel.start();
    expect(initial, isNull);
    await channel.dispose();
  });
}
