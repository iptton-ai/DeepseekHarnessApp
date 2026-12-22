// markdown_image 单元测试:三层路由判定(纯函数 hostImageRoute)+
// LRU 缓存行为。网络取回(viaApiClient/direct)不在 widget 测试跑 ——
// flutter_test 的 HttpOverrides 假货会拦掉 HttpClient 工厂(见 AGENTS 坑清单)。
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/ui/markdown_image.dart';

void main() {
  test('P2P 隧道形态:base 是回环代理时,宿主 loopback URL 按网关身份重放', () {
    const proxyBase = 'http://127.0.0.1:53210';
    const gateway = 'https://gw.example.com';
    // 宿主自发的 127.0.0.1:3080 图片:经 ApiClient(隧道)重放,不许直取。
    expect(
      hostImageRoute(Uri.parse('http://127.0.0.1:3080/comfyui-media/a.png'),
          Uri.parse(proxyBase),
          remoteBase: Uri.parse(gateway)),
      HostImageRoute.viaApiClient,
    );
    // 真外网 CDN 仍直连。
    expect(
      hostImageRoute(Uri.parse('https://cdn.example.com/b.png'),
          Uri.parse(proxyBase),
          remoteBase: Uri.parse(gateway)),
      HostImageRoute.direct,
    );
    // 不传 remoteBase(桌面 loopback 直连):旧语义不变 —— 本机任意
    // loopback 服务直取。
    expect(
      hostImageRoute(Uri.parse('http://127.0.0.1:8000/v1/i.png'),
          Uri.parse('http://127.0.0.1:3080')),
      HostImageRoute.direct,
    );
  });

  final loopbackBase = Uri.parse('http://127.0.0.1:3080');
  final gatewayBase = Uri.parse('https://dsh.example.com');

  group('hostImageRoute:协议白名单', () {
    test('非 http/https 一律 rejected', () {
      for (final u in <Uri>[
        Uri.parse('javascript:alert(1)'),
        Uri.parse('data:image/png;base64,AAAA'),
        Uri.parse('file:///etc/passwd'),
      ]) {
        expect(hostImageRoute(u, loopbackBase), HostImageRoute.rejected, reason: '$u');
      }
    });
  });

  group('hostImageRoute:本机 loopback 客户端', () {
    test('同源(=3080)→ viaApiClient', () {
      expect(
        hostImageRoute(
          Uri.parse('http://127.0.0.1:3080/comfyui-media/api/img/abc'),
          loopbackBase,
        ),
        HostImageRoute.viaApiClient,
      );
    });
    test('异端口 loopback(本机其他服务)→ direct,不经 3080 重放', () {
      expect(
        hostImageRoute(Uri.parse('http://127.0.0.1:8000/v1/i.png'), loopbackBase),
        HostImageRoute.direct,
      );
      expect(
        hostImageRoute(Uri.parse('http://localhost:9999/x'), loopbackBase),
        HostImageRoute.direct,
      );
    });
    test('真外网 → direct', () {
      expect(
        hostImageRoute(Uri.parse('https://cdn.example.com/a.png'), loopbackBase),
        HostImageRoute.direct,
      );
    });
    test('localhost ≠ 127.0.0.1(桌面直取同样可达)→ direct', () {
      // 宿主插件吐 localhost 而客户端连 127.0.0.1:桌面形态直取本机
      // 任意 loopback 名字都通,不必经 3080 重放。
      expect(
        hostImageRoute(
          Uri.parse('http://localhost:3080/comfyui-media/api/img/x'),
          loopbackBase,
        ),
        HostImageRoute.direct,
      );
    });
  });

  group('hostImageRoute:手机经网关(远程形态,核心场景)', () {
    test('宿主自发的 loopback URL → viaApiClient(重放进网关)', () {
      // 消息里的 URL 是宿主视角的 origin(网关把 Host 改写成 loopback,
      // 宿主插件吐的就是 127.0.0.1 地址)—— 手机上直取必炸,必须重放。
      expect(
        hostImageRoute(
          Uri.parse('http://127.0.0.1:3080/comfyui-media/api/img/abc?x=1'),
          gatewayBase,
        ),
        HostImageRoute.viaApiClient,
      );
      expect(
        hostImageRoute(Uri.parse('http://localhost:3080/media/a'), gatewayBase),
        HostImageRoute.viaApiClient,
      );
    });
    test('与网关同源 → viaApiClient', () {
      expect(
        hostImageRoute(
          Uri.parse('https://dsh.example.com/comfyui-media/api/img/abc'),
          gatewayBase,
        ),
        HostImageRoute.viaApiClient,
      );
    });
    test('真外网 CDN → direct(不占网关带宽)', () {
      expect(
        hostImageRoute(Uri.parse('https://img.grok.example/u/1.png'), gatewayBase),
        HostImageRoute.direct,
      );
    });
    test('他人 LAN 主机(非 loopback 未登记 origin)→ direct(取不到会走重试占位)', () {
      expect(
        hostImageRoute(Uri.parse('http://192.168.1.23:3080/media/a'), gatewayBase),
        HostImageRoute.direct,
      );
    });
    test('端口不同的 loopback 也重放(宿主可能挂多端口)', () {
      expect(
        hostImageRoute(Uri.parse('http://127.0.0.1:9000/cache/i'), gatewayBase),
        HostImageRoute.viaApiClient,
      );
    });
  });

  group('本地路径图片(web pathImages 对齐,/api/file 供图)', () {
    test('isLocalFilePathDestination:绝对 POSIX / Windows 盘符命中,其余不命中', () {
      expect(isLocalFilePathDestination('/Users/zxnap/work/out.png'), isTrue);
      expect(isLocalFilePathDestination('/tmp/a b/c.png'), isTrue);
      expect(isLocalFilePathDestination(r'C:\Users\zxnap\out.png'), isTrue);
      expect(isLocalFilePathDestination('C:/Users/zxnap/out.png'), isTrue);
      expect(isLocalFilePathDestination(''), isFalse);
      expect(isLocalFilePathDestination('//host/share/a.png'), isFalse);
      expect(isLocalFilePathDestination('assets/relative/a.png'), isFalse);
      expect(isLocalFilePathDestination('https://cdn.example.com/a.png'), isFalse);
    });

    test('localFilePathApiPath:路径编码进 /api/file?path=', () {
      expect(
        localFilePathApiPath('/Users/zxnap/a b/out.png'),
        '/api/file?path=${Uri.encodeComponent('/Users/zxnap/a b/out.png')}',
      );
    });
  });

  group('MarkdownImageCache(覆写取回 seam,不碰网络)', () {
    test('LRU 逐出:超张数先清最旧;attach 换代清空', () async {
      final fetcher = _CountingCache();
      for (var i = 0; i < 26; i++) {
        await fetcher.fetch('u$i');
      }
      expect(fetcher.entries, 24);
      // 命中最旧已被逐出:重新取回 → retrieve 再发一次。
      final before = fetcher.calls('u0');
      await fetcher.fetch('u0');
      expect(fetcher.calls('u0'), before + 1);
      // 命中新条目不再发。
      final b2 = fetcher.calls('u25');
      await fetcher.fetch('u25');
      expect(fetcher.calls('u25'), b2);
      // 换代清空(attach 到新实例;identical 短路对 null→null 不触发)。
      fetcher.markGeneration();
      expect(fetcher.entries, 0);
    });

    test('single-flight:并发同 URL 只取一次', () async {
      final fetcher = _CountingCache();
      await Future.wait(
        List.generate(5, (_) => fetcher.fetch('same')),
      );
      expect(fetcher.calls('same'), 1);
    });
  });
}

/// 覆写 retrieve seam 的计数缓存(不碰 ApiClient/网络)。
class _CountingCache extends MarkdownImageCache {
  final _counts = <String, int>{};

  @override
  Future<Uint8List> retrieve(String url) async {
    _counts[url] = (_counts[url] ?? 0) + 1;
    return Uint8List.fromList(const <int>[1, 2, 3]);
  }

  int calls(String url) => _counts[url] ?? 0;
}
