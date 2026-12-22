// 测试用假 DSH 主机(dsh 0.1.2-alpha 路由形状):cookie 兑换 + 单一
// remote.mux 流 WS + 斜杠端点 HTTP(信封 payload 恒 {args:{...}})。
// 纪律:假主机必须镜像真实路由形状,否则域测试全绿、活体必炸。
//
// 形态对照(真源:monorepo tag dsh-v0.1.2-alpha.2):
// - /api 前缀一切请求(含 WS upgrade)可被网关模式 Bearer 拦截;
//   cookie 兑换走 GET /?token=(303 + Set-Cookie dsh-auth-*);
//   /pair/api/auth-url 由 dsh-mobile 插件供给(假主机一并仿真)。
// - WS /api/remote.mux:client {type:'open',streamId,endpoint,payload} →
//   server {type:'item',streamId,value} / {type:'error'} / {type:'end'}。
//   内建端点:$events(ready/emit/waterfall/cancel)、session/control
//   (baseline/queue/jobs/projection)、session/follow(snapshot/event)、
//   workspace/follow(baseline/upsert/remove/order/archived)。
// - HTTP 端点 <ns>/<method> 斜杠命名;应答 waterfall 走 POST
//   /api/$events/result {args:{clientId,eventId,outcome}}。
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

class FakeDshHost {
  FakeDshHost._(this._server);
  final HttpServer _server;

  final muxSockets = <WebSocket>[];
  final hostSockets = <WebSocket>[];

  /// 网关模式:非 null 时,Authorization 不等于此值的 /api 请求一律 401。
  /// null = 直连形态(不校验)。
  String? requireBearerToken;

  /// 网关模式下收到的实际 Authorization 头(断言用)。
  final seenAuthorizations = <String>[];

  bool _authorized(HttpRequest req) {
    if (requireBearerToken == null) return true;
    final auth = req.headers.value('Authorization') ?? '';
    seenAuthorizations.add(auth);
    return auth == 'Bearer ' + requireBearerToken!;
  }

  int describeCalls = 0;
  int listCalls = 0;
  int historyCalls = 0;

  /// 接下来 N 次 session/page 返回 HTTP 500(载波错误,可重试);0 = 正常。
  int failSessionHistoryTimes = 0;

  /// 接下来 N 次 skills/list 返回 HTTP 500(载波错误);0 = 正常。
  int failSkillsListTimes = 0;

  /// session/follow 开流但永不下发快照(半死连接;快照超时回归靶)。
  bool hangFollowSnapshot = false;
  bool hangDescribe = false;

  /// $events 开流但永不下发 ready 帧(WS 腿握手超时的回归靶;
  /// 与 hangDescribe 分离 —— 探测腿挂起不再拖住握手,见 controller
  /// ready-wins 竞速)。
  bool hangEventsReady = false;
  bool wrongRpcIdEcho = false;
  bool businessError = false;

  // ── workspaceFiles 状态(0.2.1 workspace-files 假面)──────────────────
  /// [scopeId][path] → 完整文件文本(\n 分行;末尾 \n = 终止符不产空行)。
  final workspaceFiles = <String, Map<String, String>>{};

  /// read 调用次数与最近一次 args 断言(信封形状回归靶)。
  int workspaceFileReadCalls = 0;
  Map<String, dynamic>? lastWorkspaceFileArgs;

  /// 非空时:下一次 workspaceFiles/read 返回该业务失败
  /// {code,message}(not-text / too-large 靶),然后清空。
  Map<String, dynamic>? failNextWorkspaceFileRead;

  /// 假页大小(行):缩小页让分页行为在小文件上可观测。
  int workspaceFilePageSize = 2;

  /// 非空时挂住 session/list 响应(complete 即放行)。
  Completer<void>? listGate;

  /// 按会话覆写 follow 快照的 projections.values
  /// (默认只带 imageLimits;测试全量基线清除语义时登记完整键集)。
  final historyProjectionOverrides = <String, Map<String, dynamic>>{};
  final sessions = <String, List<Map<String, dynamic>>>{};

  // ── agentTeams 状态(experimental agent-team 假面)────────────────────
  /// 默认关(false = 三端点 404,对齐未装 profile 的宿主);团队测试打开。
  bool enableAgentTeams = false;

  /// view 响应的 roster 行(TeamMemberView 原形状)。
  List<Map<String, dynamic>> teamMembers = <Map<String, dynamic>>[];

  /// view 响应的任务行(TeamTaskView 原形状;mutation 原地推进)。
  List<Map<String, dynamic>> teamTasks = <Map<String, dynamic>>[];
  int nextTeamTaskNo = 0;

  /// 非空时:下一次 createTask/updateTask 返回该业务失败信封
  /// {code,message}(team-task-conflict / team-rejected),然后清空。
  Map<String, dynamic>? failNextTeamMutation;

  /// agentTeams/setEnabled(0.3.0)落点:按会话保存的 Team 模式 + 最近入参。
  bool teamModeEnabled = false;
  Map<String, dynamic>? lastTeamSetEnabledArgs;

  /// 往某会话追加一条 team/* 事件并推 follow 帧(TeamStore 触发器的
  /// 回归靶;形状 = projection.ts 的 v2 事件)。
  void pushTeamEvent(
    String sessionId, {
    required String type,
    required Map<String, dynamic> data,
  }) {
    final events = sessions.putIfAbsent(sessionId, () => <Map<String, dynamic>>[]);
    final seq = events.isEmpty ? 0 : (events.last['seq'] as int) + 1;
    pushSessionEvent(sessionId, <String, dynamic>{
      'seq': seq,
      'time': DateTime.now().millisecondsSinceEpoch,
      'type': type,
      'data': data,
    });
  }

  final summaries = <Map<String, dynamic>>[];
  final promptRequests = <Map<String, dynamic>>[];
  final createRequests = <Map<String, dynamic>>[];
  final respondCalls = <Map<String, dynamic>>[];
  // eventId -> 待应答类别(approval/question)
  final pendingRespondable = <String, String>{};
  // eventId -> 仍待决的 waterfall 帧原文($events 流重开不重放 —— alpha
  // 语义:waterfall 不跨代重放;保留仅供测试检视)。
  final replayable = <String, Map<String, dynamic>>{};
  bool rejectNextRespond = false;
  String nextRespondRejectReason = 'not-pending';
  int nextSessionNo = 1;
  final workspaces = <Map<String, dynamic>>[
    <String, dynamic>{
      'workspaceId': 'ws-default',
      'path': '/tmp/fake-workspace',
      'title': 'fake workspace',
      'sessionIds': <String>[],
      'createdAt': '2026-08-14T00:00:00Z',
      'updatedAt': '2026-08-14T00:00:00Z',
    },
  ];

  // ── remote.mux 流注册 ─────────────────────────────────────────────────

  /// 当前 $events 代际 clientId($events/result 校验 + 断言用)。
  String? eventClientId;
  final _eventStreams = <String>[]; // streamIds
  final _controlStreams = <String>[];
  final _workspaceStreams = <String>[];
  // ownerKey(sessionId / childSessionId)→ streamId(session/follow)。
  final _followStreams = <String, String>{};
  /// 收到的 session/follow 请求体(args.request,按到达序;断言请求面用,
  /// 如 0.3.0 的 activate:true)。
  final followRequests = <Map<String, dynamic>>[];

  static Future<FakeDshHost> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    return _serve(server);
  }

  static Future<FakeDshHost> startOnPort(int port) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    return _serve(server);
  }

  static FakeDshHost _serve(HttpServer server) {
    final host = FakeDshHost._(server);
    server.listen((req) => host._handle(req));
    return host;
  }

  int get port => _server.port;
  Uri get baseUri => Uri.parse('http://127.0.0.1:' + port.toString());

  Future<void> _handle(HttpRequest req) async {
    final path = req.uri.path;
    // 网关模式:全部 /api(含 WS upgrade 与导出下载)统一 Bearer 校验。
    if (path.startsWith('/api/') && !_authorized(req)) {
      req.response.statusCode = 401;
      req.response.write('{"error":"Unauthorized"}');
      await req.response.close();
      return;
    }
    // ── cookie 铸造链路(dsh-mobile 插件 + dsh web 根兑换的仿真)──────
    if (req.method == 'GET' && path == '/pair/api/auth-url') {
      await _json(req, 200, {
        'ok': true,
        'url': 'http://127.0.0.1:$port/?token=fake-launch-token',
      });
      return;
    }
    if (req.method == 'GET' && path == '/' &&
        req.uri.queryParameters['token'] != null) {
      req.response.statusCode = 303;
      req.response.headers.set('Location', '/');
      req.response.headers.set(
        'Set-Cookie',
        'dsh-auth-fake=v1.fake-signed; Max-Age=2592000; Path=/; HttpOnly; SameSite=Strict',
      );
      await req.response.close();
      return;
    }

    // ── 探测/模型目录(host.describe 与 session.models 的 alpha 归宿)────
    if (req.method == 'POST' && path == '/api/models/catalog') {
      describeCalls += 1;
      final body = await utf8.decoder.bind(req).join();
      final envelope = jsonDecode(body) as Map<String, dynamic>;
      if (hangDescribe) {
        // 永不响应:挂起请求,让客户端超时。
        return;
      }
      final rpcId = wrongRpcIdEcho ? 'wrong-rpc-id' : envelope['rpcId'] as String;
      if (businessError) {
        await _bizError(req, rpcId, 'bad-request', const {
          'issues': <Map<String, dynamic>>[],
        });
        return;
      }
      await _ok(req, rpcId, {
        'default': {'provider': 'fake', 'model': 'fake-model'},
        'routableProviders': ['fake'],
        'groups': [
          {
            'id': 'fake',
            'name': 'Fake Provider',
            'models': [
              {
                'id': 'fake-model',
                'name': 'Fake Model',
                'reasoning': {
                  'efforts': [
                    {'id': 'low', 'name': 'Low'},
                    {'id': 'high', 'name': 'High'},
                  ],
                  'defaultEffort': 'high',
                },
              },
              {'id': 'fake-mini', 'name': 'Fake Mini'},
            ],
          },
        ],
        'failures': <Map<String, dynamic>>[],
      });
      return;
    }
    if (req.method == 'POST' && path == '/api/session/list') {
      listCalls += 1;
      final body = await utf8.decoder.bind(req).join();
      final envelope = jsonDecode(body) as Map<String, dynamic>;
      // 门闸:非空时挂住响应(测试制造「HTTP 响应慢于 WS 帧」竞态)。
      final gate = listGate;
      if (gate != null) await gate.future;
      await _ok(req, envelope['rpcId'] as String, {'items': summaries});
      return;
    }
    if (req.method == 'POST' && path == '/api/session/page') {
      historyCalls += 1;
      final body = await utf8.decoder.bind(req).join();
      final envelope = jsonDecode(body) as Map<String, dynamic>;
      final args = _argsOf(envelope);
      final request = args['request'] as Map<String, dynamic>;
      final address = request['address'] as Map<String, dynamic>;
      if (failSessionHistoryTimes > 0) {
        failSessionHistoryTimes -= 1;
        req.response.statusCode = 500;
        req.response.write('boom');
        await req.response.close();
        return;
      }
      final sessionId = address['kind'] == 'subagent'
          ? address['childSessionId'] as String
          : address['sessionId'] as String;
      final beforeSeq = request['beforeSeq'] as int?;
      final events = (sessions[sessionId] ?? <Map<String, dynamic>>[])
          .where((e) => beforeSeq == null || (e['seq'] as int) < beforeSeq)
          .toList(growable: false);
      final override = historyProjectionOverrides[sessionId];
      await _ok(req, envelope['rpcId'] as String, {
        'records': [
          for (final e in events) <String, dynamic>{'type': 'event', 'event': e},
        ],
        'hasMore': false,
        // page 不带 projections(快照/follow 才带);保留兼容字段无害。
        'projections': {
          'asOfSeq': events.isEmpty ? -1 : (events.last['seq'] as int),
          'values': override ??
              {
                'imageLimits': {
                  'maxImageBytes': 10 * 1024 * 1024,
                  'maxImagesPerMessage': 4,
                  'maxMessageImageBytes': 40 * 1024 * 1024,
                  'maxImagePixels': 8000 * 8000,
                  'maxImageDimension': 8000,
                  'mediaTypes': ['image/png', 'image/jpeg', 'image/webp', 'image/gif'],
                },
              },
        },
      });
      return;
    }
    if (req.method == 'POST' && path == '/api/session/create') {
      final envelope = await _envelope(req);
      final payload = _requestOf(envelope);
      createRequests.add(payload);
      if (payload['workspaceId'] != null && payload['cwd'] != null) {
        await _bizError(req, envelope['rpcId'] as String, 'bad-request', const {
          'issues': <Map<String, dynamic>>[],
        });
        return;
      }
      final sessionId = 'session-fake-' + (nextSessionNo++).toString();
      sessions[sessionId] = <Map<String, dynamic>>[];
      summaries.add(<String, dynamic>{
        'sessionId': sessionId,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
        'running': false,
        'blank': true,
      });
      for (final ws in workspaces) {
        (ws['sessionIds'] as List).add(sessionId);
        _broadcastWorkspaceFrame(<String, dynamic>{
          'type': 'upsert',
          'workspace': ws,
        });
      }
      await _ok(req, envelope['rpcId'] as String, {
        'sessionId': sessionId,
        if (payload['agentPreset'] != null) 'agentPreset': payload['agentPreset'],
      });
      return;
    }
    if (req.method == 'POST' && path == '/api/session/prompt') {
      final envelope = await _envelope(req);
      promptRequests.add(_requestOf(envelope));
      await _ok(req, envelope['rpcId'] as String, {'accepted': true});
      return;
    }
    if (req.method == 'POST' && path == r'/api/$events/result') {
      final envelope = await _envelope(req);
      final args = _argsOf(envelope);
      respondCalls.add(args);
      final eventId = args['eventId'] as String?;
      if (rejectNextRespond) {
        rejectNextRespond = false;
        await _bizError(req, envelope['rpcId'] as String,
            nextRespondRejectReason, const {});
        return;
      }
      if (eventId == null || !pendingRespondable.containsKey(eventId)) {
        await _bizError(req, envelope['rpcId'] as String, 'not-pending', const {});
        return;
      }
      pendingRespondable.remove(eventId);
      replayable.remove(eventId);
      await _ok(req, envelope['rpcId'] as String, null);
      return;
    }
    if (req.method == 'POST' && path == '/api/session/updateQueue') {
      final envelope = await _envelope(req);
      final payload = _requestOf(envelope);
      final action = payload['action'] as Map<String, dynamic>;
      final sid = payload['sessionId'] as String;
      final items = _queues[sid] ?? <Map<String, dynamic>>[];
      if (action['kind'] == 'remove') {
        final before = items.length;
        items.removeWhere((i) => i['id'] == payload['itemId']);
        _queues[sid] = items;
        _broadcastControlFrame({
          'type': 'queue',
          'sessionId': sid,
          'items': items,
        });
        if (items.length == before) {
          await _bizError(req, envelope['rpcId'] as String,
              'queue-item-not-found', {'itemId': payload['itemId']});
          return;
        }
      }
      await _ok(req, envelope['rpcId'] as String, {'accepted': true});
      return;
    }
    if (req.method == 'POST' && path == '/api/session/cancel') {
      final envelope = await _envelope(req);
      await _ok(req, envelope['rpcId'] as String, {'accepted': true});
      return;
    }
    if (req.method == 'POST' && path == '/api/session/selectModel') {
      final envelope = await _envelope(req);
      final payload = _requestOf(envelope);
      final selected = <String, dynamic>{
        'provider': payload['provider'],
        'model': payload['model'],
      };
      if (payload['reasoningEffort'] is String) {
        selected['reasoningEffort'] = payload['reasoningEffort'];
      }
      await _ok(req, envelope['rpcId'] as String, {'selected': selected});
      return;
    }
    if (req.method == 'POST' && path == '/api/session/search') {
      final envelope = await _envelope(req);
      final payload = _requestOf(envelope);
      final query = payload['query'] as String;
      final items = <Map<String, dynamic>>[
        for (final s in summaries)
          if ((s['cwd'] as String? ?? '').contains(query))
            {'sessionId': s['sessionId'], 'snippet': 'matched ' + query},
      ];
      await _ok(req, envelope['rpcId'] as String,
          {'items': items, 'hasMore': false});
      return;
    }
    if (req.method == 'POST' && path == '/api/session/fork') {
      final envelope = await _envelope(req);
      final payload = _requestOf(envelope);
      final src = payload['sessionId'] as String;
      if (!(sessions.containsKey(src))) {
        await _bizError(req, envelope['rpcId'] as String, 'session-not-found',
            {'sessionId': src});
        return;
      }
      final forkId = 'session-fake-fork-' + (nextSessionNo++).toString();
      sessions[forkId] = List<Map<String, dynamic>>.of(sessions[src] ?? <Map<String, dynamic>>[]);
      summaries.add(<String, dynamic>{
        'sessionId': forkId,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
        'running': false,
        'blank': false,
        'cwd': '/tmp/fake',
      });
      await _ok(req, envelope['rpcId'] as String, {'sessionId': forkId});
      return;
    }
    if (req.method == 'POST' && path == '/api/session/rename') {
      final envelope = await _envelope(req);
      final payload = _requestOf(envelope);
      final title = (payload['title'] as String).trim();
      if (title.isEmpty) {
        await _bizError(req, envelope['rpcId'] as String, 'title-invalid',
            {'sessionId': payload['sessionId']});
        return;
      }
      await _ok(req, envelope['rpcId'] as String, {'title': title, 'seq': 999});
      return;
    }
    if (req.method == 'POST' && path == '/api/workspaceFiles/read') {
      // 契约(codegen 快照 WorkspaceFilesReadArgs/WorkspaceFileText):
      // args 平铺 {path, range:{offset?,limit?}, workspaceFileScopeId};
      // 值 = {offset, text, lines, eof, absolutePath, version, bytes?}。
      workspaceFileReadCalls += 1;
      final envelope = await _envelope(req);
      final rpcId = envelope['rpcId'] as String;
      if (failNextWorkspaceFileRead != null) {
        final fail = failNextWorkspaceFileRead!;
        failNextWorkspaceFileRead = null;
        await _bizError(req, rpcId, fail['code'] as String,
            {'message': fail['message']});
        return;
      }
      final args = _argsOf(envelope);
      lastWorkspaceFileArgs = args;
      final scopeId = args['workspaceFileScopeId'] as String?;
      final filePath = args['path'] as String? ?? '';
      final content = workspaceFiles[scopeId]?[filePath];
      if (content == null) {
        await _bizError(req, rpcId, 'bad-request', {'message': 'not found'});
        return;
      }
      final range = (args['range'] as Map<String, dynamic>?) ?? const {};
      final offset = ((range['offset'] as num?) ?? 1).toInt();
      final limit = (range['limit'] as num?)?.toInt();
      // 宿主语义:末尾 \n 终止最后一行,不产空行。
      var all = content.split('\n');
      if (all.isNotEmpty && all.last.isEmpty && content.endsWith('\n')) {
        all = all.sublist(0, all.length - 1);
      }
      final pageSize = limit ?? workspaceFilePageSize;
      final end = math.min(all.length, offset - 1 + pageSize);
      final window = (offset - 1 < all.length && offset >= 1)
          ? all.sublist(math.max(0, offset - 1), math.max(offset - 1, end))
          : <String>[];
      await _ok(req, rpcId, {
        'offset': offset,
        'text': window.join('\n'),
        'lines': window.length,
        'eof': offset - 1 + window.length >= all.length,
        'absolutePath': '/fake/ws/' + filePath,
        'version': 'v1',
        'bytes': content.length,
      });
      return;
    }
    if (req.method == 'GET' && path == '/api/session.export') {
      // 最小合法 ZIP(空档案的 22 字节 EOCD)。
      final zip = <int>[0x50, 0x4b, 0x05, 0x06, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
      req.response.statusCode = 200;
      req.response.headers.contentType = ContentType.binary;
      req.response.add(zip);
      await req.response.close();
      return;
    }
    if (req.method == 'POST' &&
        (path == '/api/goals/create' ||
            path == '/api/goals/edit' ||
            path == '/api/goals/pause' ||
            path == '/api/goals/resume' ||
            path == '/api/goals/complete')) {
      final envelope = await _envelope(req);
      final args = _argsOf(envelope);
      final ref = args['ref'] as Map<String, dynamic>?;
      final id = (ref?['id'] as String?) ?? 'goal-1';
      final rev = (ref?['revision'] as int?) ?? 0;
      await _ok(req, envelope['rpcId'] as String, {
        'id': id,
        'revision': rev + 1,
        'objective': 'fake',
        'phase': 'active',
        'maxGoalRounds': 10,
        'roundsStarted': 0,
        'createdAt': 0,
        'updatedAt': 0,
        'activation': 'armed',
      });
      return;
    }
    if (req.method == 'POST' && path == '/api/goals/clear') {
      final envelope = await _envelope(req);
      await _ok(req, envelope['rpcId'] as String, {'cleared': true});
      return;
    }
    if (req.method == 'POST' && path == '/api/skills/list') {
      final envelope = await _envelope(req);
      if (failSkillsListTimes > 0) {
        failSkillsListTimes -= 1;
        await _json(req, 500, <String, dynamic>{'error': 'skills boom'});
        return;
      }
      // 实测活体主机:skill.list 按 sessionId 寻址(从会话头解析项目
      // 根目录);缺参直接 bad-request —— 假主机锁同一契约。
      final args = _argsOf(envelope);
      final request = args['request'];
      if (request is! Map<String, dynamic> ||
          request['sessionId'] is! String) {
        await _bizError(
            req, envelope['rpcId'] as String, 'bad-request', const {});
        return;
      }
      await _ok(req, envelope['rpcId'] as String, {
        'skills': [
          {
            'name': 'deploy',
            'description': '部署到目标环境',
            'whenToUse': '当用户要求部署时',
            'modelInvocable': true,
          },
          {
            'name': 'docs',
            'description': '生成文档',
            'modelInvocable': false,
          },
        ],
      });
      return;
    }
    if (path == '/api/remote.mux') {
      if (req.method != 'GET') {
        req.response.statusCode = 404;
        await req.response.close();
        return;
      }
      final ws = await WebSocketTransformer.upgrade(req);
      muxSockets.add(ws);
      hostSockets.add(ws); // 单流形态:两条集合都登记(兼容旧断言)。
      ws.listen((data) => _onMuxMessage(ws, data),
          onDone: () {
        muxSockets.remove(ws);
        hostSockets.remove(ws);
      });
      return;
    }
    // ── agentTeams(dsh 0.1.5 experimental;enableAgentTeams 门控)──────
    // 形状对照:packages/experimental/agent-team/src/index.ts;wire 参数
    // 名 = TS 参数名逐字(agent/request)。缺省 404 = 宿主未装
    // experimental profile 的降级回归靶。
    if (path == '/api/agentTeams/view') {
      final envelope = await _envelope(req);
      if (!enableAgentTeams) {
        req.response.statusCode = 404;
        req.response.write('not found');
        await req.response.close();
        return;
      }
      await _ok(req, envelope['rpcId'] as String, {
        'members': teamMembers,
        'tasks': teamTasks,
      });
      return;
    }
    if (path == '/api/agentTeams/setEnabled') {
      final envelope = await _envelope(req);
      if (!enableAgentTeams) {
        req.response.statusCode = 404;
        req.response.write('not found');
        await req.response.close();
        return;
      }
      final args = _argsOf(envelope);
      teamModeEnabled = args['enabled'] == true;
      lastTeamSetEnabledArgs = args;
      // 注册表:agentTeams/setEnabled:result = {}(无返回值)。
      await _ok(req, envelope['rpcId'] as String, <String, dynamic>{});
      return;
    }
    if (path == '/api/agentTeams/createTask') {
      final envelope = await _envelope(req);
      if (!enableAgentTeams) {
        req.response.statusCode = 404;
        req.response.write('not found');
        await req.response.close();
        return;
      }
      if (failNextTeamMutation != null) {
        final failure = failNextTeamMutation!;
        failNextTeamMutation = null;
        await _ok(req, envelope['rpcId'] as String, {
          'ok': false,
          'error': failure,
        });
        return;
      }
      final args = _argsOf(envelope);
      final request = args['request'] as Map<String, dynamic>? ?? const {};
      nextTeamTaskNo += 1;
      final task = <String, dynamic>{
        'id': 'task-$nextTeamTaskNo',
        'revision': 1,
        'subject': request['subject'] ?? '',
        'description': request['description'] ?? '',
        'status': 'pending',
        'blockedBy': request['blockedBy'] ?? <String>[],
        'writeScopes': request['writeScopes'] ?? <String>[],
        'ready': true,
        'writeScopeWarnings': <String>[],
      };
      teamTasks = [...teamTasks, task];
      await _ok(req, envelope['rpcId'] as String, {'ok': true, 'value': task});
      return;
    }
    if (path == '/api/agentTeams/updateTask') {
      final envelope = await _envelope(req);
      if (!enableAgentTeams) {
        req.response.statusCode = 404;
        req.response.write('not found');
        await req.response.close();
        return;
      }
      if (failNextTeamMutation != null) {
        final failure = failNextTeamMutation!;
        failNextTeamMutation = null;
        await _ok(req, envelope['rpcId'] as String, {
          'ok': false,
          'error': failure,
        });
        return;
      }
      final args = _argsOf(envelope);
      final request = args['request'] as Map<String, dynamic>? ?? const {};
      final taskId = request['taskId'] as String?;
      final expected = request['expectedRevision'] as int?;
      final current = teamTasks.where((t) => t['id'] == taskId).firstOrNull;
      if (current == null) {
        await _ok(req, envelope['rpcId'] as String, {
          'ok': false,
          'error': {'code': 'team-rejected', 'message': 'task not found'},
        });
        return;
      }
      if (expected != null && expected != current['revision']) {
        // CAS 陈旧副本:业务结果(非载波错误)—— 面板冲突提示的回归靶。
        await _ok(req, envelope['rpcId'] as String, {
          'ok': false,
          'error': {
            'code': 'team-task-conflict',
            'message': 'stale team task "$taskId" revision $expected',
          },
        });
        return;
      }
      final next = Map<String, dynamic>.of(current);
      next['revision'] = (current['revision'] as int) + 1;
      final action = request['action'];
      if (action == 'complete') next['status'] = 'completed';
      if (action == 'claim') {
        next['status'] = 'in_progress';
        next['ownerName'] = 'lead';
      }
      if (action == 'release' || action == 'reopen') {
        next['status'] = 'pending';
        next.remove('ownerName');
      }
      if (action == 'delete') next['status'] = 'deleted';
      teamTasks = [
        for (final t in teamTasks)
          if (identical(t, current)) next else t,
      ];
      await _ok(req, envelope['rpcId'] as String, {'ok': true, 'value': next});
      return;
    }
    req.response.statusCode = 404;
    req.response.write('not found');
    await req.response.close();
  }

  // ── remote.mux 客户端消息处理 ─────────────────────────────────────────

  void _onMuxMessage(WebSocket ws, Object data) {
    if (data is! String) return;
    final Map<String, dynamic> msg;
    try {
      msg = jsonDecode(data) as Map<String, dynamic>;
    } on Object {
      return;
    }
    switch (msg['type']) {
      case 'open':
        final streamId = msg['streamId'] as String;
        final endpoint = msg['endpoint'] as String;
        _openStream(ws, streamId, endpoint, msg['payload']);
      case 'cancel':
        final streamId = msg['streamId'] as String;
        _eventStreams.remove(streamId);
        _controlStreams.remove(streamId);
        _workspaceStreams.remove(streamId);
        _followStreams.removeWhere((_, v) => v == streamId);
      default:
        break;
    }
  }

  void _openStream(WebSocket ws, String streamId, String endpoint, Object? payload) {
    switch (endpoint) {
      case r'$events':
        _eventStreams.add(streamId);
        eventClientId = 'fake-client-$streamId';
        if (hangEventsReady) return; // 流开成功但 ready 永不到达
        _item(ws, streamId, {
          'type': 'ready',
          'clientId': eventClientId,
          'host': {'home': '/home/fake'},
        });
      case 'session/control':
        _controlStreams.add(streamId);
        _item(ws, streamId, {
          'type': 'baseline',
          'value': {
            'queues': _queues,
            'jobs': <String, dynamic>{},
            'projections': <String, dynamic>{},
          },
        });
      case 'session/follow':
        final payloadArgs = payload is Map<String, dynamic>
            ? payload['args'] as Map<String, dynamic>? ?? const <String, dynamic>{}
            : const <String, dynamic>{};
        // 镜像真实网关(0.3.0-rc.2 活体实锤):args 层按参数描述符严格
        // 校验,多余键 → gateway/arguments-invalid;json 参数对象(request)
        // 内部走非严格 codec,未知键静默剥离后才到处理器。
        final unknownArgs = <String>[
          for (final k in payloadArgs.keys)
            if (k != 'request') k,
        ];
        if (unknownArgs.isNotEmpty) {
          _streamError(
              ws,
              streamId,
              'gateway/arguments-invalid',
              'args fields do not match the descriptor: unexpected ' +
                  unknownArgs.toString());
          return;
        }
        const knownFields = <String>{
          'address',
          'activate',
          'assistantStream',
          'maxMessages',
          'turnWindow',
        };
        final request = <String, dynamic>{
          for (final e in requestOfMap(payloadArgs).entries)
            if (knownFields.contains(e.key)) e.key: e.value,
        };
        final address = request['address'] as Map<String, dynamic>? ??
            const <String, dynamic>{};
        final owner = address['kind'] == 'subagent'
            ? address['childSessionId'] as String?
            : address['sessionId'] as String?;
        if (owner == null) {
          _streamError(ws, streamId, 'bad-request', 'follow without address');
          return;
        }
        followRequests.add(request);
        historyCalls += 1;
        if (hangFollowSnapshot) {
          // 半死连接注入:流开成功但快照永不下发(客户端快照等待超时
          // 的回归靶;不注册 streamId,不发任何帧)。
          return;
        }
        if (failSessionHistoryTimes > 0) {
          // 瞬时载波故障注入:快照改为流错误(客户端退避重试,重开 follow)。
          failSessionHistoryTimes -= 1;
          _streamError(ws, streamId, 'unavailable', 'injected failure');
          return;
        }
        _followStreams[owner] = streamId;
        final events = sessions[owner] ?? <Map<String, dynamic>>[];
        final override = historyProjectionOverrides[owner];
        _item(ws, streamId, {
          'type': 'snapshot',
          'header': {'sessionId': owner},
          'cursor': (events.isEmpty ? 0 : (events.last['seq'] as int)) + 1,
          'records': [
            for (final e in events) <String, dynamic>{'type': 'event', 'event': e},
          ],
          'hasMore': false,
          'projections': {
            'asOfSeq': events.isEmpty ? -1 : (events.last['seq'] as int),
            'values': override ??
                {
                  'imageLimits': {
                    'maxImageBytes': 10 * 1024 * 1024,
                    'maxImagesPerMessage': 4,
                    'maxMessageImageBytes': 40 * 1024 * 1024,
                    'maxImagePixels': 8000 * 8000,
                    'maxImageDimension': 8000,
                    'mediaTypes': ['image/png', 'image/jpeg', 'image/webp', 'image/gif'],
                  },
                },
          },
        });
      case 'workspace/follow':
        _workspaceStreams.add(streamId);
        _item(ws, streamId, {
          'type': 'baseline',
          'value': {
            'items': workspaces,
            'archivedSessionIds': <String>[],
          },
        });
      default:
        _streamError(ws, streamId, 'not-found', 'unknown endpoint $endpoint');
    }
  }

  void _item(WebSocket ws, String streamId, Map<String, dynamic> value) {
    ws.add(jsonEncode({
      'type': 'item',
      'streamId': streamId,
      'value': value,
    }));
  }

  void _streamError(WebSocket ws, String streamId, String code, String message) {
    ws.add(jsonEncode({
      'type': 'error',
      'streamId': streamId,
      'error': {'code': code, 'message': message, 'details': <String, dynamic>{}},
    }));
  }

  void _broadcastEventFrame(String event, Map<String, dynamic> value) {
    for (final ws in muxSockets.toList()) {
      for (final streamId in _eventStreams.toList()) {
        _item(ws, streamId, value);
      }
    }
  }

  void _broadcastControlFrame(Map<String, dynamic> value) {
    for (final ws in muxSockets.toList()) {
      for (final streamId in _controlStreams.toList()) {
        _item(ws, streamId, value);
      }
    }
  }

  void _broadcastWorkspaceFrame(Map<String, dynamic> value) {
    for (final ws in muxSockets.toList()) {
      for (final streamId in _workspaceStreams.toList()) {
        _item(ws, streamId, value);
      }
    }
  }

  // ── HTTP 辅助 ─────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> _envelope(HttpRequest req) async {
    final body = await utf8.decoder.bind(req).join();
    return jsonDecode(body) as Map<String, dynamic>;
  }

  static Map<String, dynamic> _argsOf(Map<String, dynamic> envelope) =>
      (envelope['payload'] as Map<String, dynamic>)['args']
          as Map<String, dynamic>? ??
      const <String, dynamic>{};

  static Map<String, dynamic> _requestOf(Map<String, dynamic> envelope) =>
      requestOfMap(_argsOf(envelope));

  /// {args:{request:{...}}} → request 部分。
  static Map<String, dynamic> requestOfMap(Map<String, dynamic> args) =>
      args['request'] as Map<String, dynamic>? ?? const <String, dynamic>{};

  Future<void> _ok(HttpRequest req, String rpcId, Map<String, dynamic>? value) async {
    req.response.statusCode = 200;
    req.response.headers.contentType = ContentType.json;
    req.response.write(jsonEncode({
      'type': 'server-response',
      'rpcId': rpcId,
      'result': {
        'ok': true,
        if (value != null) 'value': value,
      },
    }));
    await req.response.close();
  }

  Future<void> _json(HttpRequest req, int status, Map<String, dynamic> value) async {
    req.response.statusCode = status;
    req.response.headers.contentType = ContentType.json;
    req.response.write(jsonEncode(value));
    await req.response.close();
  }

  final _queues = <String, List<Map<String, dynamic>>>{};

  /// 直接登记队列状态(测试 updateQueue 用)。
  void seedQueue(String sessionId, List<Map<String, dynamic>> items) {
    _queues[sessionId] = items;
    pushQueueFrame(sessionId: sessionId, items: items);
  }

  Future<void> _bizError(HttpRequest req, String rpcId, String code, Map<String, dynamic> details) async {
    req.response.statusCode = 200;
    req.response.headers.contentType = ContentType.json;
    req.response.write(jsonEncode({
      'type': 'server-response',
      'rpcId': rpcId,
      'result': {
        'ok': false,
        'error': {'code': code, 'message': code, 'details': details},
      },
    }));
    await req.response.close();
  }

  // ── 测试辅助(推帧;形状 = $events / session/control / follow)─────────

  /// 推一条可应答审批 waterfall(eventId 即旧 rpcId 语义)。
  void pushApprovalFrame({
    required String rpcId,
    required String sessionId,
    required String approvalId,
    String toolName = 'bash',
    String? reason,
  }) {
    pendingRespondable[rpcId] = 'approval';
    replayable[rpcId] = <String, dynamic>{
      'type': 'waterfall',
      'event': 'approval/request',
      'eventId': rpcId,
      'agentId': sessionId,
      'request': {
        'toolName': toolName,
        'approvalId': approvalId,
        if (reason != null) 'reason': reason,
      },
    };
    _broadcastEventFrame('approval/request', replayable[rpcId]!);
  }

  /// 推一条可应答问答卷 waterfall。
  void pushQuestionFrame({
    required String rpcId,
    required String sessionId,
    required List<Map<String, dynamic>> questions,
  }) {
    pendingRespondable[rpcId] = 'question';
    replayable[rpcId] = <String, dynamic>{
      'type': 'waterfall',
      'event': 'user-questions/request',
      'eventId': rpcId,
      'agentId': sessionId,
      'request': {
        'questions': questions,
      },
    };
    _broadcastEventFrame('user-questions/request', replayable[rpcId]!);
  }

  /// 模拟「另一端(web 客户端)已回答」:移除待应答登记并广播 cancel 帧
  /// (alpha 清场信号;断线窗口场景由调用方控制时序:先 unplugMux 再调)。
  void resolveApprovalExternally({
    required String rpcId,
    required String sessionId,
    required String approvalId,
    String outcome = 'allowed-once',
  }) {
    pendingRespondable.remove(rpcId);
    replayable.remove(rpcId);
    _broadcastEventFrame('cancel', {
      'type': 'cancel',
      'eventId': rpcId,
    });
  }

  /// 同上,question 版。
  void resolveQuestionExternally({
    required String rpcId,
    required String sessionId,
    String outcome = 'answered',
  }) {
    pendingRespondable.remove(rpcId);
    replayable.remove(rpcId);
    _broadcastEventFrame('cancel', {
      'type': 'cancel',
      'eventId': rpcId,
    });
  }

  /// 推队列快照(session/control 帧;同时登记内部状态)。
  void pushQueueFrame({required String sessionId, required List<Map<String, dynamic>> items}) {
    _queues[sessionId] = List<Map<String, dynamic>>.of(items);
    _broadcastControlFrame({
      'type': 'queue',
      'sessionId': sessionId,
      'items': items,
    });
  }

  /// 往某会话追加事件并推 follow event 帧(已开 follow 的会话实时收到;
  /// 未开 follow 的只入 sessions,下次快照可见)。
  void pushSessionEvent(String sessionId, Map<String, dynamic> event) {
    sessions.putIfAbsent(sessionId, () => <Map<String, dynamic>>[]).add(event);
    final streamId = _followStreams[sessionId];
    if (streamId != null) {
      for (final ws in muxSockets.toList()) {
        _item(ws, streamId, {
          'type': 'event',
          'event': event,
        });
      }
    }
  }

  /// 推投影帧(session/control 的 projection 帧)。dsh 0.2.2-alpha.2 起
  /// wire 形状是 `{type:'projection', sessionId, seq, changes:[{key,val}]}`
  /// (一帧多键);本辅助是单键便捷形式 —— 多键帧用
  /// [pushProjectionChanges]。
  void pushProjectionFrame({
    required String sessionId,
    required String key,
    required Object value,
    required int seq,
  }) =>
      pushProjectionChanges(
        sessionId: sessionId,
        seq: seq,
        changes: <String, Object?>{key: value},
      );

  /// 推多键投影帧(同一已提交事件改动的全部键,键序 = 插入序;镜像真实
  /// 宿主的 `changes` 数组,测试据此钉「一帧多键」解码)。
  void pushProjectionChanges({
    required String sessionId,
    required int seq,
    required Map<String, Object?> changes,
  }) {
    _broadcastControlFrame({
      'type': 'projection',
      'sessionId': sessionId,
      'seq': seq,
      'changes': [
        for (final e in changes.entries)
          <String, dynamic>{'key': e.key, 'val': e.value},
      ],
    });
  }

  /// 推广播事件($events emit;位置参数)。
  void pushRemoteEvent(String event, List<dynamic> args) {
    _broadcastEventFrame(event, {
      'type': 'emit',
      'event': event,
      'args': args,
    });
  }

  /// 兼容旧测试语义的别名:推 api-session/added。
  void pushSessionAddedFrame(Map<String, dynamic> summary) {
    pushRemoteEvent('api-session/added', [summary]);
  }

  /// 拔线:关掉 remote.mux socket(触发整代重建)。
  void unplugMux() {
    for (final ws in muxSockets.toList()) {
      ws.close(1001, 'unplugged');
    }
    muxSockets.clear();
    hostSockets.clear();
    _eventStreams.clear();
    _controlStreams.clear();
    _workspaceStreams.clear();
    _followStreams.clear();
  }

  Future<void> stop() async {
    for (final ws in muxSockets.toList()) {
      try { await ws.close(); } catch (_) {}
    }
    muxSockets.clear();
    hostSockets.clear();
    await _server.close(force: true);
  }
}
