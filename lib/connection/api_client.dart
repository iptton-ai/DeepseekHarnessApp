// ApiClient — M1 连接控制器的上行一半。
//
// 职责(DSH-PROTOCOL §1/§2/§5;dsh 0.1.2-alpha 适配):
// - rpcId mint(UUIDv4,只由发起方造,响应必须回显)
// - 信封 wrap(POST /api/<endpoint>,Content-Type: application/json,否则 415)
// - alpha 方法翻译:旧点命名(hostListDirectory 等)→ 新斜杠端点
//   (directoryPicker/list 等)+ payload 包裹({args:{...}} / {args:{request:...}})
//   + 响应值归一(bare string → {path} 等生成模型同形化)—— 全部集中在本文件
//   的翻译表,store 层继续按旧方法名调用
// - cookie 鉴权头注入(hostAuth;401 → 重铸一次重试)
// - 两级解析:先 RpcMessage 信封,再业务 value(调用方给 parse)
// - 30s 默认 unary 超时(host.pickDirectory 等用户节奏方法由调用方放宽)
// - 错误折叠:载波层(CarrierError/ApiTimeout)+ 业务层(RpcBusinessError,
//   内含生成的 RpcError sealed —— 41 个错误码全覆盖)
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:singleman/connection/host_auth.dart';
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

/// ── alpha 端点翻译表(旧点命名 → 新 <ns>/<method>)────────────────────
/// args 形态:flat = 逐字透传为 args;request = 包 {request:payload};
/// agentRequest = 包 {agentId:sessionId, request:余字段}(goals 系列);
/// 其余特例在 [_wireArgsFor] 内联处理。值归一见 [_normalizeValue]。
const Map<String, String> _methodMap = <String, String>{
  RpcMethods.sessionList: 'session/list',
  RpcMethods.sessionCreate: 'session/create',
  RpcMethods.sessionPrompt: 'session/prompt',
  RpcMethods.sessionAttachment: 'session/attachment',
  RpcMethods.sessionUpdateQueue: 'session/updateQueue',
  RpcMethods.sessionCancel: 'session/cancel',
  RpcMethods.sessionRename: 'session/rename',
  RpcMethods.sessionFork: 'session/fork',
  RpcMethods.sessionSearch: 'session/search',
  RpcMethods.sessionSelectModel: 'session/selectModel',
  RpcMethods.sessionHistory: 'session/page',
  // dsh 0.2.3-alpha.3:模型目录自 session/modelCatalog 迁入 settings
  // 控制器的 models 命名空间(值形状 ModelCatalog 逐键未变,归一照旧)。
  RpcMethods.sessionModels: 'models/catalog',
  RpcMethods.workspaceCreate: 'workspace/create',
  RpcMethods.workspaceRename: 'workspace/rename',
  RpcMethods.workspaceDelete: 'workspace/delete',
  RpcMethods.workspaceInsertBefore: 'workspace/insertBefore',
  RpcMethods.workspaceInsertSessionBefore: 'workspace/insertSessionBefore',
  RpcMethods.workspaceArchiveSession: 'workspace/archiveSession',
  RpcMethods.settingsDescribe: 'settings/describe',
  RpcMethods.settingsMutate: 'settings/mutate',
  RpcMethods.settingsReplace: 'settings/replace',
  RpcMethods.settingsUpdate: 'settings/update',
  RpcMethods.settingsOpenDocument: 'settings/openSettingsDocument',
  RpcMethods.credentialsDescribe: 'credentials/describe',
  RpcMethods.credentialsSet: 'credentials/set',
  RpcMethods.credentialsUnset: 'credentials/unset',
  RpcMethods.llmProviders: 'llm/listConfigurableProviders',
  RpcMethods.llmDiscoverModels: 'llm/discoverModels',
  RpcMethods.skillList: 'skills/list',
  RpcMethods.subagentList: 'subagents/list',
  RpcMethods.subagentPrompt: 'subagents/prompt',
  // dsh 0.2.1-rc.2:interruptByParent(child,parent,mode) → interruptByUser
  // (child);用户侧中断只寻址目标会话。
  RpcMethods.subagentInterrupt: 'subagents/interruptByUser',
  RpcMethods.subagentHistory: 'session/page',
  RpcMethods.agentPresetList: 'agentPresets/list',
  RpcMethods.agentPresetRead: 'agentPresets/read',
  RpcMethods.agentPresetCopy: 'agentPresets/copy',
  RpcMethods.agentPresetSelect: 'agentPresets/select',
  RpcMethods.agentPresetRemove: 'agentPresets/deletePreset',
  RpcMethods.agentPresetOpenDocument: 'settings/openAgentPresetDirectory',
  RpcMethods.goalCreate: 'goals/create',
  RpcMethods.goalEdit: 'goals/edit',
  RpcMethods.goalComplete: 'goals/complete',
  RpcMethods.goalPause: 'goals/pause',
  RpcMethods.goalResume: 'goals/resume',
  RpcMethods.goalClear: 'goals/clear',
  RpcMethods.hostPickDirectory: 'directoryPicker/pick',
  RpcMethods.hostListDirectory: 'directoryPicker/list',
  RpcMethods.hostCreateDirectory: 'directoryPicker/createDirectory',
  // dsh 0.2.3-alpha.3:原生桌面文件操作整体迁至 desktopFiles 命名空间
  // (参数与结果逐键不变:{path, action?:'reveal', application?})。
  RpcMethods.hostOpenPath: 'desktopFiles/open',
  RpcMethods.hostDescribe: 'models/catalog',
};

/// payload 包 {request:...} 的方法集。
const Set<String> _requestWrapped = <String>{
  RpcMethods.sessionCreate,
  RpcMethods.sessionPrompt,
  RpcMethods.sessionAttachment,
  RpcMethods.sessionUpdateQueue,
  RpcMethods.sessionCancel,
  RpcMethods.sessionRename,
  RpcMethods.sessionFork,
  RpcMethods.sessionSearch,
  RpcMethods.sessionSelectModel,
  RpcMethods.skillList,
  RpcMethods.workspaceCreate,
  RpcMethods.workspaceRename,
  RpcMethods.workspaceDelete,
  RpcMethods.workspaceInsertBefore,
  RpcMethods.workspaceInsertSessionBefore,
  RpcMethods.workspaceArchiveSession,
  RpcMethods.hostOpenPath,
  RpcMethods.subagentPrompt,
};

/// alpha wire args(按旧方法名 + 旧 payload 形状)。特例方法在此展开;
/// 未命中特例的按 [_methodMap]/[_requestWrapped] 机械翻译。
/// **已预包裹规则**:payload 恰好只含一个 `args` 键 = 调用方(commands/*
/// 等斜杠直连端点)已按 alpha 形状自裹,原样透传。
Map<String, dynamic> alphaWireArgs(String method, Map<String, dynamic> payload) {
  if (payload.length == 1 && payload.containsKey('args')) return payload;
  switch (method) {
    case RpcMethods.llmDiscoverModels:
      // {settingsNs, provider?, baseURL?, api?, apiKey?} → settingsNs 平铺 +
      // 其余进 request。
      return <String, dynamic>{
        'args': <String, dynamic>{
          'settingsNs': payload['settingsNs'],
          'request': <String, dynamic>{
            for (final key in const ['provider', 'baseURL', 'api', 'apiKey'])
              if (payload[key] != null) key: payload[key],
          },
        },
      };
    case RpcMethods.sessionList:
      // host 侧参数名就叫 _request(framework 逐字上 wire)。
      return <String, dynamic>{'args': <String, dynamic>{'_request': <String, dynamic>{}}};
    case RpcMethods.sessionModels:
    case RpcMethods.hostDescribe:
    case RpcMethods.settingsOpenDocument:
    case RpcMethods.agentPresetList:
    case RpcMethods.hostPickDirectory:
      return const <String, dynamic>{'args': <String, dynamic>{}};
    case RpcMethods.sessionHistory:
      // {sessionId,maxMessages,beforeSeq} + store 注入的 throughSeq → page。
      // throughSeq 缺席即不上 wire(0.3.0 起可选;null 会被 zod number 拒)。
      return <String, dynamic>{
        'args': <String, dynamic>{
          'request': <String, dynamic>{
            'address': <String, dynamic>{'kind': 'session', 'sessionId': payload['sessionId']},
            if (payload['throughSeq'] != null) 'throughSeq': payload['throughSeq'],
            if (payload['beforeSeq'] != null) 'beforeSeq': payload['beforeSeq'],
            if (payload['maxMessages'] != null) 'maxMessages': payload['maxMessages'],
          },
        },
      };
    case RpcMethods.subagentHistory:
      // {parentSessionId,childSessionId,mode,maxMessages,beforeSeq} + throughSeq。
      return <String, dynamic>{
        'args': <String, dynamic>{
          'request': <String, dynamic>{
            'address': <String, dynamic>{
              'kind': 'subagent',
              'parentSessionId': payload['parentSessionId'],
              'childSessionId': payload['childSessionId'],
              'mode': payload['mode'],
            },
            if (payload['throughSeq'] != null) 'throughSeq': payload['throughSeq'],
            if (payload['beforeSeq'] != null) 'beforeSeq': payload['beforeSeq'],
            if (payload['maxMessages'] != null) 'maxMessages': payload['maxMessages'],
          },
        },
      };
    case RpcMethods.subagentList:
      return <String, dynamic>{
        'args': <String, dynamic>{'parentSessionId': payload['parentSessionId']},
      };
    case RpcMethods.subagentInterrupt:
      return <String, dynamic>{
        // 0.2.1-rc.2 起 subagents/interruptByUser 只寻址目标会话:参数仅
        // childSessionId(parentSessionId/mode 已从参数描述符删除,不再上
        // wire);store 调用面签名未变(parent 仅是调用方上下文)。
        'args': <String, dynamic>{'childSessionId': payload['childSessionId']},
      };
    case RpcMethods.agentPresetSelect:
      return <String, dynamic>{
        'args': <String, dynamic>{
          'agentId': payload['sessionId'],
          'agentPreset': payload['agentPreset'],
        },
      };
    case RpcMethods.agentPresetRemove:
      return <String, dynamic>{
        'args': <String, dynamic>{'id': payload['id']},
      };
    case RpcMethods.agentPresetOpenDocument:
      return <String, dynamic>{
        'args': <String, dynamic>{'agentPreset': payload['agentPreset']},
      };
    case RpcMethods.goalCreate:
      return <String, dynamic>{
        'args': <String, dynamic>{
          'agentId': payload['sessionId'],
          'request': <String, dynamic>{
            'objective': payload['objective'],
            if (payload['maxRounds'] != null) 'maxGoalRounds': payload['maxRounds'],
          },
        },
      };
    case RpcMethods.goalEdit:
    case RpcMethods.goalComplete:
    case RpcMethods.goalPause:
    case RpcMethods.goalResume:
    case RpcMethods.goalClear:
      return <String, dynamic>{
        'args': <String, dynamic>{
          'agentId': payload['sessionId'],
          'ref': <String, dynamic>{'id': payload['goalId'], 'revision': payload['revision']},
          if (payload['objective'] != null || payload['maxRounds'] != null)
            'request': <String, dynamic>{
              if (payload['objective'] != null) 'objective': payload['objective'],
              if (payload['maxRounds'] != null) 'maxGoalRounds': payload['maxRounds'],
            },
        },
      };
    default:
      break;
  }
  if (_requestWrapped.contains(method)) {
    return <String, dynamic>{
      'args': <String, dynamic>{'request': payload},
    };
  }
  // flat(settings/credentials/llm/directoryPicker/agentPresets 其余/未列出)。
  return <String, dynamic>{'args': payload};
}

/// alpha wire method(旧点命名 → <ns>/<method>;未知原样)。
String alphaWireMethod(String method) => _methodMap[method] ?? method;

/// 幂等读方法集(旧点命名;commands/* 斜杠名透传):无副作用的查询面,
/// 载波瞬态故障(连接被掐/响应截断/网关 5xx 打嗝)自动补一发重试。
/// **写操作(prompt/create/mutate/…)绝不进此集** —— 请求可能已被宿主
/// 执行、只是响应回不来,盲目重发会造成重复创建/重复发送;写的失败
/// 路径 = 立即上抛,由调用方提示用户 + 手动重试。
const Set<String> _idempotentReads = <String>{
  RpcMethods.sessionList,
  RpcMethods.sessionModels,
  RpcMethods.hostDescribe,
  RpcMethods.sessionSearch,
  RpcMethods.subagentList,
  RpcMethods.settingsDescribe,
  RpcMethods.credentialsDescribe,
  RpcMethods.llmProviders,
  RpcMethods.skillList,
  RpcMethods.agentPresetList,
  RpcMethods.agentPresetRead,
  RpcMethods.hostListDirectory,
  'commands/list',
  'messageFeedback/list',
  // Agent Teams 快照读(dsh 0.1.5 experimental opt-in;无副作用,
  // 瞬态自愈同款)。
  'agentTeams/view',
  // 会话工作区文本文件分页读(0.2.1 workspaceFiles/*;只读无副作用,
  // 文件查看器的每一页都允许瞬态补发)。
  'workspaceFiles/read',
};

/// 载波错误是否瞬态(可安全重试):socket 层失败(拔线/连接被重置)、
/// 响应体截断(断网在响应中途 → utf8/json 解码失败)、连接级 HttpException、
/// 服务端 5xx/52x(CF 网关打嗝)。信封形状错误与 4xx 不是瞬态。
bool _isTransientCarrier(CarrierError e) {
  final status = e.httpStatus;
  if (status != null) return status >= 500;
  return e.reason.startsWith('socket:') ||
      e.reason.startsWith('connect refused:') ||
      e.reason.startsWith('connection:') ||
      e.reason.startsWith('non-json body') ||
      e.reason.startsWith('malformed response');
}

/// 幂等读瞬态重试的退避间隔。
const Duration _kTransientRetryDelay = Duration(milliseconds: 350);

/// 内置预设 id(与 agent_preset_store.builtinPresetCopy 的 keys 同源;
/// code/ptc 两键并存 —— 0.1.2-alpha 起 shipped id 改名 ptc;connection 层
/// 不反向 import sessions,改动需两处同步)。
const Set<String> _kBuiltinPresetIds = {
  'standard',
  'code',
  'ptc',
  'minimal',
  'cordis',
};

/// roster 条目 → 生成模型形状(0.1.7 兼容补形,见 alphaNormalizeValue):
/// optional string 键 null 摘键;trust 缺失按 id 推内置 'system'/'user'。
Map<String, dynamic> _presetEntryForModel(Map<String, dynamic> p) {
  final out = <String, dynamic>{...p};
  for (final k in const ['name', 'description', 'broken']) {
    if (out[k] == null) out.remove(k);
  }
  if (out['trust'] == null) {
    final id = out['id'];
    out['trust'] =
        id is String && _kBuiltinPresetIds.contains(id) ? 'system' : 'user';
  }
  return out;
}

/// 响应值归一:alpha 裸形状 → 生成模型 fromJson 同形。
/// [method] 为**旧**方法名(store 调用面)。
dynamic alphaNormalizeValue(String method, dynamic value) {
  switch (method) {
    case RpcMethods.goalCreate:
    case RpcMethods.goalEdit:
    case RpcMethods.goalComplete:
    case RpcMethods.goalPause:
    case RpcMethods.goalResume:
    case RpcMethods.goalClear:
      // alpha 回裸 GoalView(或 clear 的 tombstone);旧模型 create/edit 要
      // {ref} 包裹,clear 要 {cleared}。
      if (value is Map<String, dynamic>) {
        if (value.containsKey('id') && !value.containsKey('ref')) {
          return <String, dynamic>{'ref': value};
        }
        if (value.containsKey('revision') && !value.containsKey('cleared')) {
          return <String, dynamic>{'cleared': true};
        }
      }
      return value;
    case RpcMethods.sessionModels:
    case RpcMethods.hostDescribe:
      // {default, routableProviders} → {current, routable}。
      if (value is Map<String, dynamic>) {
        return <String, dynamic>{
          ...value,
          'current': value['default'],
          'routable': (value['routableProviders'] as List?)?.isNotEmpty ?? false,
        };
      }
      return value;
    case RpcMethods.agentPresetList:
      // roster 形状三代:生成模型(rc.2)= {presets, authorable, hasDocument},
      // 条目必填 trust(Object);0.1.6 宿主 = {presets, authorable,
      // modeSelectionEnabled}(trust = 'system'|'user');0.1.7-rc.2 起 =
      // {presets} 一键到底,条目 required 仅 id/isDefault —— trust/authorable
      // 概念整体退役(快照 AgentPresetRoster,additionalProperties:false;
      // 2026-10-01 活体:信任字段缺失时条目 trust 裸 Object 收 null,报
      // 「预设目录加载失败: type 'Null' is not a subtype of 'Object'」)。
      // 已含键直通(0.1.6 旧宿主/测试假主机);缺失补形:
      // - 条目 trust → id 命中内置四件套给 'system'(presetDisplayName 的
      //   内置文案判定 = trust=='system' 且 id 命中;与
      //   agent_preset_store.builtinPresetCopy 同源,改动需两处同步),
      //   否则 'user';
      // - authorable/hasDocument → false(0.1.7 预设编辑面收窄,read/copy/
      //   deletePreset 均退役;App 无消费方,仅为过模型必填);
      // - 条目 optional string 键值为 null 时摘键 —— 模型 containsKey
      //   守卫后直接 as String,null 值照炸。
      if (value is Map<String, dynamic>) {
        return <String, dynamic>{
          ...value,
          if (value['presets'] is List)
            'presets': [
              for (final p in value['presets'] as List)
                if (p is Map<String, dynamic>) _presetEntryForModel(p) else p,
            ],
          if (!value.containsKey('authorable')) 'authorable': false,
          if (!value.containsKey('hasDocument'))
            'hasDocument': value['authorable'] == true,
        };
      }
      return value;
    case RpcMethods.agentPresetSelect:
      // alpha 回裸 string(选中的 preset id)→ {agentPreset} 包裹。
      if (value is String) {
        return <String, dynamic>{'agentPreset': value};
      }
      return value;
    case RpcMethods.credentialsDescribe:
      // alpha 回裸 record({REF: view});生成模型(rc.2)要 {credentials} 包裹。
      // 已含 credentials 键 = 旧形状直通(测试假主机)。
      if (value is Map<String, dynamic> && !value.containsKey('credentials')) {
        return <String, dynamic>{'credentials': value};
      }
      return value;
    case RpcMethods.llmDiscoverModels:
      // alpha 回裸数组(快照 result = array)→ {models:[...]} 包裹。
      if (value is List) {
        return <String, dynamic>{'models': value};
      }
      return value;
    case RpcMethods.llmProviders:
      // 裸数组 → {providers:[...]};条目补 active(alpha 无此字段)。
      if (value is List) {
        return <String, dynamic>{
          'providers': [
            for (final e in value)
              if (e is Map<String, dynamic>) <String, dynamic>{...e, 'active': true} else e,
          ],
        };
      }
      return value;
    case RpcMethods.hostPickDirectory:
    case RpcMethods.hostCreateDirectory:
      // 裸 string|null → {path};对象形态直通(测试假主机/宽容宿主)。
      if (value is Map<String, dynamic>) return value;
      return <String, dynamic>{'path': value};
    case RpcMethods.sessionHistory:
    case RpcMethods.subagentHistory:
      // {records,hasMore} → {events,hasMore}(chunkrow 透传为 SessionEvent;
      // 无 event 的畸形记录丢弃)。已是 events 形状的直通。
      if (value is Map<String, dynamic> && value.containsKey('records')) {
        final events = <Map<String, dynamic>>[];
        for (final r in (value['records'] as List? ?? const <dynamic>[])) {
          if (r is! Map<String, dynamic>) continue;
          final e = r['event'];
          // HistoryEntry 形状:{event: <SessionEvent>, view?}。
          if (e is Map<String, dynamic>) events.add(<String, dynamic>{'event': e});
        }
        return <String, dynamic>{
          'events': events,
          'hasMore': value['hasMore'] == true,
        };
      }
      return value;
    default:
      return value;
  }
}

class ApiClient {
  ApiClient({
    required Uri baseUri,
    Duration defaultTimeout = const Duration(seconds: 30),
    HttpClient? httpClient,
    Map<String, String> Function()? authHeaders,
    this.hostAuth,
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

  /// alpha browser-session cookie 供给(HTTP 全量注入;401 重铸重试)。
  final HostAuth? hostAuth;
  final HttpClient _httpClient;
  final Random _random = Random.secure();

  void _applyAuth(HttpClientRequest req) {
    _authHeaders?.call().forEach(req.headers.set);
    hostAuth?.headers().forEach(req.headers.set);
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
    Future<T> attempt() => _roundTrip(method, payload, rpcId, parse).timeout(
          limit,
          onTimeout: () => throw ApiTimeout(method, limit),
        );
    try {
      // 幂等读的瞬态故障补一发重试(断网中途/网关打嗝自愈;超时不重试 ——
      // 那是调用方节奏问题,双倍等待反而伤 UX)。重试仍失败则原样上抛。
      if (_idempotentReads.contains(method)) {
        try {
          return await attempt();
        } on CarrierError catch (e) {
          if (!_isTransientCarrier(e)) rethrow;
          await Future<void>.delayed(_kTransientRetryDelay);
        }
      }
      return await attempt();
    } on ApiTimeout {
      rethrow;
    } on CarrierError {
      rethrow;
    } on RpcBusinessError {
      rethrow;
    } on SocketException catch (e) {
      throw CarrierError('socket: ${e.message}');
    } on HttpException catch (e) {
      // 连接中途被掐(dart:_http 的「Connection closed while receiving
      // data」族):请求一半断网的典型形态,必须折叠进载波错误面。
      throw CarrierError('connection: ${e.message}');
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
    } on HttpException catch (e) {
      throw CarrierError('connection: ${e.message}');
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
    try {
      return await _roundTripOnce<T>(method, payload, rpcId, parse);
    } on CarrierError catch (e) {
      // 401 = cookie 缺失/失效/宿主凭据重置:重铸一次再试(ApiClient 层
      // 单次;无 cookie 也尝试首铸 —— 裸 ApiClient 无需显式 ensure)。
      // 仍 401 则上抛,由 ConnectionController 判 unauthorized 停循环。
      final auth = hostAuth;
      if (e.httpStatus != 401 || auth == null) {
        rethrow;
      }
      final reminted = await auth.reensure();
      if (!reminted) rethrow;
      return _roundTripOnce<T>(method, payload, rpcId, parse);
    }
  }

  Future<T> _roundTripOnce<T>(
    String method,
    Map<String, dynamic> payload,
    String rpcId,
    T Function(dynamic value) parse,
  ) async {
    final endpoint = alphaWireMethod(method);
    final wirePayload = alphaWireArgs(method, payload);
    final uri = _baseUri.replace(path: '/api/' + endpoint);
    final HttpClientRequest req;
    try {
      req = await _httpClient.postUrl(uri);
    } on SocketException catch (e) {
      throw CarrierError('connect refused: ${e.message}');
    }
    req.headers.contentType = ContentType.json;
    _applyAuth(req);
    // 显式 Content-Length:大 payload(带图 prompt,base64 MB 级)不设长度
    // 会走 chunked 编码,宿主对大 chunked body 报 boundary validation
    // (2026-09-21 活体:同 payload curl 带 Content-Length OK、chunked 炸)。
    final bodyBytes = utf8.encode(jsonEncode(<String, dynamic>{
      'type': 'client-request',
      'rpcId': rpcId,
      'method': endpoint,
      'payload': wirePayload,
    }));
    req.contentLength = bodyBytes.length;
    req.add(bodyBytes);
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
      return parse(alphaNormalizeValue(method, result['value']));
    }
    final errorJson = result['error'];
    if (errorJson is! Map<String, dynamic>) {
      throw CarrierError('ok:false without error body');
    }
    // 未知错误码(alpha 新增码不在生成目录里)折叠为 internal 携原文,
    // 不炸信封解析(调用方仍按业务错误处理)。
    try {
      throw RpcBusinessError(RpcError.fromJson(errorJson));
    } on RpcBusinessError {
      rethrow;
    } on Object {
      throw RpcBusinessError(RpcError.fromJson(<String, dynamic>{
        'code': 'bad-request',
        'message':
            '${errorJson['code'] ?? 'unknown'}: ${errorJson['message'] ?? ''}',
        'details': <String, dynamic>{},
      }));
    }
  }

  /// GET 下载面(非 RPC):流式响应逐块写给 [consume]。
  /// session.export ZIP 走这里;HTTP 非 200 与断网中途(连接被掐/socket
  /// 错误)都折叠为 CarrierError,由调用方提示 + 手动重试。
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
    } on HttpException catch (e) {
      throw CarrierError('connection: ' + e.message);
    }
    _applyAuth(req);
    final res = await req.close();
    if (res.statusCode != 200) {
      throw CarrierError('http ' + res.statusCode.toString(), httpStatus: res.statusCode);
    }
    try {
      await for (final chunk in res) {
        await consume(chunk);
      }
    } on SocketException catch (e) {
      throw CarrierError('socket: ' + e.message);
    } on HttpException catch (e) {
      throw CarrierError('connection: ' + e.message);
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
