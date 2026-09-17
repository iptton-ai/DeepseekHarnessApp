// 活体探针(0.1.6-alpha.2 升级轮):观察 session/control 基线里投影键的
// 实际形状 —— 验证「queue 控制帧退役、pending 输入走 inbox 投影」。
// 用法:dart run tool/live_inbox_probe.dart [base=ws://127.0.0.1:3080]
import 'dart:async';
import 'dart:io';

import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/host_auth.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

Future<void> main(List<String> args) async {
  final base = args.isNotEmpty ? args.first : 'http://127.0.0.1:3080';
  final uri = Uri.parse(base);
  final hostAuth = HostAuth(baseUri: uri);
  final connection = ConnectionController(baseUri: uri, hostAuth: hostAuth);
  connection.start();
  await connection.snapshots
      .firstWhere((s) => s.phase == ConnectionPhase.ready)
      .timeout(const Duration(seconds: 15));
  stdout.writeln('ready ok');
  final keys = <String, int>{};
  var queueFrames = 0;
  final sub = connection.muxFrames.listen((f) {
    if (f is MuxFrameSessionProjection) {
      keys[f.key] = (keys[f.key] ?? 0) + 1;
      if (f.key == 'inbox') {
        stdout.writeln('inbox projection: $f');
      }
    } else if (f is MuxFrameSessionQueue) {
      queueFrames++;
    }
  });
  await Future<void>.delayed(const Duration(seconds: 6));
  await sub.cancel();
  await connection.dispose();
  hostAuth.dispose();
  stdout.writeln('projection keys seen: $keys');
  stdout.writeln('queue frames seen (legacy type:queue / 合成): $queueFrames');
}
