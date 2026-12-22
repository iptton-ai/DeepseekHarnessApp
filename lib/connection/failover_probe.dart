// 双端点直连可达性探测(默认 1.5s 超时):
// 可达 → 走直连桥(零中转延迟);不可达/超时/403/5xx → 自动回落 RelayLink。
import 'dart:async';
import 'dart:io';

import 'package:singleman/connection/api_client.dart';

Future<bool> probeDirectReachable(
  Uri directUri,
  String directKey, {
  Duration timeout = const Duration(milliseconds: 1500),
  HttpClient? client,
}) async {
  final ownsClient = client == null;
  final http = client ?? createDirectHttpClient();
  http.connectionTimeout = timeout;
  try {
    final probeUri = directUri.replace(path: '/pair/api/host');
    final req = await http.getUrl(probeUri).timeout(timeout);
    req.headers.set('x-dshapp-direct', directKey);
    final res = await req.close().timeout(timeout);
    await res.drain<void>().timeout(timeout);
    final code = res.statusCode;
    return code != HttpStatus.forbidden &&
        code != HttpStatus.unauthorized &&
        code < 500;
  } on Object {
    return false;
  } finally {
    if (ownsClient) {
      http.close(force: true);
    }
  }
}
