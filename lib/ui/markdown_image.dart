// Markdown 图片渲染门面 —— 助手消息 markdown 内 ![alt](url) 的移动端方案
// (2026-08-22,对齐 web render.tsx renderImage 的协议白名单语义)。
//
// 问题:消息里的图片 URL 由宿主侧插件生成,是「宿主自己的 origin」:
// - 桌面直连形态 = http://127.0.0.1:3080/comfyui-media/api/img/x ——
//   同机 App 直取可用;
// - 手机经网关(rust/CF)形态 = 同样的 127.0.0.1 URL(网关把 Host 改写成
//   loopback authority,宿主看到的请求都来自 127.0.0.1)—— 手机上直取
//   = 打到手机自己,必然失败。
//
// 方案(三层判定,见 [hostImageRoute]):
// 1. URL authority == 当前 ApiClient base authority → 同源:经 ApiClient
//    重放(path+query),鉴权头照注 —— 桌面直连与手机网关形态都命中;
// 2. 否则若 base 是远程网关 且 URL host 是 loopback(127.0.0.1/localhost/::1)
//    → 宿主自发 origin:同样经 ApiClient 重放(网关把它转发到宿主);
//    本机是 loopback 客户端时不走这条(本机直取任意 loopback 服务本来就行);
// 3. 其余(真外网 https,如 grok 网关图、文档截图)→ 直连取(DIRECT
//    HttpClient,与 App 其余网络栈同策略,不受系统代理拦截)。
// 协议白名单:仅 http/https 渲染;其余(javascript:/data:/相对路径)显示
// alt 文本占位(web remoteImageUrl 同款语义)。
//
// 缓存:全局 LRU(24 张 / 24 MiB,与 AttachmentFetcher 同规格),
// single-flight 去重;失败不缓存(可重试)。boot() 每代 attach(客户端
// 换代际 = 换 ApiClient,缓存随代清空 —— 令牌轮换后不吐旧鉴权字节)。
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/l10n/tr.dart';

/// markdown 内嵌图片的展示高度上限(逻辑像素;防超长图把会话流撑爆)。
const double kMarkdownImageMaxHeight = 480;

/// 图片 URL 的取回路由。
enum HostImageRoute {
  /// 经当前 ApiClient(带鉴权头)重放 path+query。
  viaApiClient,

  /// 直连取(无鉴权头;DIRECT 策略)。
  direct,

  /// 非 http/https 协议 —— 不取,渲染 alt 占位。
  rejected,
}

/// 三层判定(纯函数,测试锚点):
/// [url] markdown 里的图片地址;[base] 当前 ApiClient 的 baseUri;
/// [remoteBase] 真实连接身份(P2P 隧道形态传入网关地址 —— 此时 base 是
/// 127.0.0.1 代理,loopback 判定必须看身份,否则宿主图片会被手机直取自己)。
HostImageRoute hostImageRoute(Uri url, Uri base, {Uri? remoteBase}) {
  if (url.scheme != 'http' && url.scheme != 'https') {
    return HostImageRoute.rejected;
  }
  if (_sameAuthority(url, base)) return HostImageRoute.viaApiClient;
  final identity = remoteBase ?? base;
  final identityLoopback = _isLoopbackHost(identity.host);
  final urlLoopback = _isLoopbackHost(url.host);
  // 远程身份(网关/隧道后的宿主):宿主自发的 loopback URL 经 ApiClient
  // 重放(即穿隧道);本机 loopback 客户端:任意 loopback URL 直取即可
  // (不经 3080 重放,保住「宿主消息引用了本机其他端口服务」的桌面语义)。
  if (!identityLoopback && urlLoopback) return HostImageRoute.viaApiClient;
  return HostImageRoute.direct;
}

bool _sameAuthority(Uri a, Uri b) {
  if (a.port != b.port) return false;
  return a.host.toLowerCase() == b.host.toLowerCase();
}

bool _isLoopbackHost(String? host) {
  if (host == null) return false;
  final h = host.toLowerCase();
  return h == '127.0.0.1' || h == 'localhost' || h == '[::1]' || h == '::1';
}

/// markdown 目的地是宿主本地文件路径(绝对 POSIX / Windows 盘符风格)?
///
/// web 对齐(dsh-client-ui-chat `localPathMediaUrl`):模型常把生成的图片
/// 以本地绝对路径写进 `![](…)`,web 把它重写成 `GET /api/file?path=<enc>`
/// 由宿主供图;App 此前无这条路由,路径型图片一律 rejected → 渲染 alt
/// 占位(用户看到的就是完整路径文本)。协议相对(`//`)与相对路径不算。
bool isLocalFilePathDestination(String raw) {
  if (raw.isEmpty) return false;
  if (raw.startsWith('/') && !raw.startsWith('//')) return true;
  // Windows 盘符风格 X:\ 或 X:/(web isWindowsStylePath 同语义)
  return RegExp(r'^[A-Za-z]:[\\/]').hasMatch(raw);
}

/// 本地路径 → ApiClient 重放端点(path 已编码)。
String localFilePathApiPath(String raw) =>
    '/api/file?path=${Uri.encodeComponent(raw)}';

/// 全局缓存 + 取回器(顶层单例;boot 每代 attach)。
class MarkdownImageCache {
  ApiClient? _api;
  Uri? _remoteBase;
  final Map<String, Uint8List> _cache = <String, Uint8List>{};
  final Map<String, Future<Uint8List>> _inflight = <String, Future<Uint8List>>{};
  int _bytes = 0;

  static const int maxEntries = 24;
  static const int maxBytes = 24 << 20;

  /// 代际挂载:客户端实例变化时清空缓存(鉴权/地址都可能换了)。
  /// [remoteBase]:P2P 隧道形态的真实网关地址(路由判定身份用;桌面
  /// loopback 直连不传)。见 [hostImageRoute]。
  void attach(ApiClient? api, {Uri? remoteBase}) {
    if (identical(_api, api) && _remoteBase == remoteBase) return;
    _api = api;
    _remoteBase = remoteBase;
    _reset();
  }

  /// 显式清空(测试/令牌轮换等不换实例的场景)。
  void markGeneration() => _reset();

  void _reset() {
    _cache.clear();
    _inflight.clear();
    _bytes = 0;
  }

  /// 取回并缓存(同 URL single-flight);失败原样抛、不缓存。
  Future<Uint8List> fetch(String rawUrl) {
    final hit = _cache[rawUrl];
    if (hit != null) return Future<Uint8List>.value(hit);
    final running = _inflight[rawUrl];
    if (running != null) return running;
    // 块体闭包(返回 void):箭头闭包会把 remove 的返回值(这个 future
    // 自身)当成待等待的 Future 回给 whenComplete —— 自引用死锁。
    final future = _doFetch(rawUrl).whenComplete(() {
      _inflight.remove(rawUrl);
    });
    _inflight[rawUrl] = future;
    return future;
  }

  Future<Uint8List> _doFetch(String rawUrl) async {
    // 缓存写入归 fetch 侧:retrieve 只负责取字节(测试子类覆写后同样进缓存)。
    final bytes = await retrieve(rawUrl);
    return _put(rawUrl, bytes);
  }

  /// 取回动作(测试子类覆写这个 seam,绕开 ApiClient/网络)。
  Future<Uint8List> retrieve(String rawUrl) async {
    final api = _api;
    if (api == null) {
      throw const CarrierError('markdown image: no ApiClient attached');
    }
    // 本地绝对路径(web pathImages 同语义):经宿主 /api/file 供图,
    // 走 ApiClient 重放(鉴权/远程形态穿隧道),与桌面语义一致。
    if (isLocalFilePathDestination(rawUrl)) {
      final bytes = <int>[];
      await api.download(
        '/api/file',
        queryParameters: {'path': rawUrl},
        consume: (chunk) async => bytes.addAll(chunk),
      );
      return Uint8List.fromList(bytes);
    }
    final url = Uri.parse(rawUrl);
    final route = hostImageRoute(url, api.baseUri, remoteBase: _remoteBase);
    switch (route) {
      case HostImageRoute.viaApiClient:
        final bytes = <int>[];
        await api.download(
          url.path,
          queryParameters: url.queryParameters,
          consume: (chunk) async => bytes.addAll(chunk),
        );
        return Uint8List.fromList(bytes);
      case HostImageRoute.direct:
        final client = createDirectHttpClient();
        try {
          final req = await client.getUrl(url);
          // 同源重写场景不存在于 direct 分支;仍带 UA 便于 CDN 侧正常服务。
          req.headers.set(
            'user-agent',
            'DshAPP (+https://github.com/iptton/dshapp)',
          );
          final res = await req.close();
          if (res.statusCode != 200) {
            throw CarrierError('http ${res.statusCode}', httpStatus: res.statusCode);
          }
          final bytes = <int>[];
          await for (final chunk in res) {
            bytes.addAll(chunk);
          }
          return Uint8List.fromList(bytes);
        } finally {
          client.close();
        }
      case HostImageRoute.rejected:
        throw const CarrierError('markdown image: scheme not allowed');
    }
  }

  Uint8List _put(String url, List<int> data) {
    final bytes = Uint8List.fromList(data);
    _cache.remove(url); // LRU 触碰(重插到队尾)
    _cache[url] = bytes;
    _bytes += bytes.length;
    while (_cache.isNotEmpty &&
        (_cache.length > maxEntries || _bytes > maxBytes)) {
      final oldestKey = _cache.keys.first;
      final oldest = _cache.remove(oldestKey)!;
      _bytes -= oldest.length;
    }
    return bytes;
  }

  /// 测试观测。
  int get entries => _cache.length;
}

/// 全局单例(main() boot 每代 markdownImages.attach(api))。
final MarkdownImageCache markdownImages = MarkdownImageCache();

/// markdown ![alt](url) 的渲染 widget:协议拒绝 → alt 文本占位;
/// 加载中 → 窄条进度;失败 → 点按重试;成功 → 高度 ≤480 的 contain 图。
class MarkdownHostImage extends StatefulWidget {
  const MarkdownHostImage({super.key, required this.url, this.alt});

  final String url;
  final String? alt;

  @override
  State<MarkdownHostImage> createState() => _MarkdownHostImageState();
}

class _MarkdownHostImageState extends State<MarkdownHostImage> {
  Uint8List? _bytes;
  Object? _error;
  int _attempt = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _error = null;
      _bytes = null;
    });
    final gen = ++_attempt;
    markdownImages.fetch(widget.url).then((bytes) {
      if (!mounted || gen != _attempt) return;
      setState(() => _bytes = bytes);
    }).catchError((Object e) {
      if (!mounted || gen != _attempt) return;
      setState(() => _error = e);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // 本地绝对路径(web pathImages 对齐)经 /api/file 供图,放行到加载态;
    // 其余非 http/https 协议:web renderImage 同款,渲染 alt 文本不取字节。
    final localPath = isLocalFilePathDestination(widget.url);
    final scheme = Uri.tryParse(widget.url)?.scheme;
    if (!localPath && scheme != 'http' && scheme != 'https') {
      // web renderImage 同款:非白名单协议渲染 alt 文本,不取字节。
      return Text(
        widget.alt ?? widget.url,
        style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
      );
    }
    if (_error != null) {
      return Semantics(
        button: true,
        label: tr.chat.markdownImageRetryPrompt,
        child: InkWell(
          onTap: _load,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh, size: 16, color: colors.onSurfaceVariant),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    tr.chat.markdownImageRetryPrompt,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_bytes == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: kMarkdownImageMaxHeight),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: GestureDetector(
          // 点按进灯箱:双指缩放 + 下滑关闭(与附件灯箱交互一致)。
          behavior: HitTestBehavior.opaque,
          onTap: () => showMarkdownImageLightbox(context, url: widget.url),
          child: Image.memory(
            _bytes!,
            fit: BoxFit.scaleDown,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, __, ___) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                widget.alt ?? tr.chat.imageAltPlaceholder,
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// markdown 图片灯箱:双指缩放(InteractiveViewer)+ 下滑关闭,
/// 交互与附件灯箱一致;字节来自 MarkdownImageCache(命中缓存直开)。
Future<void> showMarkdownImageLightbox(
  BuildContext context, {
  required String url,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _MarkdownImageLightbox(url: url),
    ),
  );
}

class _MarkdownImageLightbox extends StatefulWidget {
  const _MarkdownImageLightbox({required this.url});
  final String url;

  @override
  State<_MarkdownImageLightbox> createState() => _MarkdownImageLightboxState();
}

class _MarkdownImageLightboxState extends State<_MarkdownImageLightbox> {
  final TransformationController _transform = TransformationController();
  Offset? _down;
  bool _armed = false;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  bool get _atIdentity {
    final m = _transform.value.storage;
    return (m[0] - 1).abs() < 1e-9 &&
        (m[5] - 1).abs() < 1e-9 &&
        (m[10] - 1).abs() < 1e-9 &&
        m[12].abs() < 1e-9 &&
        m[13].abs() < 1e-9;
  }

  void _onPointerDown(PointerDownEvent event) {
    _down = event.position;
    _armed = _atIdentity;
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (_down == null || !_armed) return;
    if (event.position.dy - _down!.dy > 96) {
      _armed = false;
      Navigator.of(context).maybePop();
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    _down = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: Listener(
                onPointerDown: _onPointerDown,
                onPointerMove: _onPointerMove,
                onPointerUp: _onPointerUp,
                onPointerCancel: (_) => _down = null,
                behavior: HitTestBehavior.opaque,
                child: InteractiveViewer(
                  transformationController: _transform,
                  minScale: 1,
                  maxScale: 5,
                  clipBehavior: Clip.none,
                  child: Center(
                    child: FutureBuilder<Uint8List>(
                      future: markdownImages.fetch(widget.url),
                      builder: (context, snap) {
                        if (!snap.hasData) {
                          return const SizedBox.shrink();
                        }
                        return Image.memory(
                          snap.data!,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.medium,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    IconButton(
                      key: const ValueKey('markdown-lightbox-close'),
                      tooltip: tr.chat.closePreviewSemantics,
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close),
                      color: Colors.white,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
