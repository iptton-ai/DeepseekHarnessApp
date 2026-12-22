// DeepLinkChannel — 系统相机扫码直达(dshapp-direct:// 与 dshapp://)。
//
// 零第三方依赖:通过原生 MethodChannel `io.github.iptton.dshapp/deep_link`
// 接收冷启动 getInitialLink 与热启动 onLink 回调。
// 桌面/OHOS/测试等未实现通道的平台捕获 MissingPluginException 静默降级。
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:singleman/connection/pairing.dart';

/// 解析系统 Deep Link 后的路由意图。
enum DeepLinkKind { direct, pairing }

class ParsedDeepLink {
  const ParsedDeepLink({
    required this.kind,
    required this.raw,
    this.directInvite,
  });

  final DeepLinkKind kind;
  final String raw;
  final DirectInvite? directInvite;
}

/// 解析 dshapp-direct:// 或 dshapp:// 链接;非本应用 scheme 或损坏返回 null。
ParsedDeepLink? parseAppDeepLink(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final direct = parseDirectInvite(trimmed);
  if (direct != null) {
    return ParsedDeepLink(
      kind: DeepLinkKind.direct,
      raw: trimmed,
      directInvite: direct,
    );
  }
  final uri = Uri.tryParse(trimmed);
  if (uri != null && uri.scheme.toLowerCase() == 'dshapp') {
    return ParsedDeepLink(kind: DeepLinkKind.pairing, raw: trimmed);
  }
  return null;
}

class DeepLinkChannel {
  DeepLinkChannel({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(kChannelName);

  static const String kChannelName = 'io.github.iptton.dshapp/deep_link';

  final MethodChannel _channel;
  final _links = StreamController<String>.broadcast();
  bool _started = false;

  Stream<String> get links => _links.stream;

  /// 安装回调并尝试拉取冷启动链接(平台未实现静默返回 null)。
  Future<String?> start() async {
    if (!_started) {
      _started = true;
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onLink' && call.arguments is String) {
          final raw = call.arguments as String;
          if (!_links.isClosed) _links.add(raw);
        }
      });
    }
    try {
      return await _channel.invokeMethod<String>('getInitialLink');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<void> dispose() async {
    _channel.setMethodCallHandler(null);
    await _links.close();
  }
}
