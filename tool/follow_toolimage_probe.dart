// 一次性:App 栈开 follow 流,抓指定会话 tool/result 事件,验证是否携带 image 块。
// 用法:dart run tool/follow_toolimage_probe.dart <sessionId>
import 'dart:convert';
import 'dart:io';

import 'package:singleman/connection/alpha_wire.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/host_auth.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

Future<void> main(List<String> args) async {
  final sid = args[0];
  final uri = Uri.parse('http://127.0.0.1:3080');
  final hostAuth = HostAuth(baseUri: uri);
  final connection = ConnectionController(baseUri: uri, hostAuth: hostAuth);
  connection.start();
  await connection.snapshots
      .firstWhere((s) => s.phase == ConnectionPhase.ready)
      .timeout(const Duration(seconds: 15));
  final handle = connection.openFollow(sid, maxMessages: 200);
  final sub = handle.frames.listen((f) {
    final events = <SessionEvent>[
      if (f is AlphaFollowEvent) f.event,
      if (f is AlphaFollowSnapshot) ...f.records,
    ];
    for (final e in events) {
      if (e.type == 'tool/result') {
        final s = jsonEncode(e.data);
        stdout.writeln('tool/result hasImage=' +
            (s.contains('"type":"image"') ? 'YES' : 'NO') +
            ' len=' + s.length.toString());
      } else {
        stdout.writeln('event: ' + e.type);
      }
    }
  }, onError: (Object e) {
    stdout.writeln('follow error: ' + e.toString());
  });
  await Future<void>.delayed(const Duration(seconds: 5));
  await sub.cancel();
  await connection.dispose();
  hostAuth.dispose();
}
