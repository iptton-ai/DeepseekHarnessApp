// 一次性:验证 /api/file 本地路径供图腿(App 修复后的取回路径)。
// 用法:dart run tool/verify_apifile_once.dart <绝对路径>
import 'dart:io';

import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/host_auth.dart';

Future<void> main(List<String> args) async {
  final path = args[0];
  final uri = Uri.parse('http://127.0.0.1:3080');
  final hostAuth = HostAuth(baseUri: uri);
  final connection = ConnectionController(baseUri: uri, hostAuth: hostAuth);
  connection.start();
  await connection.snapshots
      .firstWhere((s) => s.phase == ConnectionPhase.ready)
      .timeout(const Duration(seconds: 15));
  final api = ApiClient(baseUri: uri, hostAuth: hostAuth);
  final bytes = <int>[];
  await api.download(
    '/api/file',
    queryParameters: {'path': path},
    consume: (chunk) async => bytes.addAll(chunk),
  );
  stdout.writeln('downloaded bytes=' + bytes.length.toString() +
      ' pngHeader=' + (bytes.length > 4 && bytes[0] == 0x89 && bytes[1] == 0x50).toString());
  await connection.dispose();
  hostAuth.dispose();
}
