// 活体中转探针:用 App 同款 RelayLink(真实代码路径)直打生产网关,
// 经宿主插件数据腿落地真 dsh web,对 /pair/api/host(loopback 门内)做
// HTTP 往返断言。等价于手机 App 的完整数据面,无需装真机即可验证。
//
// 用法:dart run tool/live_relay_probe.dart [gateway] [adminKey]
//   默认 gateway=https://dsh.pan2017.cn;adminKey 取 DSH_MOBILE_ADMIN_KEY env。
// 配对流程同 e2e:/pair/start → /admin/pair/claim → /pair/confirm → 令牌;
// 结束自动吊销清理(临时宿主键 probe-relay-*.p2p,不扰真宿主)。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:singleman/connection/relay/relay_link.dart';
import 'package:singleman/connection/remote_link.dart';

const codeChars = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

Future<void> main(List<String> args) async {
  final gateway = args.isNotEmpty ? args[0] : 'https://dsh.pan2017.cn';
  final adminKey = Platform.environment['DSH_MOBILE_ADMIN_KEY'] ??
      (args.length > 1 ? args[1] : '');
  if (adminKey.isEmpty) {
    stderr.writeln('需 ADMIN_KEY:DSH_MOBILE_ADMIN_KEY env 或第二参数');
    exit(1);
  }
  final hostKey = 'probe-relay-${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}.p2p';

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body,
      {Map<String, String> headers = const {}}) async {
    final res = await fetch('$gateway$path',
        method: 'POST', body: jsonEncode(body), headers: headers);
    if (res.statusCode != 200) {
      throw 'POST $path → ${res.statusCode} ${res.body}';
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // ① 配对拿设备令牌(绑到临时宿主键 —— 真宿主控制腿不收别家 rsid,
  // 临时键无人应答 relay-open,故此探针验证「手机腿到网关」一段 +
  // host-offline 分流;真数据腿往返见下 ③ 复用真宿主键场景)。
  final rnd = DateTime.now().microsecondsSinceEpoch;
  final code = List.generate(10, (i) => codeChars[(rnd >> (i * 2)) % codeChars.length]).join();
  final secret = List.generate(40, (i) => codeChars[(rnd >> i) % codeChars.length]).join();
  final start = await post('/pair/start', {'code': code, 'secret': secret, 'device': 'relay-probe'});
  final claim = await post('/admin/pair/claim', {
    'code': code,
    'host_code': 'PRB2345',
    'host_label': 'relay-probe',
    'tunnel_host': hostKey,
  }, headers: {'authorization': 'Bearer $adminKey'});
  final confirm = await post('/pair/confirm', {
    'pairing_id': start['pairing_id'],
    'secret': secret,
    'claim_id': claim['claim_id'],
    'host_code': 'PRB2345',
  });
  final token = confirm['token'] as String;
  print('paired; token bound to $hostKey');

  // ② App 同款 RelayLink:临时宿主不在线 → 应走 host-offline(503)退避,
  // 状态在 connecting/down 间循环而绝不应 rejected(401/403 才是)。
  final link = await RelayLink.start(
    gatewayBase: Uri.parse(gateway),
    token: () => token,
  );
  final phases = <LinkPhase>[];
  final sub = link.states.listen((s) => phases.add(s.phase));
  await Future<void>.delayed(const Duration(seconds: 3));
  print('phases(3s): $phases');
  if (phases.contains(LinkPhase.rejected)) {
    print('FAIL: 503 host-offline 被误判 rejected(应为退避重试)');
  } else if (phases.contains(LinkPhase.down) || phases.contains(LinkPhase.connecting)) {
    print('host-offline 分流正确(退避重试,非终态)✅');
  }
  await sub.cancel();
  await link.dispose();

  // ③ 真宿主数据腿往返:改绑真宿主键重配一对,宿主插件在线 → ready →
  // 经代理对 dsh web 做真 HTTP 请求(/pair/api/host,loopback Host 过门)。
  final realHost = await _realHostKey();
  final rnd2 = DateTime.now().microsecondsSinceEpoch + 7;
  final code2 = List.generate(10, (i) => codeChars[(rnd2 >> (i * 2)) % codeChars.length]).join();
  final secret2 = List.generate(40, (i) => codeChars[(rnd2 >> i) % codeChars.length]).join();
  final start2 = await post('/pair/start', {'code': code2, 'secret': secret2, 'device': 'relay-probe-2'});
  final claim2 = await post('/admin/pair/claim', {
    'code': code2,
    'host_code': 'PRB3456',
    'host_label': 'relay-probe-2',
    'tunnel_host': realHost,
  }, headers: {'authorization': 'Bearer $adminKey'});
  final confirm2 = await post('/pair/confirm', {
    'pairing_id': start2['pairing_id'],
    'secret': secret2,
    'claim_id': claim2['claim_id'],
    'host_code': 'PRB3456',
  });
  final token2 = confirm2['token'] as String;
  print('paired to real host $realHost');

  final link2 = await RelayLink.start(
    gatewayBase: Uri.parse(gateway),
    token: () => token2,
  );
  const readyTimeout = Duration(seconds: 20);
  try {
    await link2.states
        .firstWhere((s) => s.phase == LinkPhase.tunnelUp)
        .timeout(readyTimeout);
    print('relay tunnelUp ✅ (proxy ${link2.proxyBase})');

    // 经代理打真 dsh web 的插件端点(loopback Host 命中三重门)。
    final socket = await Socket.connect('127.0.0.1', link2.proxyBase.port)
        .timeout(const Duration(seconds: 10));
    final resp = Completer<String>();
    final buf = StringBuffer();
    socket.listen((data) {
      buf.write(utf8.decode(data));
      if (buf.toString().contains('}') && !resp.isCompleted) resp.complete(buf.toString());
    }, onDone: () {
      if (!resp.isCompleted) resp.complete(buf.toString());
    });
    socket.write('GET /pair/api/host HTTP/1.1\r\n'
        'Host: 127.0.0.1:${link2.proxyBase.port}\r\n'
        'Connection: close\r\n\r\n');
    final body = await resp.future.timeout(const Duration(seconds: 15));
    await socket.close();
    final firstLine = body.split('\r\n').first;
    final jsonPart = body.indexOf('{') >= 0 ? body.substring(body.indexOf('{')) : '';
    print('HTTP via relay: $firstLine');
    print('body: $jsonPart');
    if (firstLine.contains('200') && jsonPart.contains('"label"')) {
      print('PASS ✅  App 代码路径经生产网关中转全链路通');
    } else {
      print('WARN: 往返完成但应答异常(见上)');
    }
  } on TimeoutException {
    print('FAIL: tunnelUp 超时(宿主 relay 控制腿/数据腿未就绪)');
  } finally {
    // 清理:吊销两个探针令牌。
    final jti1 = _jtiOf(token);
    final jti2 = _jtiOf(token2);
    for (final j in [jti1, jti2]) {
      try {
        await fetch('$gateway/auth/revoke',
            method: 'POST',
            body: jsonEncode({'jti': j}),
            headers: {'authorization': 'Bearer ${j == jti1 ? token : token2}'});
      } on Object {
        // 吊销失败不阻断汇报。
      }
    }
    await link2.dispose();
  }
  exit(0);
}

/// 真宿主键 = 本机插件 host 配置(cordis.patch.yml;loopback 形态读取)。
Future<String> _realHostKey() async {
  final res = await fetch('http://127.0.0.1:3080/pair/api/host',
      method: 'GET', headers: {'Host': '127.0.0.1:3080'});
  final j = jsonDecode(res.body) as Map<String, dynamic>;
  return j['host'] as String;
}

String _jtiOf(String token) {
  final payload = token.split('.')[1];
  final normalized = payload.replaceAll('-', '+').replaceAll('_', '/');
  final json = utf8.decode(base64Decode(
      normalized + '=' * ((4 - normalized.length % 4) % 4)));
  return (jsonDecode(json) as Map<String, dynamic>)['jti'] as String;
}

Future<({int statusCode, String body})> fetch(String url,
    {String method = 'GET', String? body, Map<String, String> headers = const {}}) async {
  final client = HttpClient();
  try {
    final req = await client.openUrl(method, Uri.parse(url));
    for (final e in headers.entries) {
      req.headers.set(e.key, e.value);
    }
    if (body != null) {
      req.headers.contentType = ContentType.json;
      req.write(body);
    }
    final res = await req.close().timeout(const Duration(seconds: 15));
    final text = await res.transform(utf8.decoder).join();
    return (statusCode: res.statusCode, body: text);
  } finally {
    client.close(force: true);
  }
}
