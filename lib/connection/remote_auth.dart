// 远程网关鉴权客户端 + 令牌供给(M6 远程形态)。
//
// 登录:POST {base}/auth/login {password, device} → {token, expires_at}。
// 之后所有 /api 与 WS 请求带 Authorization: Bearer(见 ApiClient/Downlink)。
import 'dart:convert';
import 'dart:io';

import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/credentials.dart';
import 'package:singleman/connection/remote_link.dart';
import 'package:singleman/connection/pairing.dart';
import 'package:singleman/l10n/tr.dart';

/// 令牌供给:ApiClient/Downlink 每次请求时读取,登录成功后原地刷新,
/// 无需重建任何 store。
class MutableTokenProvider {
  String? _token;
  MutableTokenProvider([this._token]);
  String? get token => _token;
  set token(String? value) {
    _token = (value == null || value.isEmpty) ? null : value;
  }

  bool get hasToken => _token != null;

  /// WS/HTTP 共用的鉴权头;无令牌返回空 map(不添头)。
  Map<String, String> authHeaders() =>
      _token == null ? const {} : {'Authorization': 'Bearer $_token'};
}

/// 登录结果。
class RemoteLoginSuccess {
  const RemoteLoginSuccess({
    required this.baseUri,
    required this.token,
    this.hostLabel = '',
    this.hostRef = '',
    this.psk,
  });
  final Uri baseUri;
  final String token;

  /// 来源机器名(配对确认响应回显;密码登录为空)。展示用,非凭证。
  final String hostLabel;

  /// 来源宿主稳定标识(rust 网关 = 隧道端口;CF Worker = 隧道主机名;
  /// 旧网关/密码登录为空)。主机簿复合键:同一网关后面的不同宿主 = 不同条目,
  /// 同宿主重配 = 原地刷新。
  final String hostRef;

  /// 端到端加密 PSK(b64url;扫码配对邀请携带,手输/密码登录为空)。
  /// 配对成功后随条目入簿,供中转链路派生方向子密钥。
  final String? psk;

  RemoteLoginSuccess withPsk(String? psk) => RemoteLoginSuccess(
        baseUri: baseUri,
        token: token,
        hostLabel: hostLabel,
        hostRef: hostRef,
        psk: psk,
      );
}

/// 登录失败(密码错/限速/网关不可达),message 面向用户。
class RemoteLoginFailure implements Exception {
  const RemoteLoginFailure(this.message);
  final String message;
  @override
  String toString() => 'RemoteLoginFailure($message)';
}

/// 登录器接口(UI 依赖它;实现可替换为测试假件)。
abstract class RemoteAuthenticator {
  Future<RemoteLoginSuccess> login(Uri baseUri, String password,
      {String device = 'dshapp'});
}

class RemoteAuthClient with PairingClientMixin implements RemoteAuthenticator {
  RemoteAuthClient({HttpClient? httpClient})
      : _httpClient = httpClient ?? createDirectHttpClient();

  final HttpClient _httpClient;

  @override
  HttpClient get pairingHttpClient => _httpClient;

  @override
  Future<RemoteLoginSuccess> login(
    Uri baseUri,
    String password, {
    String device = 'dshapp',
  }) async {
    final uri = baseUri.replace(path: '/auth/login');
    final HttpClientRequest req;
    try {
      req = await _httpClient.postUrl(uri);
    } on SocketException catch (e) {
      throw RemoteLoginFailure(
          tr.connection.unreachable(baseUri.authority, e.message));
    } on HandshakeException catch (e) {
      throw RemoteLoginFailure(tr.connection.tlsHandshakeFailed(e.message));
    }
    req.headers.contentType = ContentType.json;
    req.write(jsonEncode(<String, dynamic>{
      'password': password,
      'device': device,
    }));
    final HttpClientResponse res;
    try {
      res = await req.close().timeout(const Duration(seconds: 15));
    } on SocketException catch (e) {
      throw RemoteLoginFailure(tr.connection.connectionInterrupted(e.message));
    }
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode == 401) {
      throw RemoteLoginFailure(tr.connection.wrongPassword);
    }
    if (res.statusCode == 403) {
      // 网关未开启密码登录(默认仅配对;CF Worker 形态恒 403)。
      throw RemoteLoginFailure(tr.connection.passwordLoginDisabled);
    }
    if (res.statusCode == 409) {
      throw RemoteLoginFailure(tr.connection.tooManyAttempts);
    }
    if (res.statusCode != 200) {
      throw RemoteLoginFailure(tr.connection.gatewayHttpError(res.statusCode));
    }
    final dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw RemoteLoginFailure(tr.connection.gatewayResponseNotJson);
    }
    if (decoded is! Map<String, dynamic> || decoded['token'] is! String) {
      throw RemoteLoginFailure(tr.connection.gatewayMissingToken);
    }
    return RemoteLoginSuccess(baseUri: baseUri, token: decoded['token'] as String);
  }

  void dispose() => _httpClient.close();
}

/// 启动期凭证决策:决定用哪个 base、是否需要登录页。
class ConnectionPlan {
  const ConnectionPlan({
    required this.baseUri,
    required this.tokenProvider,
    required this.needsLogin,
    this.gatewayUri,
    this.link,
    this.seedMachine = '',
  });

  /// 业务面地址:桌面 loopback 直连即真实地址;远程形态经 P2P 隧道后
  /// 是本地回环代理(127.0.0.1:<port>,端口恒定)。
  final Uri baseUri;

  /// 真实网关地址(远程形态)。null = 未装配隧道的 plan(loopback 桌面 /
  /// 待装配),此时 [baseUri] 就是真实地址;配对/吊销/展示一律用它。
  final Uri? gatewayUri;

  /// 远程隧道宿主(RemoteLink:中转默认/P2P 备选;由 main 的装配步注入,
  /// 整代重装时释放)。
  final RemoteLink? link;

  /// 隧道已装配(baseUri 已指向本地代理)。
  bool get needsTunnel => link != null;

  /// 真实连接身份(loopback 或网关),UI 展示/配对/围栏判定专用。
  Uri get remoteBase => gatewayUri ?? baseUri;

  final MutableTokenProvider tokenProvider;
  final bool needsLogin;

  /// 机器名种子(凭证里配对时的 host_label 快照;运行时会被
  /// /pair/api/host 的当前值覆盖)。
  final String seedMachine;

  /// 隧道装配后的拷贝(baseUri 换代理地址;其余不变)。
  ConnectionPlan withTunnel(Uri proxyBase, RemoteLink link) => ConnectionPlan(
        baseUri: proxyBase,
        gatewayUri: baseUri,
        tokenProvider: tokenProvider,
        needsLogin: needsLogin,
        link: link,
        seedMachine: seedMachine,
      );

  /// 退回配对页的拷贝(信令被拒 = 令牌被吊销,重配对是唯一出路)。
  ConnectionPlan invalidated() => ConnectionPlan(
        baseUri: baseUri,
        tokenProvider: tokenProvider,
        needsLogin: true,
        seedMachine: seedMachine,
      );
}

/// 默认网关地址占位:真实网关地址不入仓库 —— 配对页地址栏手输一次
/// (或扫 dsh web 配对二维码自动带入),存凭证后不再问。
const kDefaultGatewayBase = 'https://dsh.example.com';

/// loopback 形态永远免鉴权(也避免误带令牌头)。
bool isLoopbackBase(Uri base) {
  final h = base.host.toLowerCase();
  return h == '127.0.0.1' || h == 'localhost' || h == '[::1]' || h == '::1';
}

/// 启动计划决策(主机簿输入;纯函数,启动与切换主机共用)。
///
/// [mobileFirst]:手机形态(Android/iOS)传 true —— 无历史凭证时 loopback
/// 默认地址永远不可达(那是手机自己),直接给网关登录计划;桌面保持
/// loopback 直连零摩擦。
ConnectionPlan planForBook(
  HostBook book, {
  Uri? fallback,
  bool mobileFirst = false,
}) {
  final Uri fallbackBase = fallback ?? Uri.parse('http://127.0.0.1:3080');
  final stored = book.active;
  if (stored == null) {
    if (mobileFirst) {
      // baseUri 只是配对页地址栏的种子(占位符),连接不会启动;
      // 用户手输真实网关 → 配对成功 → 换 base 整代重装。
      return ConnectionPlan(
        baseUri: Uri.parse(kDefaultGatewayBase),
        tokenProvider: MutableTokenProvider(null),
        needsLogin: true,
      );
    }
    return ConnectionPlan(
      baseUri: fallbackBase,
      tokenProvider: MutableTokenProvider(null),
      needsLogin: false,
    );
  }
  if (isLoopbackBase(stored.baseUri)) {
    return ConnectionPlan(
      baseUri: stored.baseUri,
      tokenProvider: MutableTokenProvider(null),
      needsLogin: false,
    );
  }
  return ConnectionPlan(
    baseUri: stored.baseUri,
    tokenProvider: MutableTokenProvider(stored.token),
    needsLogin: stored.token == null,
    seedMachine: stored.hostLabel,
  );
}

/// 启动期凭证决策(读簿 + [planForBook])。
Future<ConnectionPlan> planFromCredentials(
  CredentialStore store, {
  Uri? defaultBase,
  bool mobileFirst = false,
}) async {
  HostBook book;
  try {
    book = await store.load();
  } on Object {
    book = const HostBook();
  }
  return planForBook(book, fallback: defaultBase, mobileFirst: mobileFirst);
}
