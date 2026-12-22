// 一次性:把 App 图标发进指定会话(mode:steering),验证手机端显示。
// 用法:dart run tool/send_icon_once.dart <sessionId> [imagePath]
import 'dart:convert';
import 'dart:io';

import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/host_auth.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

Future<void> main(List<String> args) async {
  final sid = args[0];
  final path = args.length > 1 ? args[1] : 'assets/singleman_icon_master.png';
  final uri = Uri.parse('http://127.0.0.1:3080');
  final hostAuth = HostAuth(baseUri: uri);
  final connection = ConnectionController(baseUri: uri, hostAuth: hostAuth);
  connection.start();
  await connection.snapshots
      .firstWhere((s) => s.phase == ConnectionPhase.ready)
      .timeout(const Duration(seconds: 15));
  final api = ApiClient(baseUri: uri, hostAuth: hostAuth);
  final bytes = await File(path).readAsBytes();
  // 调试:打印翻译后的 wire payload 长度与键
  final wirePayload = <String, dynamic>{
    'sessionId': sid,
    'mode': 'queue',
    'requestId': 'dbg',
    'content': <Map<String, dynamic>>[
      {'type': 'text', 'text': 'x'},
      {'type': 'image', 'mediaType': 'image/png', 'data': base64Encode(bytes), 'name': 'i.png'},
    ],
  };
  stdout.writeln('payload keys: ' + wirePayload.keys.toList().toString());
  stdout.writeln('sending ' + path + ' bytes=' + bytes.length.toString());
  try {
  final dbg = jsonEncode(<String, dynamic>{
    'type': 'client-request',
    'rpcId': 'dbg',
    'method': 'session/prompt',
    'payload': <String, dynamic>{'args': <String, dynamic>{'request': <String, dynamic>{
      'sessionId': sid,
      'mode': 'queue',
      'requestId': 'dbg-1',
      'content': <Map<String, dynamic>>[
        {'type': 'text', 'text': 'App icon test'},
        {'type': 'image', 'mediaType': 'image/png', 'data': base64Encode(bytes), 'name': 'singleman_icon_master.png'},
      ],
    }}},
  });
  File('/tmp/app_payload.json').writeAsStringSync(dbg);
  stdout.writeln('dbg payload written, len=' + dbg.length.toString());
  final v = await api.call(
    RpcMethods.sessionPrompt,
    <String, dynamic>{
      'sessionId': sid,
      'mode': 'queue',
      'requestId': 'probe-icon-' + DateTime.now().microsecondsSinceEpoch.toString(),
      'content': <Map<String, dynamic>>[
        {'type': 'text', 'text': '【图标显示验证】这是一张 1254x1254 的 App 图标原图（queue 模式直发）。如果你能看到这张图，说明图片显示链路已修复。:如果你在手机上能看到下面这张图,说明「发图→显示」的腿是通的;看不到则说明中转/渲染腿断了。图 = singleman_icon_master.png(1254x1254, 1.04MB)'},
        {'type': 'image', 'mediaType': 'image/png', 'data': base64Encode(bytes), 'name': 'singleman_icon_master.png'},
      ],
    },
    parse: (v) => v,
  );
  stdout.writeln('prompt resp: ' + v.toString());
  } catch (e) {
    stdout.writeln('SEND FAILED: ' + e.toString());
    if (e is RpcBusinessError) {
      final dyn = e.error as dynamic;
      try {
        stdout.writeln('error message: ' + (dyn.message as String? ?? ''));
        stdout.writeln('error details: ' + (dyn.details?.toString() ?? ''));
        stdout.writeln('error code: ' + (dyn.code?.toString() ?? ''));
      } catch (_) {}
    }
  }
  await connection.dispose();
  hostAuth.dispose();
}
