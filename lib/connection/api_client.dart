// ApiClient — M1 连接控制器的上行一半。
//
// 职责(DSH-PROTOCOL §1/§2/§5):
// - rpcId mint(UUIDv4,只由发起方造,响应必须回显)
// - 信封 wrap(POST /api/<method>,Content-Type: application/json,否则 415)
// - 两级解析:先 RpcMessage 信封,再业务 value(调用方给 parse)
// - 30s 默认 unary 超时(host.pickDirectory 等用户节奏方法由调用方放宽)
// - 错误折叠:载波层(CarrierError/ApiTimeout)+ 业务层(RpcBusinessError,
//   内含生成的 RpcError sealed —— 41 个错误码全覆盖)
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:singleman/wire/generated/wire_generated.dart';

/// 载波/传输层失败(连接拒绝、HTTP 非 200、信封畸形、rpcId 不回显)。
class CarrierError implements Exception {
  const CarrierError(this.reason, {this.httpStatus});
  final String reason;
  final int? httpStatus;
  @override
  String toString() =>
      'CarrierError($reason${httpStatus == null ? '' : ' (http $httpStatus)'})';
}

/// 业务失败:RpcResult 的 ok:false 分支,error 为生成的 sealed RpcError。
class RpcBusinessError implements Exception {
  const RpcBusinessError(this.error);
  final RpcError error;
  @override
  String toString() => 'RpcBusinessError($error)';
}

/// unary 超时(默认 30s;用户节奏方法调用方放宽)。
class ApiTimeout implements Exception {
  const ApiTimeout(this.method, this.limit);
  final String method;
  final Duration limit;
  @override
  String toString() => 'ApiTimeout($method after ${limit.inMilliseconds}ms)';
}

/// 本应用的 HttpClient 工厂:强制直连(绕过系统/环境代理)。
///
/// 依据:部署形态只有 loopback(桌面)与 LAN(ADR-0004),公网被禁止;
/// 而全局代理(如 Clash,常见端口 7890/7897)会拦截 loopback 流量并拒绝
/// 转发,导致握手永远失败("已断开,重试中")。DIRECT 对本应用永远正确。
HttpClient createDirectHttpClient() {
  final client = HttpClient();
  client.findProxy = directProxy;
  return client;
}

/// 直连策略函数(独立可测;DIRECT = 永不走代理)。
String directProxy(Uri url) => 'DIRECT';

class ApiClient {
  ApiClient({
    required Uri baseUri,
    Duration defaultTimeout = const Duration(seconds: 30),
    HttpClient? httpClient,
    Map<String, String> Function()? authHeaders,
  })  : _baseUri = baseUri,
        _defaultTimeout = defaultTimeout,
        _authHeaders = authHeaders,
        _httpClient = (httpClient ?? createDirectHttpClient());

  final Uri _baseUri;
  final Duration _defaultTimeout;

  /// 当前上位地址(markdown 同源图片重写、UI 展示共用)。
  Uri get baseUri => _baseUri;

  /// 远程网关形态:每次请求注入 Authorization: Bearer(M6)。
  /// null/空 map = 直连形态,不加头。
  final Map<String, String> Function()? _authHeaders;
  final HttpClient _httpClient;
  final Random _random = Random.secure();

  void _applyAuth(HttpClientRequest req) {
    final headers = _authHeaders?.call();
    if (headers == null) return;
    headers.forEach(req.headers.set);
  }

  /// 单方法调用(对象 value 形态):信封 wrap → POST → 信封 unwrap → 业务
  /// parse/折叠。
  ///
  /// [parse] 收到的是 result.value 的 JSON;value 非对象(数组/缺省)时兜底为
  /// 空 map —— 数组 value 的端点(commands/list 等)必须走 [callValue],
  /// 否则数组会被这里吞成空 map。
  /// 业务错误抛 [RpcBusinessError],载波问题抛 [CarrierError],
  /// 超时抛 [ApiTimeout]。
  Future<T> call<T>(
    String method,
    Map<String, dynamic> payload, {
    required T Function(Map<String, dynamic> json) parse,
    Duration? timeout,
  }) {
    return callValue<T>(
      method,
      payload,
      timeout: timeout,
      parse: (dynamic value) =>
          parse(value is Map<String, dynamic> ? value : <String, dynamic>{}),
    );
  }

  /// 单方法调用(裸 value 形态):parse 收到原始 result.value(dynamic:
  /// 对象/数组/标量/缺省 null 均原样透传)。
  ///
  /// 真实 wire 里 typert 直连端点(commands/list)的 value 是裸数组,
  /// [call] 的对象兜底会把它吞掉 —— 那类端点专用本方法。
  Future<T> callValue<T>(
    String method,
    Map<String, dynamic> payload, {
    required T Function(dynamic value) parse,
    Duration? timeout,
  }) async {
    final limit = timeout ?? _defaultTimeout;
    final rpcId = _mintRpcId();
    try {
      return await _roundTrip(method, payload, rpcId, parse).timeout(
        limit,
        onTimeout: () => throw ApiTimeout(method, limit),
      );
    } on ApiTimeout {
      rethrow;
    } on CarrierError {
      rethrow;
    } on RpcBusinessError {
      rethrow;
    } on SocketException catch (e) {
      throw CarrierError('socket: ${e.message}');
    } on FormatException catch (e) {
      throw CarrierError('malformed response: ${e.message}');
    }
  }

  /// 非 wire 路径的 GET(如 dsh-mobile plugin 的 /pair/api/host):
  /// 鉴权头照注,任意路径;错误折叠与 call 一致(CarrierError/ApiTimeout)。
  Future<Map<String, dynamic>> getJson(String path, {Duration? timeout}) async {
    final limit = timeout ?? _defaultTimeout;
    try {
      final uri = _baseUri.replace(path: path);
      final HttpClientRequest req;
      try {
        req = await _httpClient.getUrl(uri);
      } on SocketException catch (e) {
        throw CarrierError('connect refused: ${e.message}');
      }
      _applyAuth(req);
      final res = await req.close().timeout(
        limit,
        onTimeout: () => throw ApiTimeout('GET $path', limit),
      );
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode != 200) {
        throw CarrierError('http ' + res.statusCode.toString(),
            httpStatus: res.statusCode);
      }
      final dynamic decoded;
      try {
        decoded = jsonDecode(body);
      } on FormatException catch (e) {
        throw CarrierError('non-json body: ${e.message}');
      }
      if (decoded is! Map<String, dynamic>) {
        throw const CarrierError('body not an object');
      }
      return decoded;
    } on ApiTimeout {
      rethrow;
    } on CarrierError {
      rethrow;
    } on SocketException catch (e) {
      throw CarrierError('socket: ${e.message}');
    } on FormatException catch (e) {
      throw CarrierError('malformed response: ${e.message}');
    }
  }

  Future<T> _roundTrip<T>(
    String method,
    Map<String, dynamic> payload,
    String rpcId,
    T Function(dynamic value) parse,
  ) async {
    final uri = _baseUri.replace(path: '/api/' + method);
    final HttpClientRequest req;
    try {
      req = await _httpClient.postUrl(uri);
    } on SocketException catch (e) {
      throw CarrierError('connect refused: ${e.message}');
    }
    req.headers.contentType = ContentType.json;
    _applyAuth(req);
    req.write(jsonEncode(<String, dynamic>{
      'type': 'client-request',
      'rpcId': rpcId,
      'method': method,
      'payload': payload,
    }));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode != 200) {
      throw CarrierError('http ' + res.statusCode.toString(),
          httpStatus: res.statusCode);
    }
    final dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException catch (e) {
      throw CarrierError('non-json body: ${e.message}');
    }
    if (decoded is! Map<String, dynamic>) {
      throw CarrierError('envelope not an object');
    }
    final RpcMessage envelope;
    try {
      envelope = RpcMessage.fromJson(decoded);
    } on FormatException catch (e) {
      throw CarrierError('envelope parse: ${e.message}');
    }
    if (envelope is! RpcMessageServerResponse) {
      throw CarrierError('expected server-response, got ' + envelope.runtimeType.toString());
    }
    if (envelope.rpcId != rpcId) {
      throw CarrierError('rpcId mismatch: sent ' + rpcId + ', got ' + envelope.rpcId);
    }
    final result = envelope.result;
    if (result is! Map<String, dynamic>) {
      throw CarrierError('result not an object');
    }
    if (result['ok'] == true) {
      return parse(result['value']);
    }
    final errorJson = result['error'];
    if (errorJson is! Map<String, dynamic>) {
      throw CarrierError('ok:false without error body');
    }
    throw RpcBusinessError(RpcError.fromJson(errorJson));
  }

  /// POST /api/respond —— 响应体不是 server-response,而是回执 JSON
  /// ({accepted} | {accepted:false, reason});信封是 client-response。
  Future<Map<String, dynamic>> postRespond(Map<String, dynamic> clientResponseEnvelope) async {
    final uri = _baseUri.replace(path: '/api/respond');
    final HttpClientRequest req;
    try {
      req = await _httpClient.postUrl(uri);
    } on SocketException catch (e) {
      throw CarrierError('connect refused: ' + e.message);
    }
    req.headers.contentType = ContentType.json;
    _applyAuth(req);
    req.write(jsonEncode(clientResponseEnvelope));
    final res = await req.close();
    final body = await res.transform(utf8.decoder).join();
    if (res.statusCode != 200) {
      throw CarrierError('http ' + res.statusCode.toString(), httpStatus: res.statusCode);
    }
    final dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException catch (e) {
      throw CarrierError('non-json receipt: ' + e.message);
    }
    if (decoded is! Map<String, dynamic>) {
      throw CarrierError('receipt not an object');
    }
    return decoded;
  }

  /// GET 下载面(非 RPC):流式响应逐块写给 [consume]。
  /// session.export ZIP 走这里;HTTP 非 200 折叠为 CarrierError。
  Future<void> download(
    String path, {
    Map<String, String> queryParameters = const {},
    required Future<void> Function(List<int> chunk) consume,
  }) async {
    final uri = _baseUri.replace(path: path, queryParameters: queryParameters);
    final HttpClientRequest req;
    try {
      req = await _httpClient.getUrl(uri);
    } on SocketException catch (e) {
      throw CarrierError('connect refused: ' + e.message);
    }
    _applyAuth(req);
    final res = await req.close();
    if (res.statusCode != 200) {
      throw CarrierError('http ' + res.statusCode.toString(), httpStatus: res.statusCode);
    }
    await for (final chunk in res) {
      await consume(chunk);
    }
  }

  /// UUIDv4;rpcId 只由发起方 mint,响应只校验回显。
  String _mintRpcId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final h = hex;
    return h.substring(0, 8) +
        '-' +
        h.substring(8, 12) +
        '-' +
        h.substring(12, 16) +
        '-' +
        h.substring(16, 20) +
        '-' +
        h.substring(20);
  }

  void dispose() => _httpClient.close();
}
