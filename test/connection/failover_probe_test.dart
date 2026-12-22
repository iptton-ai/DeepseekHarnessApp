import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/failover_probe.dart';

void main() {
  test('returns true when direct bridge responds 200 with valid key', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) {
      if (req.headers.value('x-dshapp-direct') == 'secret') {
        req.response.statusCode = HttpStatus.ok;
      } else {
        req.response.statusCode = HttpStatus.forbidden;
      }
      req.response.close();
    });

    final uri = Uri.parse('http://127.0.0.1:${server.port}');
    expect(await probeDirectReachable(uri, 'secret'), isTrue);
    expect(await probeDirectReachable(uri, 'wrong'), isFalse);
  });

  test('returns false when direct bridge port refuses connection', () async {
    final probe = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final closedPort = probe.port;
    await probe.close();

    final uri = Uri.parse('http://127.0.0.1:$closedPort');
    expect(
      await probeDirectReachable(
        uri,
        'secret',
        timeout: const Duration(milliseconds: 500),
      ),
      isFalse,
    );
  });

  test('returns false on timeout', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) async {
      await Future<void>.delayed(const Duration(seconds: 2));
      req.response.statusCode = HttpStatus.ok;
      await req.response.close();
    });

    final uri = Uri.parse('http://127.0.0.1:${server.port}');
    expect(
      await probeDirectReachable(
        uri,
        'secret',
        timeout: const Duration(milliseconds: 200),
      ),
      isFalse,
    );
  });
}
