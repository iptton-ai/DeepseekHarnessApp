// ApiClient 故障注入测试(打假主机,不打活体 3080)。
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

import '../helpers/fake_dsh_host.dart';

void main() {
  late FakeDshHost host;
  late ApiClient client;

  setUp(() async {
    host = await FakeDshHost.start();
    client = ApiClient(baseUri: host.baseUri);
  });

  tearDown(() async {
    client.dispose();
    await host.stop();
  });

  test('direct proxy policy is DIRECT for every target', () {
    // findProxy 只有 setter 在公开接口,策略函数独立导出供测试。
    expect(directProxy(Uri.parse('http://127.0.0.1:3080')), 'DIRECT');
    expect(directProxy(Uri.parse('http://192.168.1.10:3080')), 'DIRECT');
    final client = createDirectHttpClient();
    client.close();
  });

  test(r'probe round trip: envelope + typed value(modelCatalog = host.describe 的 alpha 归宿)', () async {
    // host.describe 已退役;探测腿 = session/modelCatalog,值经归一
    // (default→current)后按 SessionModelsValue 解析。
    final value = await client.call(
      RpcMethods.hostDescribe,
      <String, dynamic>{},
      parse: SessionModelsValue.fromJson,
    );
    expect(value.current.provider, 'fake');
    expect(value.current.model, 'fake-model');
    expect(value.groups.first.models, isNotEmpty);
  });

  test('business error folds into RpcBusinessError(RpcErrorBadRequest)', () async {
    host.businessError = true;
    await expectLater(
      client.call(RpcMethods.hostDescribe, <String, dynamic>{}, parse: HostDescribeValue.fromJson),
      throwsA(isA<RpcBusinessError>()
          .having((e) => e.error, 'error', isA<RpcErrorBadRequest>())),
    );
  });

  test('rpcId mismatch folds into CarrierError', () async {
    host.wrongRpcIdEcho = true;
    await expectLater(
      client.call(RpcMethods.hostDescribe, <String, dynamic>{}, parse: HostDescribeValue.fromJson),
      throwsA(isA<CarrierError>().having((e) => e.reason, 'reason', contains('rpcId'))),
    );
  });

  test('unary timeout folds into ApiTimeout', () async {
    host.hangDescribe = true;
    await expectLater(
      client.call(
        RpcMethods.hostDescribe,
        <String, dynamic>{},
        parse: HostDescribeValue.fromJson,
        timeout: const Duration(milliseconds: 150),
      ),
      throwsA(isA<ApiTimeout>()),
    );
  });

  test('host unreachable folds into CarrierError or ApiTimeout (never leaks)', () async {
    // Dart HttpClient 对连接失败有内部重试:refused 可能以超时形态浮出。
    // 纪律是「不泄漏原始异常、不假装成功」——两种折叠都可接受。
    final tmp = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final deadPort = tmp.port;
    await tmp.close();
    final dead = ApiClient(baseUri: Uri.parse('http://127.0.0.1:' + deadPort.toString()));
    try {
      await expectLater(
        dead.call(RpcMethods.hostDescribe, <String, dynamic>{}, parse: HostDescribeValue.fromJson,
            timeout: const Duration(seconds: 2)),
        throwsA(anyOf(isA<CarrierError>(), isA<ApiTimeout>())),
      );
    } finally {
      dead.dispose();
    }
  });

  test('idempotent read auto-retries transient 5xx once (skills/list)', () async {
    // 瞬态载波故障(网关打嗝):幂等读补一发重试后成功 —— 用户无感自愈。
    host.failSkillsListTimes = 1;
    final value = await client.callValue<dynamic>(
      RpcMethods.skillList,
      <String, dynamic>{'sessionId': 'session-s1'},
      parse: (dynamic v) => v,
    );
    expect(value, isA<Map<String, dynamic>>());
    expect(value['skills'], isA<List>());
  });

  test('non-idempotent history does NOT auto-retry at ApiClient layer', () async {
    // session/history 不在幂等读白名单(重试归 store 层的重试循环管):
    // 500 只打一次,立即上抛 —— 写/重操作绝不盲目自动重发。
    host.failSessionHistoryTimes = 1;
    await expectLater(
      client.callValue<dynamic>(
        RpcMethods.sessionHistory,
        <String, dynamic>{'sessionId': 's', 'throughSeq': 1},
        parse: (dynamic v) => v,
      ),
      throwsA(isA<CarrierError>().having((e) => e.httpStatus, 'status', 500)),
    );
    expect(host.historyCalls, 1);
  });
}
