// vstream 本地回环代理测试:真实 ServerSocket + 内存假 DataChannel。
// 假「Mac 侧」= 按真实 HTTP 语义应答的 echo 主机(收齐请求头+content-length
// 的 body 后回 200 + echo body + CLOSE),对齐 dsh-mobile live-smoke 的
// vstream 往返校验形态。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/p2p/vstream_codec.dart';
import 'package:singleman/connection/p2p/vstream_proxy.dart';
import '../../helpers/fake_rtc_channel.dart';

Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 50));

void main() {
  test('HTTP 经代理穿越假通道:状态行/头/body 完整往返', () async {
    final proxy = await VstreamProxy.bind();
    final (phone, mac) = FakeChannel.pair();
    FakeMacHttp(mac);
    proxy.attach(phone);

    final req = await HttpClient().getUrl(proxy.base.replace(path: '/api/host.describe'));
    req.headers.set('x-probe', '1');
    final res = await req.close();
    expect(res.statusCode, 200);
    final body = await res.transform(utf8.decoder).join();
    expect(body, contains('GET /api/host.describe HTTP/1.1'));
    // Dart 把下行请求头名规范化为小写回显;断言按小写。
    expect(body, contains('x-probe: 1'));
    expect(body.toLowerCase(), contains('host: 127.0.0.1:${proxy.port}'),
        reason: 'Host 头天然 loopback(dsh 信任围栏前提)');

    await proxy.dispose();
  });

  test('对端 CLOSE:响应送达后连接收尾,桥接流清账', () async {
    final proxy = await VstreamProxy.bind();
    final (phone, mac) = FakeChannel.pair();
    final macHttp = FakeMacHttp(mac);
    proxy.attach(phone);

    final req = await HttpClient().getUrl(proxy.base.replace(path: '/x'));
    final res = await req.close();
    final body =
        await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 5));
    expect(body, contains('GET /x'));
    expect(macHttp.openSids.length, 1);
    // Mac 发 CLOSE 后代理清账(容忍一拍事件循环)。
    await pump();
    expect(proxy.streamCount, 0);

    await proxy.dispose();
  });

  test('并发多流:两个请求 sid 互不串流', () async {
    final proxy = await VstreamProxy.bind();
    final (phone, mac) = FakeChannel.pair();
    FakeMacHttp(mac);
    proxy.attach(phone);

    final c = HttpClient();
    final f1 = () async {
      final r = await (await c.getUrl(proxy.base.replace(path: '/one'))).close();
      return r.transform(utf8.decoder).join();
    }();
    final f2 = () async {
      final r = await (await c.getUrl(proxy.base.replace(path: '/two'))).close();
      return r.transform(utf8.decoder).join();
    }();
    final bodies = await Future.wait([f1, f2]).timeout(const Duration(seconds: 5));
    expect(bodies[0], contains('GET /one'));
    expect(bodies[1], contains('GET /two'));

    await proxy.dispose();
  });

  test('DataChannel 死亡:桥接流断开;新通道接入后同一端口恢复服务', () async {
    final proxy = await VstreamProxy.bind();
    final (phone, mac) = FakeChannel.pair();
    FakeMacHttp(mac);
    proxy.attach(phone);

    final c = HttpClient();
    final r1 = await (await c.getUrl(proxy.base.replace(path: '/before'))).close();
    final b1 = await r1.transform(utf8.decoder).join();
    expect(b1, contains('/before'));

    phone.die();
    await pump();

    final (phone2, mac2) = FakeChannel.pair();
    FakeMacHttp(mac2);
    proxy.attach(phone2);
    final r2 = await (await c.getUrl(proxy.base.replace(path: '/after'))).close();
    final b2 = await r2.transform(utf8.decoder).join().timeout(const Duration(seconds: 5));
    expect(b2, contains('/after'));

    await proxy.dispose();
  });

  test('通道未就绪先 accept:attach 后冲刷 pending,请求不丢', () async {
    final proxy = await VstreamProxy.bind();
    final (latePhone, lateMac) = FakeChannel.pair();
    FakeMacHttp(lateMac);

    final c = HttpClient();
    final f = () async {
      final r = await (await c.getUrl(proxy.base.replace(path: '/late'))).close();
      return r.transform(utf8.decoder).join();
    }();
    await pump();
    proxy.attach(latePhone);
    final body = await f.timeout(const Duration(seconds: 5));
    expect(body, contains('GET /late'));

    await proxy.dispose();
  });

  test('上行大 body 按 16KB 分片(40000 → ≥3 个 DATA 帧)', () async {
    final proxy = await VstreamProxy.bind();
    final (phone, mac) = FakeChannel.pair();
    FakeMacHttp(mac);
    proxy.attach(phone);

    final big = List<int>.generate(40000, (i) => 0x61 + (i % 26));
    final req = await HttpClient().postUrl(proxy.base.replace(path: '/big'));
    // 显式 content-length(默认 chunked 会让假 Mac 的 content-length 解析落空)。
    req.contentLength = big.length;
    req.add(big);
    final res = await req.close();
    final echoed = await res
        .fold<List<int>>([], (acc, c) => acc..addAll(c))
        .timeout(const Duration(seconds: 10));
    // echo = 请求头(~123B)+ body 整段回传。
    expect(echoed.length, greaterThan(big.length));
    expect(echoed.sublist(echoed.length - 26), big.sublist(big.length - 26),
        reason: 'body 尾部原样回传');

    final d = VstreamDemuxer();
    var dataFrames = 0;
    for (final f in phone.sentLog) {
      d.add(f);
      for (final frame in d.frames) {
        if (frame.op == VstreamOp.data) dataFrames++;
      }
      d.frames.clear();
    }
    expect(dataFrames, greaterThanOrEqualTo(3));

    await proxy.dispose();
  });
}
