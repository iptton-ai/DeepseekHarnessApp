// Conformance(live):dsh 0.3.0-rc.2 活体对拍 —— 0.2.1-rc.1 → 0.3.0-rc.2 漂移中
// 「注册表钉不住、只能活体验证」的值面与行为,全部经 App 真实代码路径
// (ApiClient 翻译/归一层、alpha_wire 解码、ConnectionController 合成、Store)。
//
// 靶机:环境变量 DSH_LIVE_BASE(缺省 http://127.0.0.1:3080;桌面 App 重启后端口
// 漂移,lsof -nP -iTCP -sTCP:LISTEN | grep DeepSeek 查)。靶机不可达或
// dsh-mobile 插件缺席 → 全组自动 skip(CI 只跑 fixture)。
//
// 纪律:**只读为主** —— 不建会话、不发 prompt、不触发宿主侧写操作。唯一例外是
// 文末「冒烟」用例:需显式 DSH_LIVE_SMOKE_PROMPT=1,新建 1 个空白会话并只发
// 1 条短 prompt(消耗一次模型调用,宿主里留下 1 个会话)。follow 的
// activate:true 会后台恢复被打开的冷会话 —— follow 类用例因此优先挑
// agentAvailable=true(已活跃)的会话,没有才退回最新的 current 会话。
//
// NOTE: 不挂 TestWidgetsFlutterBinding —— 它把 HttpClient 换成恒 400 的假件;
// 这里全是纯 IO 契约用例。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/host_auth.dart';
import 'package:singleman/sessions/attachment_fetch.dart';
import 'package:singleman/sessions/feedback_store.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/team_store.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

final String base =
    Platform.environment['DSH_LIVE_BASE'] ?? 'http://127.0.0.1:3080';
final Uri baseUri = Uri.parse(base);

/// 冒烟用例的唯一 prompt(尽量短,压低 token 成本)。
const String kSmokePrompt = '请只回复两个字母:OK';

/// 显然不存在的会话 id(interruptByUser 对缺席目标是 no-op,活体实锤)。
const String kAbsentSession =
    'session-00000000-0000-4000-8000-000000000000';

/// 原始会话行:生成的 SessionSummary 钉在 0.1.1-rc.2(无 formatStatus /
/// agentAvailable,projections 是类型化块)—— 值面新字段一律读原始 JSON。
typedef SessionRow = Map<String, dynamic>;

Future<List<SessionRow>> listRows(ApiClient api) async {
  final value = await api.call<Map<String, dynamic>>(
    RpcMethods.sessionList,
    <String, dynamic>{},
    parse: (Map<String, dynamic> json) => json,
  );
  return (value['items'] as List).cast<SessionRow>();
}

/// 普通会话里格式就绪(current)者,按 updatedAt 新→旧。
List<SessionRow> currentOrdinary(List<SessionRow> rows) => rows
    .where((r) => r['origin'] != 'subagent' && r['formatStatus'] == 'current')
    .toList()
  ..sort((a, b) => ((b['updatedAt'] as num?) ?? 0)
      .compareTo((a['updatedAt'] as num?) ?? 0));

/// 行摘要 projections.values 里的 agentTeam 投影(没有 = null)。
Map<String, dynamic>? teamOf(SessionRow row) {
  final projections = row['projections'];
  final values = projections is Map ? projections['values'] : null;
  final team = values is Map ? values['agentTeam'] : null;
  return team is Map<String, dynamic> ? team : null;
}

/// RpcBusinessError 的可读信息(未知码折叠后,原文保留在 message 里)。
String errorMessageOf(RpcBusinessError e) {
  final json = e.error.toJson();
  return (json['code'] ?? '').toString() + ': ' + (json['message'] ?? '').toString();
}

Future<void> main() async {
  // 探测先于注册:插件缺席(无 auth-url)或主机不在 → 全组 skip。
  var hostUp = true;
  final probeAuth = HostAuth(baseUri: baseUri);
  try {
    await probeAuth.ensure().timeout(const Duration(seconds: 5));
  } on Object {
    hostUp = false;
  }
  probeAuth.dispose();
  final String? skip = hostUp
      ? null
      : 'no live dsh host on ' + base + ' (or dsh-mobile plugin absent)';
  const liveTimeout = Timeout(Duration(seconds: 60));

  /// 每用例一套真实栈:共享一把 cookie 的 ApiClient + ConnectionController。
  /// [withConnection] = false 时不开 mux(纯 HTTP 用例)。
  Future<({ApiClient api, ConnectionController? connection})> stack(
      {bool withConnection = false}) async {
    final auth = HostAuth(baseUri: baseUri);
    addTearDown(auth.dispose);
    await auth.ensure().timeout(const Duration(seconds: 5));
    final api = ApiClient(baseUri: baseUri, hostAuth: auth);
    addTearDown(api.dispose);
    if (!withConnection) return (api: api, connection: null);
    final connection = ConnectionController(
      baseUri: baseUri,
      hostAuth: auth,
      initialBackoff: const Duration(milliseconds: 300),
      maxBackoff: const Duration(seconds: 3),
    );
    addTearDown(connection.dispose);
    connection.start();
    await connection.snapshots
        .firstWhere((s) => s.phase == ConnectionPhase.ready)
        .timeout(const Duration(seconds: 15));
    return (api: api, connection: connection);
  }

  test(
      'cookie:活体 Set-Cookie 形状(dsh-auth-* / v<N>. 前缀 / HttpOnly / SameSite=Strict),HostAuth 产出可过网关',
      () async {
    final client = createDirectHttpClient();
    addTearDown(client.close);
    final authRes = await (await client
            .getUrl(baseUri.replace(path: '/pair/api/auth-url')))
        .close()
        .timeout(const Duration(seconds: 5));
    expect(authRes.statusCode, 200);
    final authBody = await utf8.decoder.bind(authRes).join();
    final url = (jsonDecode(authBody) as Map<String, dynamic>)['url'] as String;
    final token = Uri.parse(url).queryParameters['token'];
    expect(token, isNotNull);

    final exReq = await client.getUrl(baseUri
        .replace(path: '/', queryParameters: <String, String>{'token': token!}))
      ..followRedirects = false;
    final exRes = await exReq.close().timeout(const Duration(seconds: 5));
    await exRes.drain<void>();
    expect(exRes.statusCode, 303);
    final setCookies = exRes.headers[HttpHeaders.setCookieHeader] ?? const [];
    final authPair = setCookies
        .map((raw) => raw.split(';').first.trim())
        .firstWhere((pair) => pair.startsWith('dsh-auth-'));
    // App(host_auth.dart)只取「名=值」段原样回送、不解析值 —— 这里钉住
    // 它依赖的两个事实:名前缀、值非空;值前缀只钉版本族(v1./v2. ...),
    // 不钉具体版本与 payload 字段(deviceKind/nonce/loginAt 等 App 不读)。
    final eq = authPair.indexOf('=');
    expect(eq, greaterThan('dsh-auth-'.length));
    expect(authPair.substring(eq + 1), matches(RegExp(r'^v[0-9]+\.')));
    final attrs = setCookies.first.toLowerCase();
    expect(attrs, contains('httponly'));
    expect(attrs, contains('samesite=strict'));

    // HostAuth → 带这把 cookie 的探测腿过网关(0.3.0 端点 models/catalog)。
    final s = await stack();
    final v = await s.api.callValue<dynamic>(
        ConnectionController.kProbeEndpoint, <String, dynamic>{},
        parse: (dynamic v) => v);
    expect(v, isA<Map<String, dynamic>>());
  }, skip: skip, timeout: liveTimeout);

  test(
      'models/catalog:0.2.3-alpha.3 迁入 models 命名空间;值形状逐键未变,App 归一照旧;旧端点 404',
      () async {
    final s = await stack();
    final raw = await s.api.callValue<Map<String, dynamic>>(
        ConnectionController.kProbeEndpoint,
        <String, dynamic>{},
        parse: (dynamic v) => v as Map<String, dynamic>);
    expect(
      raw.keys.toSet(),
      containsAll(<String>['default', 'routableProviders', 'groups', 'failures']),
    );
    // 翻译表:sessionModels / hostDescribe → models/catalog + 归一。
    final viaTable = await s.api.call(
        RpcMethods.sessionModels, <String, dynamic>{},
        parse: SessionModelsValue.fromJson);
    expect(viaTable.current.provider, (raw['default'] as Map)['provider']);
    expect(viaTable.current.model, (raw['default'] as Map)['model']);
    final normalized =
        alphaNormalizeValue(RpcMethods.sessionModels, raw) as Map<String, dynamic>;
    expect(normalized['current'], raw['default']);
    expect(normalized['routable'], (raw['routableProviders'] as List).isNotEmpty);
    // 旧端点已退役:路由层 404(载波错误,无信封)。
    await expectLater(
      s.api.callValue<dynamic>('session/modelCatalog', <String, dynamic>{},
          parse: (dynamic v) => v),
      throwsA(isA<CarrierError>()
          .having((e) => e.httpStatus, 'httpStatus', 404)),
    );
  }, skip: skip, timeout: liveTimeout);

  test(
      'session/list:origin 词表 {null|subagent|side|rewind};行摘要不带 contextPressure/contextBreakdown',
      () async {
    final s = await stack();
    final rows = await listRows(s.api);
    expect(rows, isNotEmpty);
    for (final row in rows) {
      expect(
        <String?>{null, 'subagent', 'side', 'rewind'}.contains(row['origin']),
        isTrue,
        reason: '未知 origin: ' + row['origin'].toString(),
      );
    }
    // 0.2.2-alpha.2 projection-snapshot-scope:列表摘要不再携带上下文占用
    // (App 的 context meter 读「已打开会话」的 follow 基线,不读列表行)。
    for (final row in rows) {
      final projections = row['projections'];
      final values = projections is Map ? projections['values'] : null;
      if (values is! Map) continue;
      expect(values.containsKey('contextPressure'), isFalse,
          reason: '列表行不应带 contextPressure: ' + row['sessionId'].toString());
      expect(values.containsKey('contextBreakdown'), isFalse,
          reason: '列表行不应带 contextBreakdown: ' + row['sessionId'].toString());
    }
  }, skip: skip, timeout: liveTimeout);

  test(
      'session/projections:{kind, asOfSeq, values}(无 meta/error);agentTeam = {enabled, tasks} 且无 members',
      () async {
    final s = await stack();
    final rows = await listRows(s.api);
    final ordinary = currentOrdinary(rows);
    if (ordinary.isEmpty) {
      markTestSkipped('no current ordinary session on the live host');
      return;
    }
    final value = await s.api.callValue<Map<String, dynamic>?>(
      'session/projections',
      <String, dynamic>{
        'args': <String, dynamic>{
          'request': <String, dynamic>{'sessionId': ordinary.first['sessionId']},
        },
      },
      parse: (dynamic v) => v is Map<String, dynamic> ? v : null,
    );
    expect(value, isNotNull);
    expect(value!['kind'], 'sequenced');
    expect(value['asOfSeq'], isA<num>());
    expect(value['values'], isA<Map>());
    // wire 载荷不带宿主侧 ProjectionSnapshot 的 meta/error(停机单元报告)。
    expect(value.keys.toSet(), <String>{'kind', 'asOfSeq', 'values'});

    // agentTeam 投影:活体找得到就钉形状(找不到只记 skip,不算失败)。
    final withTeam = rows.where((r) => teamOf(r) != null).toList();
    if (withTeam.isEmpty) {
      markTestSkipped('no agentTeam projection on the live host');
      return;
    }
    for (final row in withTeam.take(5)) {
      final team = teamOf(row)!;
      expect(team['enabled'], isA<bool>(), reason: row['sessionId'].toString());
      expect(team['tasks'], isA<List>(), reason: row['sessionId'].toString());
      expect(team.containsKey('members'), isFalse,
          reason: 'agentTeam.members 已于 0.2.1-rc.2 移除: ' +
              row['sessionId'].toString());
      for (final task in (team['tasks'] as List).cast<Map<String, dynamic>>()) {
        expect(task['status'],
            anyOf('pending', 'in_progress', 'completed', 'deleted'));
      }
    }
  }, skip: skip, timeout: liveTimeout);
  test(
      'TeamStore 投影源端到端:enabled=true → ready(空 roster + 任务板);enabled=false → missing 入口隐藏',
      () async {
    final s = await stack(withConnection: true);
    final rows = await listRows(s.api);
    final ordinary = rows.where((r) => r['origin'] != 'subagent');
    final enabledOn = ordinary
        .where((r) => teamOf(r)?['enabled'] == true)
        .map((r) => r['sessionId'] as String)
        .firstOrNull;
    final enabledOff = ordinary
        .where((r) => teamOf(r)?['enabled'] == false)
        .map((r) => r['sessionId'] as String)
        .firstOrNull;
    if (enabledOn == null && enabledOff == null) {
      markTestSkipped('no agentTeam projection on the live host');
      return;
    }
    final sessions = SessionStore(api: s.api, connection: s.connection!);
    addTearDown(sessions.dispose);
    sessions.start();
    await sessions.refresh().timeout(const Duration(seconds: 30));
    final teams =
        TeamStore(api: s.api, connection: s.connection!, sessions: sessions);
    addTearDown(teams.dispose);
    if (enabledOn != null) {
      teams.setFocus(enabledOn);
      final snap = await teams.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.ready)
          .timeout(const Duration(seconds: 15));
      expect(snap.entryVisible, isTrue);
      expect(snap.members, isEmpty, reason: '成员归子代理导航,面板只剩任务板');
      expect(snap.tasks.every((t) => !t.deleted), isTrue);
    }
    if (enabledOff != null) {
      teams.setFocus(enabledOff);
      final snap = await teams.snapshots
          .firstWhere((s) => s.phase == TeamLoadPhase.missing)
          .timeout(const Duration(seconds: 15));
      expect(snap.entryVisible, isFalse);
    }
  }, skip: skip, timeout: liveTimeout);

  test(
      'remote.mux:握手 + session/control 基线/投影帧解码零协议错误;follow 快照带全量 projections 基线',
      () async {
    final s = await stack(withConnection: true);
    final connection = s.connection!;
    final errors = <Object>[];
    final errSub = connection.protocolErrors.listen(errors.add);
    addTearDown(errSub.cancel);

    final ordinary = currentOrdinary(await listRows(s.api));
    if (ordinary.isEmpty) {
      markTestSkipped('no current ordinary session on the live host');
      return;
    }
    // 优先已活跃会话(follow 的 activate 不引入额外冷恢复)。
    final target = ordinary
            .firstWhere((r) => r['agentAvailable'] == true,
                orElse: () => ordinary.first)['sessionId']
        as String;

    final sessions = SessionStore(api: s.api, connection: connection);
    addTearDown(sessions.dispose);
    sessions.start();
    await sessions.loadHistory(target).timeout(const Duration(seconds: 30));
    final log = sessions.logFor(target);
    expect(log.cursor, greaterThanOrEqualTo(0));
    // follow 基线 = 全量投影切面(列表行是部分基线):宿主级 boot 常量
    // imageLimits 一定在,标题/预设等持久键亦在。
    expect(log.projections['imageLimits'], isA<Map>());
    expect(log.projections.containsKey('title'), isTrue);
    expect(log.projections.containsKey('agentPreset'), isTrue);

    // 握手起 2.5s 内到达的 control 基线/投影帧全部可解(0.2.2-alpha.2 的
    // 多键帧若仍按单键解,会报「malformed session/control frame」)。
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    expect(errors, isEmpty, reason: '协议级畸形帧: ' + errors.toString());
  }, skip: skip, timeout: liveTimeout);

  test(
      'session/attachment:完整引用读回(字节/固有尺寸一致);旧 {attachmentId} 形状被网关拒(gateway/input-invalid)',
      () async {
    final s = await stack();
    final ordinary = currentOrdinary(await listRows(s.api));

    // 在最近若干会话的尾部日志里找消息图片块(只读:session/page)。
    ImageAttachmentRef? ref;
    String? owner;
    for (final row in ordinary.take(15)) {
      final page = await s.api.call(
        RpcMethods.sessionHistory,
        <String, dynamic>{
          'sessionId': row['sessionId'],
          // cursor 未知 → 不带 throughSeq(0.3.0 起可选;活体实锤大哨兵
          // 会被真宿主以 cut ≤ cursor 校验拒绝)。
          'maxMessages': 60,
        },
        parse: SessionHistoryValue.fromJson,
      );
      for (final entry in page.events.reversed) {
        final found = _firstImageRef(entry.event.data);
        if (found != null) {
          ref = found;
          owner = row['sessionId'] as String;
          break;
        }
      }
      if (ref != null) break;
    }
    if (ref == null || owner == null) {
      markTestSkipped('no image attachment found in recent live sessions');
      return;
    }

    // App 真实路径:AttachmentFetcher.fetch(sessionId, 完整引用)。
    final fetcher = AttachmentFetcher(api: s.api);
    final got = await fetcher.fetch(owner, ref);
    expect(got.bytes.length, ref.bytes, reason: '字节与引用声明一致(宿主核对)');
    final intrinsic = _pngSizeOf(got.bytes);
    if (intrinsic != null) {
      expect(intrinsic, (ref.width, ref.height), reason: '固有尺寸与引用一致');
    }
    expect(got.ref.attachmentId, ref.attachmentId);

    // 0.2.1-rc.1 的旧形状(strictObject 删除 attachmentId → 边界校验失败;
    // 活体实锤 0.3.0-rc.2 = gateway/input-invalid,App 未知码折叠为业务错)。
    await expectLater(
      s.api.call(
        RpcMethods.sessionAttachment,
        <String, dynamic>{'sessionId': owner, 'attachmentId': ref.attachmentId},
        parse: SessionAttachmentValue.fromJson,
      ),
      throwsA(isA<RpcBusinessError>().having(
          errorMessageOf, 'message', contains('input-invalid'))),
    );
  }, skip: skip, timeout: liveTimeout);

  test(
      'subagents/interruptByUser:只带 childSessionId 的精确参数被接受(缺席目标 no-op);0.2.1 旧载荷被网关拒',
      () async {
    final s = await stack();
    // App 翻译层:store 调用面仍带 parent/mode,args 只剩 childSessionId。
    final value = await s.api.call(
      RpcMethods.subagentInterrupt,
      <String, dynamic>{
        'parentSessionId': kAbsentSession,
        'childSessionId': kAbsentSession,
        'mode': 'continuable',
      },
      parse: SubagentInterruptValue.fromJson,
    );
    expect(value.accepted, isTrue, reason: '缺席目标 = accepted no-op');

    // 旧 0.2.1-rc.1 App 载荷(interruptByParent 的参数)打到新端点:
    // args 层参数描述符严格 → gateway/arguments-invalid(活体原文:args fields
    // do not match the descriptor: unexpected parentSessionId / mode)。
    await expectLater(
      s.api.callValue<dynamic>(
        'subagents/interruptByUser',
        <String, dynamic>{
          'args': <String, dynamic>{
            'childSessionId': kAbsentSession,
            'parentSessionId': kAbsentSession,
            'mode': 'continuable',
          },
        },
        parse: (dynamic v) => v,
      ),
      throwsA(isA<RpcBusinessError>().having(
          errorMessageOf, 'message', contains('arguments-invalid'))),
    );
  }, skip: skip, timeout: liveTimeout);

  test(
      'messageFeedback/list:活跃会话解析后的双层信封 {items}(FeedbackStore 端到端);未知会话 = 拒绝的调用',
      () async {
    final s = await stack(withConnection: true);
    final feedback = FeedbackStore(api: s.api, connection: s.connection!);
    addTearDown(feedback.dispose);
    final ordinary = currentOrdinary(await listRows(s.api));
    if (ordinary.isEmpty) {
      markTestSkipped('no current ordinary session on the live host');
      return;
    }
    final list = await feedback.list(ordinary.first['sessionId'] as String);
    expect(list, isA<List<FeedbackItem>>());
    // 不存在的会话 = 拒绝的调用(非 {ok:false} 业务结果)→ 可见失败。
    await expectLater(feedback.list(kAbsentSession),
        throwsA(isA<FeedbackStoreException>()));
  }, skip: skip, timeout: liveTimeout);

  test(
      '冒烟(显式 DSH_LIVE_SMOKE_PROMPT=1):新建空白会话 + 1 条 prompt → 事件流/多键投影帧/反馈读全链',
      () async {
    final s = await stack(withConnection: true);
    final connection = s.connection!;
    final errors = <Object>[];
    final errSub = connection.protocolErrors.listen(errors.add);
    addTearDown(errSub.cancel);
    final projectionFrames = <MuxFrameSessionProjection>[];
    final muxSub = connection.muxFrames
        .where((f) => f is MuxFrameSessionProjection)
        .cast<MuxFrameSessionProjection>()
        .listen(projectionFrames.add);
    addTearDown(muxSub.cancel);

    final sessions = SessionStore(api: s.api, connection: connection);
    addTearDown(sessions.dispose);
    sessions.start();
    final created = await sessions.createSession();
    await sessions.loadHistory(created.sessionId)
        .timeout(const Duration(seconds: 30));
    await sessions.promptText(created.sessionId, kSmokePrompt);

    final log = sessions.logFor(created.sessionId);
    final deadline = DateTime.now().add(const Duration(seconds: 150));
    bool settled() =>
        log.events.any((e) => e.type == 'assistant/message') &&
        log.events.any((e) => e.type == 'turn/end');
    while (!settled() && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    expect(log.events.any((e) => e.type == 'user/message'), isTrue,
        reason: '回显的用户消息');
    expect(log.events.any((e) => e.type == 'assistant/message'), isTrue,
        reason: '模型回复未到达(150s): ' +
            log.events.map((e) => e.type).toList().toString());
    expect(log.events.any((e) => e.type == 'turn/end'), isTrue);
    // 本会话的投影变更帧真实到达并被逐键解出(一帧多键 → 多个 mux 帧)。
    final mine =
        projectionFrames.where((f) => f.sessionId == created.sessionId);
    expect(mine, isNotEmpty, reason: '冒烟会话应有投影帧(标题/usage 等)');
    expect(errors, isEmpty, reason: '协议级畸形帧: ' + errors.toString());

    final feedback = FeedbackStore(api: s.api, connection: connection);
    addTearDown(feedback.dispose);
    expect(await feedback.list(created.sessionId), isA<List<FeedbackItem>>());
  },
      skip: Platform.environment['DSH_LIVE_SMOKE_PROMPT'] == '1'
          ? skip
          : 'smoke prompt opt-in via DSH_LIVE_SMOKE_PROMPT=1',
      timeout: const Timeout(Duration(minutes: 5)));
}

/// 在事件 data 里 DFS 找首个消息图片块的完整引用
/// ({type:'image', attachment:{attachmentId, mediaType, bytes, width, height}})。
ImageAttachmentRef? _firstImageRef(dynamic node, [int depth = 0]) {
  if (depth > 6) return null;
  if (node is List) {
    for (final child in node) {
      final found = _firstImageRef(child, depth + 1);
      if (found != null) return found;
    }
    return null;
  }
  if (node is! Map) return null;
  final attachment = node['attachment'];
  if (node['type'] == 'image' &&
      attachment is Map &&
      attachment['attachmentId'] is String &&
      attachment['mediaType'] is String &&
      attachment['bytes'] is num &&
      attachment['width'] is num &&
      attachment['height'] is num) {
    return ImageAttachmentRef(
      attachmentId: attachment['attachmentId'] as String,
      mediaType: attachment['mediaType'],
      bytes: (attachment['bytes'] as num).toInt(),
      width: (attachment['width'] as num).toInt(),
      height: (attachment['height'] as num).toInt(),
      name: attachment['name'] is String ? attachment['name'] as String : null,
    );
  }
  for (final child in node.values) {
    final found = _firstImageRef(child, depth + 1);
    if (found != null) return found;
  }
  return null;
}

/// 从字节头读 PNG 的固有尺寸(活体样本含 PNG;其它格式返回 null,不断言)。
(int, int)? _pngSizeOf(List<int> bytes) {
  if (bytes.length < 24 ||
      bytes[0] != 0x89 ||
      bytes[1] != 0x50 ||
      bytes[2] != 0x4e ||
      bytes[3] != 0x47) {
    return null;
  }
  int be32(int at) =>
      (bytes[at] << 24) |
      (bytes[at + 1] << 16) |
      (bytes[at + 2] << 8) |
      bytes[at + 3];
  return (be32(16), be32(20));
}
