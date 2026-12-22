// alpha_wire — /api/remote.mux 逻辑流的类型化解码(dsh 0.1.2-alpha,
// DSH-PROTOCOL §2)。RemoteMuxSocket 只做帧路由;这里把 $events /
// session/control / session/follow / workspace/follow 的 item value 解成
// 类型化 union,供 ConnectionController 合成旧帧与 store 消费。
//
// 旧 wire/generated 的核心 union 与 alpha 高度同形(SessionEvent/
// SessionSummary/TaskView/AskUserQuestionItem 逐字段核对过),因此这些
// 类型只覆盖 alpha 新增/漂移的形状,能复用生成模型的一律复用。
import 'dart:async';

import 'package:singleman/wire/generated/wire_generated.dart';

/// $events 流帧。
sealed class AlphaEvent {
  const AlphaEvent();
}

/// 代际开场:clientId = 本代事件流身份($events/result 应答必须回带)。
final class AlphaEventReady extends AlphaEvent {
  AlphaEventReady({required this.clientId, required this.home});
  final String clientId;
  final String home;
}

/// 广播事件(位置参数;对应旧 host/remote-event 的 args 数组)。
final class AlphaEventEmit extends AlphaEvent {
  AlphaEventEmit({required this.event, required this.args});
  final String event;
  final List<dynamic> args;
}

/// host→client 交互 waterfall(approval/request、user-questions/request)。
/// agentId = 会话身份(api-session/* 的 sessionId 即 Agent 身份)。
final class AlphaEventWaterfall extends AlphaEvent {
  AlphaEventWaterfall({
    required this.event,
    required this.eventId,
    required this.agentId,
    required this.request,
  });
  final String event;
  final String eventId;
  final String agentId;
  final Map<String, dynamic> request;
}

/// waterfall 被 host 取消(对应旧 approval/resolved、question/resolved 清场)。
final class AlphaEventCancel extends AlphaEvent {
  AlphaEventCancel({required this.eventId});
  final String eventId;
}

/// 解码 $events 的 item value;null = 畸形帧(调用方报协议错误)。
AlphaEvent? decodeAlphaEvent(Object? value) {
  if (value is! Map<String, dynamic>) return null;
  switch (value['type']) {
    case 'ready':
      final clientId = value['clientId'];
      final host = value['host'];
      final home = host is Map<String, dynamic> ? host['home'] : null;
      if (clientId is String && home is String) {
        return AlphaEventReady(clientId: clientId, home: home);
      }
      return null;
    case 'emit':
      final event = value['event'];
      final args = value['args'];
      if (event is String && args is List) {
        return AlphaEventEmit(event: event, args: args);
      }
      return null;
    case 'waterfall':
      final event = value['event'];
      final eventId = value['eventId'];
      final agentId = value['agentId'];
      final request = value['request'];
      if (event is String &&
          eventId is String &&
          agentId is String &&
          request is Map<String, dynamic>) {
        return AlphaEventWaterfall(
          event: event,
          eventId: eventId,
          agentId: agentId,
          request: request,
        );
      }
      return null;
    case 'cancel':
      final eventId = value['eventId'];
      if (eventId is String) return AlphaEventCancel(eventId: eventId);
      return null;
    default:
      return null;
  }
}

/// session/control 流帧(baseline + 增量;对应旧 mux 的 queue/jobs/projection)。
sealed class AlphaControlFrame {
  const AlphaControlFrame();
}

final class AlphaControlBaseline extends AlphaControlFrame {
  AlphaControlBaseline({required this.value});
  final Map<String, dynamic> value;
}

final class AlphaControlQueue extends AlphaControlFrame {
  AlphaControlQueue({required this.sessionId, required this.items});
  final String sessionId;
  final List<Map<String, dynamic>> items;
}

final class AlphaControlJobs extends AlphaControlFrame {
  AlphaControlJobs({required this.sessionId, required this.jobs});
  final String sessionId;
  final List<Map<String, dynamic>> jobs;
}

/// 投影帧里的单个键值(dsh 0.2.2-alpha.2 起 `changes` 数组的元素)。
class AlphaProjectionChange {
  const AlphaProjectionChange({required this.key, required this.value});
  final String key;
  final Object? value;
}

/// 投影变更帧。dsh 0.2.2-alpha.2 起一个已提交事件改了几个键,一帧就带
/// 几个键:`{type:'projection', sessionId, seq, changes:[{key, val}]}`
/// (此前是「一帧一键」的 `{…, key, value, seq}`,同 seq 多帧)。seq 是这些
/// 值所反映到的**日志水位**(0.2.3-alpha.4:批追加只发末成员一帧),不是
/// 「本帧对应一条事件」的序号 —— 消费方按键整值收敛即可,勿拿 seq 去
/// 配对单条事件。
final class AlphaControlProjection extends AlphaControlFrame {
  AlphaControlProjection({
    required this.sessionId,
    required this.seq,
    required this.changes,
  });
  final String sessionId;
  final int seq;
  final List<AlphaProjectionChange> changes;
}

AlphaControlFrame? decodeAlphaControl(Object? value) {
  if (value is! Map<String, dynamic>) return null;
  switch (value['type']) {
    case 'baseline':
      final v = value['value'];
      if (v is Map<String, dynamic>) return AlphaControlBaseline(value: v);
      return null;
    case 'queue':
      final sessionId = value['sessionId'];
      final items = value['items'];
      if (sessionId is String && items is List) {
        return AlphaControlQueue(
          sessionId: sessionId,
          items: [
            for (final e in items)
              if (e is Map<String, dynamic>) e,
          ],
        );
      }
      return null;
    case 'jobs':
      final sessionId = value['sessionId'];
      final jobs = value['jobs'];
      if (sessionId is String && jobs is List) {
        return AlphaControlJobs(
          sessionId: sessionId,
          jobs: [
            for (final e in jobs)
              if (e is Map<String, dynamic>) e,
          ],
        );
      }
      return null;
    case 'projection':
      final sessionId = value['sessionId'];
      final key = value['key'];
      final seq = value['seq'];
      if (sessionId is! String || seq is! num) return null;
      final changes = value['changes'];
      if (changes is List) {
        // 0.3.0 wire:changes = [{key, val}](同一事件改动的全部键,键不重复;
        // 缺席的键 = 未变)。畸形条目跳过;空数组 = 合法 no-op 帧。
        return AlphaControlProjection(
          sessionId: sessionId,
          seq: seq.toInt(),
          changes: <AlphaProjectionChange>[
            for (final c in changes)
              if (c is Map<String, dynamic> && c['key'] is String)
                AlphaProjectionChange(key: c['key'] as String, value: c['val']),
          ],
        );
      }
      // 0.2.1 及以前的单键形状(key/value):折成单元素 changes,下游同路径。
      if (key is String) {
        return AlphaControlProjection(
          sessionId: sessionId,
          seq: seq.toInt(),
          changes: [AlphaProjectionChange(key: key, value: value['value'])],
        );
      }
      return null;
    default:
      return null;
  }
}

/// session/follow 流帧。
sealed class AlphaFollowFrame {
  const AlphaFollowFrame();
}

/// 开场窗口:基线记录 + 游标(后续 session/page 翻页的 throughSeq)。
final class AlphaFollowSnapshot extends AlphaFollowFrame {
  AlphaFollowSnapshot({
    required this.cursor,
    required this.records,
    required this.hasMore,
    this.projections,
  });
  final int cursor;
  final List<SessionEvent> records;
  final bool hasMore;
  final Map<String, dynamic>? projections;
}

/// 追加事件(对应旧 mux session/event 的事件体)。
final class AlphaFollowEvent extends AlphaFollowFrame {
  AlphaFollowEvent({required this.event});
  final SessionEvent event;
}

AlphaFollowFrame? decodeAlphaFollow(Object? value) {
  if (value is! Map<String, dynamic>) return null;
  switch (value['type']) {
    case 'snapshot':
      final cursor = value['cursor'];
      final records = value['records'];
      final hasMore = value['hasMore'];
      if (cursor is num && records is List && hasMore is bool) {
        final events = <SessionEvent>[];
        for (final r in records) {
          if (r is! Map<String, dynamic>) continue;
          final e = r['event'];
          if (e is Map<String, dynamic>) {
            events.add(SessionEvent.fromJson(e));
          }
        }
        return AlphaFollowSnapshot(
          cursor: cursor.toInt(),
          records: events,
          hasMore: hasMore,
          projections: value['projections'] is Map<String, dynamic>
              ? value['projections'] as Map<String, dynamic>
              : null,
        );
      }
      return null;
    case 'event':
      final entry = value['event'];
      // entry 直接是 SessionWireEvent(follow 帧 = SessionEventEntry)。
      if (entry is Map<String, dynamic>) {
        return AlphaFollowEvent(event: SessionEvent.fromJson(entry));
      }
      return null;
    default:
      return null;
  }
}

/// workspace/follow 流帧。
sealed class AlphaWorkspaceFrame {
  const AlphaWorkspaceFrame();
}

final class AlphaWorkspaceBaseline extends AlphaWorkspaceFrame {
  AlphaWorkspaceBaseline({required this.items, required this.archivedSessionIds});
  final List<WorkspaceView> items;
  final List<String> archivedSessionIds;
}

final class AlphaWorkspaceUpsert extends AlphaWorkspaceFrame {
  AlphaWorkspaceUpsert({required this.workspace});
  final WorkspaceView workspace;
}

final class AlphaWorkspaceRemove extends AlphaWorkspaceFrame {
  AlphaWorkspaceRemove({required this.workspaceId});
  final String workspaceId;
}

final class AlphaWorkspaceOrder extends AlphaWorkspaceFrame {
  AlphaWorkspaceOrder({required this.workspaceIds});
  final List<String> workspaceIds;
}

final class AlphaWorkspaceArchived extends AlphaWorkspaceFrame {
  AlphaWorkspaceArchived({required this.archivedSessionIds});
  final List<String> archivedSessionIds;
}

AlphaWorkspaceFrame? decodeAlphaWorkspace(Object? value) {
  if (value is! Map<String, dynamic>) return null;
  switch (value['type']) {
    case 'baseline':
    // dsh 0.2.1:新增 type:'replace' 变体 = 全量替换(value 与 baseline
    // 同形:items + archivedSessionIds + pinnedSessionIds 全必填)——语义
    // 与 baseline 等价(权威整表重放),折成 baseline 帧走 WorkspaceStore
    // 既有全量刷新路径。
    case 'replace':
      final v = value['value'];
      if (v is Map<String, dynamic>) {
        final items = v['items'];
        final archived = v['archivedSessionIds'];
        if (items is List && archived is List) {
          return AlphaWorkspaceBaseline(
            items: [
              for (final e in items)
                if (e is Map<String, dynamic>) WorkspaceView.fromJson(e),
            ],
            archivedSessionIds: [
              for (final e in archived)
                if (e is String) e,
            ],
          );
        }
      }
      return null;
    case 'upsert':
      final w = value['workspace'];
      if (w is Map<String, dynamic>) {
        return AlphaWorkspaceUpsert(workspace: WorkspaceView.fromJson(w));
      }
      return null;
    case 'remove':
      final id = value['workspaceId'];
      if (id is String) return AlphaWorkspaceRemove(workspaceId: id);
      return null;
    case 'order':
      final ids = value['workspaceIds'];
      if (ids is List) {
        return AlphaWorkspaceOrder(workspaceIds: [
          for (final e in ids)
            if (e is String) e,
        ]);
      }
      return null;
    case 'archived':
      final ids = value['archivedSessionIds'];
      if (ids is List) {
        return AlphaWorkspaceArchived(archivedSessionIds: [
          for (final e in ids)
            if (e is String) e,
        ]);
      }
      return null;
    default:
      return null;
  }
}

/// 一条已开逻辑流的句柄(消费方持有;整代重建时 frames 被 close)。
/// 构造仅供 ConnectionController 的 openStream 使用;消费方经
/// openFollow/openWorkspaceFollow 取得。
class AlphaStreamHandle<T> {
  AlphaStreamHandle({required this.streamId, required Stream<T> frames, required void Function(String streamId) onCancel})
      : _frames = frames,
        _onCancel = onCancel;

  /// 代际缺席时兜底:空流 + 取消无操作(消费方照常订阅,代际就绪后重开)。
  AlphaStreamHandle.closed()
      : streamId = '',
        _frames = const Stream.empty(),
        _onCancel = _noopCancel;

  final String streamId;
  final Stream<T> _frames;
  final void Function(String streamId) _onCancel;
  bool _cancelled = false;

  static void _noopCancel(String _) {}

  Stream<T> get frames => _frames;
  Future<void> cancel() async {
    if (_cancelled) return;
    _cancelled = true;
    _onCancel(streamId);
  }
}
