// RemoteMux — dsh 0.1.2-alpha 的单一多路复用流 WS(`/api/remote.mux`,
// DSH-PROTOCOL §2)。旧双下行(events.mux/events.host)已删除;一切逻辑流
// ($events / session/follow / session/control / workspace/follow)都开在
// 这一条 socket 上:
//
//   client → host: {type:'open', streamId, endpoint, payload}
//               | {type:'cancel', streamId}
//   host → client: {type:'item', streamId, value?}
//               | {type:'error', streamId, error:{code,message,details}}
//               | {type:'end', streamId}
//
// payload 恒为 {args:{...}}(与 HTTP RPC 同形);流帧 value 由端点定义。
// 与旧 Downlink 同纪律:单订阅 controller 缓冲 open 与首次 listen 之间的
// 帧;$events 的 ready 帧在任何 listen 之前到达时不能丢。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:singleman/connection/api_client.dart';

/// host → client 帧的解析 union(原始 JSON 保留 value/error,由端点层解码)。
sealed class RemoteMuxFrame {
  const RemoteMuxFrame();
  String get streamId;
}

final class RemoteMuxItem extends RemoteMuxFrame {
  const RemoteMuxItem({required this.streamId, this.value});
  @override
  final String streamId;
  final Object? value;
}

final class RemoteMuxStreamError extends RemoteMuxFrame {
  const RemoteMuxStreamError({required this.streamId, required this.error});
  @override
  final String streamId;
  final Map<String, dynamic> error;
}

final class RemoteMuxEnd extends RemoteMuxFrame {
  const RemoteMuxEnd({required this.streamId});
  @override
  final String streamId;
}

/// 单条 remote.mux 连接:打开后收帧路由 + 发 open/cancel;done 在对端
/// 关闭/出错时完成(整代重建由 ConnectionController 驱动,这里不自愈)。
class RemoteMuxSocket {
  RemoteMuxSocket._(this._ws) {
    _frames = StreamController<RemoteMuxFrame>();
    _doneCompleter = Completer<void>();
    _subscription = _ws.listen(
      (data) {
        final dynamic decoded;
        try {
          decoded = jsonDecode(data as String);
        } on FormatException catch (e) {
          _frames.addError(CarrierError('non-json frame on remote.mux: ' + e.message));
          return;
        }
        if (decoded is! Map<String, dynamic>) {
          _frames.addError(CarrierError('remote.mux frame not an object'));
          return;
        }
        final streamId = decoded['streamId'];
        if (streamId is! String || streamId.isEmpty) {
          _frames.addError(CarrierError('remote.mux frame without streamId'));
          return;
        }
        switch (decoded['type']) {
          case 'item':
            _frames.add(RemoteMuxItem(
              streamId: streamId,
              value: decoded.containsKey('value') ? decoded['value'] : null,
            ));
          case 'error':
            final err = decoded['error'];
            _frames.add(RemoteMuxStreamError(
              streamId: streamId,
              error: err is Map<String, dynamic>
                  ? err
                  : <String, dynamic>{'code': 'unknown', 'message': err.toString()},
            ));
          case 'end':
            _frames.add(RemoteMuxEnd(streamId: streamId));
          default:
            _frames.addError(CarrierError(
              'remote.mux frame unknown type ' + (decoded['type']?.toString() ?? 'null'),
            ));
        }
      },
      onError: (Object e) {
        _failure = e;
        _completeDone();
      },
      onDone: _completeDone,
      cancelOnError: false,
    );
  }

  final WebSocket _ws;
  late final StreamController<RemoteMuxFrame> _frames;
  late final Completer<void> _doneCompleter;
  late final StreamSubscription<dynamic> _subscription;
  Object? _failure;

  /// [customClient] 必须传入直连配置的 HttpClient(同旧 Downlink 纪律)。
  /// [headers] 携带 dsh-auth cookie(+ 网关 Bearer)。
  ///
  /// 手动 Upgrade 握手(signal_client 同款范式):非 101 先拿到状态码
  /// (401 折 CarrierError(httpStatus),可判 unauthorized)——
  /// WebSocket.connect 的升级失败异常不带状态码,且 dart:_http 会在
  /// 内部 detach 出孤儿错误 future 逃逸成 zone 未处理错误(已知坑)。
  /// 不协商 permessage-deflate(握手头自拼,不含 extensions)。
  static Future<RemoteMuxSocket> connect(
    Uri base, {
    HttpClient? customClient,
    Map<String, String> headers = const {},
  }) async {
    final uri = base.replace(
      scheme: base.scheme == 'https' ? 'wss' : 'ws',
      path: '/api/remote.mux',
    );
    final client = customClient ?? HttpClient();
    final key = base64Encode(List<int>.generate(16, (_) => _keyRng.nextInt(256)));
    final req = await client.openUrl(
      'GET',
      uri.replace(scheme: uri.scheme == 'wss' ? 'https' : 'http'),
    );
    req.followRedirects = false;
    req.headers.set(HttpHeaders.connectionHeader, 'Upgrade');
    req.headers.set(HttpHeaders.upgradeHeader, 'websocket');
    req.headers.set('Sec-WebSocket-Key', key);
    req.headers.set('Sec-WebSocket-Version', '13');
    headers.forEach(req.headers.set);
    final res = await req.close();
    if (res.statusCode != HttpStatus.switchingProtocols) {
      await res.drain<void>().catchError((_) {});
      throw CarrierError('ws upgrade http ' + res.statusCode.toString(),
          httpStatus: res.statusCode);
    }
    final socket = await res.detachSocket();
    // 本 SDK 的 fromUpgradedSocket 无 key 参数(不复核 Accept;101 已判,
    // 鉴权真身是 cookie,可接受)。
    final ws = WebSocket.fromUpgradedSocket(socket, serverSide: false);
    // 协议级保活:网关侧默认 30s 心跳 ping;客户端同样 20s ping 穿透
    // 帧透传型代理(与旧 Downlink 相同的取舍)。
    ws.pingInterval = const Duration(seconds: 20);
    return RemoteMuxSocket._(ws);
  }

  static final Random _keyRng = Random.secure();

  /// 原始帧(按 streamId 路由的消费方自行过滤)。
  Stream<RemoteMuxFrame> get frames => _frames.stream;

  /// 对端关闭或出错时完成;先看 [failure]。
  Future<void> get done => _doneCompleter.future;

  /// 非 null 表示因错误断开(而非对端正常关闭)。
  Object? get failure => _failure;

  /// 开一条逻辑流。payload 形如 {args:{...}}(与 HTTP RPC 同形)。
  void open(String streamId, String endpoint, Map<String, dynamic> payload) {
    _send(jsonEncode(<String, dynamic>{
      'type': 'open',
      'streamId': streamId,
      'endpoint': endpoint,
      'payload': payload,
    }));
  }

  /// 取消一条逻辑流(幂等;未知 streamId 由对端忽略)。
  void cancel(String streamId) {
    _send(jsonEncode(<String, dynamic>{'type': 'cancel', 'streamId': streamId}));
  }

  void _send(String text) {
    try {
      _ws.add(text);
    } on Object catch (e) {
      // 对端已断时 add 抛错:帧丢失由 done 路径收敛成整代重建。
      _frames.addError(CarrierError('remote.mux send: ' + e.toString()));
    }
  }

  void _completeDone() {
    _failure ??= _ws.closeCode != null
        ? CarrierError('socket closed with code ' + _ws.closeCode.toString())
        : null;
    if (!_doneCompleter.isCompleted) _doneCompleter.complete();
  }

  /// 主动关闭(整代重建时由 controller 调;幂等)。
  Future<void> close() async {
    await _subscription.cancel();
    try {
      await _ws.close();
    } catch (_) {
      // 对端已断开时 close 可能抛错;忽略。
    }
    _completeDone();
    if (!_frames.isClosed) {
      await _frames.close();
    }
  }
}
