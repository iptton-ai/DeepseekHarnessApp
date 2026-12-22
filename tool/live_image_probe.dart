// 活体探针(图片显示排查):App 自家栈全链 ——
// HostAuth 铸 cookie → ConnectionController 握手 → 建会话 → promptWithImages 同形状发图
// → mux 事件流收 user/message → _imageRefs 同规则解析 → AttachmentFetcher 取字节。
// 用法:dart run tool/live_image_probe.dart [base=http://127.0.0.1:3080]
import 'dart:convert';
import 'dart:io';

import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/host_auth.dart';
import 'package:singleman/sessions/attachment_fetch.dart';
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
  final api = ApiClient(baseUri: uri, hostAuth: hostAuth);

  // 1. 建会话
  final created = await api.call(
    RpcMethods.sessionCreate,
    <String, dynamic>{},
    parse: (v) => v,
  );
  final sid = created['sessionId'] as String;
  stdout.writeln('created $sid');

  // 2. 发图(与 buildPromptContent 同形状)
  final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==');
  await api.call(
    RpcMethods.sessionPrompt,
    <String, dynamic>{
      'sessionId': sid,
      'mode': 'queue',
      'requestId': 'probe-img-${DateTime.now().microsecondsSinceEpoch}',
      'content': <Map<String, dynamic>>[
        {'type': 'text', 'text': 'probe: image display'},
        {'type': 'image', 'mediaType': 'image/png', 'data': base64Encode(png), 'name': 'probe.png'},
      ],
    },
    parse: (v) => v,
  );
  stdout.writeln('prompt sent');

  // 开 follow 流(App 同款;追加事件合成进 muxFrames)
  final handle = connection.openFollow(sid);
  handle.frames.listen((f) {}, onError: (Object e) {
    stdout.writeln('follow error: ' + e.toString());
  });

  // 3. 收 mux 事件里的 user/message,按 event_nodes._imageRefs 同规则解析
  String? attachmentId;
  Map<String, dynamic>? attachmentMeta;
  var frameCount = 0;
  final sub = connection.muxFrames.listen((f) {
    frameCount++;
    stdout.writeln('frame: ' + (f is MuxFrameSessionEvent ? ('event ' + f.event.type + ' sid=' + f.sessionId) : f.runtimeType.toString()));
    if (f is MuxFrameSessionEvent && f.sessionId == sid) {
      final e = f.event;
      if (e.type == 'user/message') {
        final data = e.data;
        if (data is Map) {
          final content = data['content'];
          if (content is List) {
            for (final c in content) {
              if (c is Map && c['type'] == 'image') {
                final a = c['attachment'];
                stdout.writeln('image block keys=${c.keys.toList()} '
                    'attachment=$a');
                if (a is Map && a['attachmentId'] is String) {
                  attachmentId = a['attachmentId'] as String;
                  attachmentMeta = Map<String, dynamic>.from(a);
                }
              }
            }
          }
        }
      }
    }
  });
  await Future<void>.delayed(const Duration(seconds: 4));
  await sub.cancel();
  stdout.writeln('frames: $frameCount');
  stdout.writeln('attachmentId: $attachmentId (meta=$attachmentMeta)');

  // 4. AttachmentFetcher 取字节(App UI 同一条腿)
  if (attachmentId != null) {
    try {
      // dsh 0.2.1-rc.3 起取图请求带完整引用(session/attachment 的
      // attachment = 消息图片块里嵌套的对象;只有 attachmentId 已不够)。
      final meta = attachmentMeta!;
      final ref = ImageAttachmentRef(
        attachmentId: attachmentId!,
        mediaType: meta['mediaType'],
        bytes: (meta['bytes'] as num).toInt(),
        width: (meta['width'] as num).toInt(),
        height: (meta['height'] as num).toInt(),
        name: meta['name'] is String ? meta['name'] as String? : null,
      );
      final fetcher = AttachmentFetcher(api: api);
      final got = await fetcher.fetch(sid, ref).timeout(
          const Duration(seconds: 10));
      stdout.writeln(
          'fetch ok: bytes=${got.bytes.length} ref=${got.ref.attachmentId}');
    } catch (err) {
      stdout.writeln('fetch FAILED: $err');
    }
  } else {
    stdout.writeln('NO image block parsed from user/message events');
  }
  await connection.dispose();
  hostAuth.dispose();
}
