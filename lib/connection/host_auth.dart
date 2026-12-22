// HostAuth — dsh 0.1.2-alpha 起的 browser-session cookie 铸造(DSH-PROTOCOL §2)。
//
// 背景:alpha 把 /api 前缀(HTTP POST + WS upgrade)全部置于
// `dsh-auth-<hash>` 签名 cookie 之后,cookie 只能经浏览器(或等价的 HTTP
// 客户端)GET `/?token=<进程 launch token>` 兑换 —— launch token 由宿主侧
// dsh-mobile 插件经 `/pair/api/auth-url`(loopback 门内)转发给我们。
//
// 铸造的关键约束:cookie 与请求 authority(Host 头)绑定。远程 P2P 形态下
// App 的 base 是本机回环代理端口,因此 token 兑换必须打**自己的 base**
// (`GET <base>/?token=...`),绝不能用插件 URL 里的 origin —— 那是宿主视角
// 的 127.0.0.1:3080,铸出来的 cookie 到不了我们的代理端口 authority 上。
// 签名密钥按 dsh home 持久化:宿主重启不失效,30 天过期或宿主凭据重置才
// 需要重铸(401 → reensure → 单次重试)。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:singleman/connection/api_client.dart';

/// 铸造失败(插件缺席 / 端点 503 / 兑换链路断)。区别于网关 401:
/// 这是宿主侧配置问题,退避重试即可,不触发配对页。
class HostAuthMintError implements Exception {
  HostAuthMintError(this.reason);
  final String reason;
  @override
  String toString() => 'HostAuthMintError($reason)';
}

class HostAuth {
  HostAuth({
    required this.baseUri,
    this.bearer,
    this.timeout = const Duration(seconds: 10),
  });

  /// App 的连接 base(loopback 直连 = 3080;P2P 形态 = 本机代理端口)。
  final Uri baseUri;

  /// 既有令牌头供给(网关 Bearer;继续随请求发送 —— 宿主忽略它,
  /// dsh-mobile 的 /pair/api/* 仍按它做鉴权语义)。
  final Map<String, String> Function()? bearer;

  final Duration timeout;

  /// 直连 HttpClient:同 createDirectHttpClient 纪律(测试 mock 除外,
  /// 这里自建一份,避免与 ApiClient 生命周期耦合)。
  final HttpClient _client = createDirectHttpClient();

  String? _cookie;
  Future<void>? _minting;

  /// 当前是否有可用 cookie。
  bool get hasCookie => _cookie != null;

  /// 请求头合成:Bearer(如有)+ cookie(如已铸)。
  Map<String, String> headers() => {
        ...?bearer?.call(),
        if (_cookie != null) 'Cookie': _cookie!,
      };

  /// 无 cookie 时铸造(并发合并;已有 cookie 直接返回)。
  Future<void> ensure() => _minting ??= _mint();

  /// 401 后重铸:清 cookie 再铸一次。返回是否铸成(false = 保持无 cookie,
  /// 调用方按原错误上抛)。
  Future<bool> reensure() async {
    _cookie = null;
    _minting = null;
    try {
      await ensure();
      return true;
    } on Object {
      return false;
    }
  }

  Future<void> _mint() async {
    // 1) 插件端点取 launch-token URL(经隧道/直连均到达;loopback 门靠
    //    隧道天然的 127.0.0.1 来源放行,直连桥靠 Host 头改写放行)。额外头
    //    (网关 Bearer / 直连桥钥匙)一并携带:直连桥按钥匙门禁,缺头 403。
    final Uri authUrl;
    try {
      final req = await _client
          .getUrl(baseUri.replace(path: '/pair/api/auth-url'))
          .timeout(timeout);
      bearer?.call().forEach(req.headers.set);
      final res = await req.close().timeout(timeout);
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode != 200) {
        throw HostAuthMintError('auth-url http ${res.statusCode}');
      }
      final decoded = jsonDecode(body);
      final url = decoded is Map<String, dynamic> ? decoded['url'] : null;
      if (url is! String || url.isEmpty) {
        throw HostAuthMintError('auth-url response malformed');
      }
      authUrl = Uri.parse(url);
    } on HostAuthMintError {
      rethrow;
    } on Object catch (e) {
      throw HostAuthMintError('auth-url fetch: $e');
    }
    final token = authUrl.queryParameters['token'];
    if (token == null || token.isEmpty) {
      throw HostAuthMintError('auth-url carries no token');
    }

    // 2) 对**自己的 base** 兑换 cookie(authority 绑定要求 Host 头与后续
    //    /api 请求一致)。303 + Set-Cookie;不跟随重定向(干净 / 无正文)。
    try {
      final req = await _client
          .getUrl(baseUri.replace(path: '/', queryParameters: {'token': token}))
          .timeout(timeout);
      bearer?.call().forEach(req.headers.set);
      req.followRedirects = false;
      final res = await req.close().timeout(timeout);
      // 读完即弃(303 的 location 是宿主视角路径,对我们无意义)。
      await res.drain<void>();
      final cookies = res.headers[HttpHeaders.setCookieHeader] ?? const [];
      for (final raw in cookies) {
        // Set-Cookie 行: name=value; Max-Age=...; ... — 只取名值段。
        final pair = raw.split(';').first.trim();
        if (pair.startsWith('dsh-auth-') && pair.contains('=')) {
          _cookie = pair;
          return;
        }
      }
      throw HostAuthMintError(
        'token exchange returned no dsh-auth cookie (status ${res.statusCode})',
      );
    } on HostAuthMintError {
      rethrow;
    } on Object catch (e) {
      throw HostAuthMintError('token exchange: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
