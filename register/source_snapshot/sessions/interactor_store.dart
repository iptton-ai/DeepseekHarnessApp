// InteractorStore — M3 交互帧域层:审批、问答、队列快照的收敛。
//
// 契约(DSH-PROTOCOL §1/§4/§5;dsh 0.1.2-alpha 形态):
// - approval/question 是 $events 上的 waterfall:帧由控制器合成为旧
//   MuxFrame 流入(rpcId 槽 = eventId);应答不再走 /api/respond,而是
//   POST /api/$events/result {clientId, eventId, outcome:{kind:'result', value}}
//   - approval value:'allowed-once' | 'rejected'(裸字符串)
//   - question value:{answers:[{id, selected, custom?}]}
//     服务端极严校验:label 精确匹配、批次完整、单选互斥、空 custom 拒
// - 业务错误 = waterfall 已不存在(另一端先答/代际已换/被取消)→ 折叠为
//   not-pending 回执;本地立即清场
// - host 取消 waterfall($events cancel 帧,连接层转发为 waterfallCancels)
//   负责清场;新代际(connecting)同样清场 —— alpha 不再重放未决帧,
//   断线窗口的取消没有补偿,靠清场 + 重新提问对账
// - session/queue 是完整快照(整帧收敛,直接替换;控制器把 session/control
//   的 baseline/queue 帧合成旧 MuxFrameSessionQueue 流入)
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

/// 应答回执折叠。
class RespondReceipt {
  const RespondReceipt({required this.accepted, this.reason});
  final bool accepted;
  final String? reason; // not-pending | bad-response
  bool get late => !accepted && reason == 'not-pending';
  bool get malformed => !accepted && reason == 'bad-response';
}

class PendingApproval {
  const PendingApproval({
    required this.rpcId,
    required this.sessionId,
    required this.approvalId,
    required this.toolName,
    this.callId,
    this.reason,
  });
  final String rpcId;
  final String sessionId;
  final String approvalId;
  final String toolName;
  final String? callId;
  final String? reason;
}

class PendingQuestion {
  const PendingQuestion({required this.rpcId, required this.sessionId, required this.questions});
  final String rpcId;
  final String sessionId;
  final List<AskUserQuestionItem> questions;

  /// label 精确匹配表:questionId -> 合法 label 集(应答前本地预校验,
  /// 服务端仍是权威;本地预拒只为省一次 bad-response 往返)。
  Set<String> allowedLabelsFor(String questionId) {
    for (final q in questions) {
      if (q.id == questionId) {
        return (q.options ?? const <Map<String, dynamic>>[])
            .map((o) => o['label'] as String)
            .toSet();
      }
    }
    return const <String>{};
  }
}

class InteractorStore {
  InteractorStore({required this.api, ConnectionController? connection})
      : _connection = connection {
    _approvalsController = StreamController<List<PendingApproval>>.broadcast();
    _questionsController = StreamController<List<PendingQuestion>>.broadcast();
    _queueController = StreamController<Map<String, List<Map<String, dynamic>>>>.broadcast();
    if (connection != null) {
      _muxSub = connection.addressedMuxFrames.listen(_onAddressedFrame);
      _genSub = connection.snapshots.listen(_onGeneration);
      // host 取消 waterfall(代际切换/权威侧 resolve)→ 本地清场。
      _cancelSub = connection.waterfallCancels.listen(_onWaterfallCancel);
    }
  }

  final ApiClient api;
  final ConnectionController? _connection;
  late final StreamController<List<PendingApproval>> _approvalsController;
  late final StreamController<List<PendingQuestion>> _questionsController;
  late final StreamController<Map<String, List<Map<String, dynamic>>>> _queueController;
  StreamSubscription<AddressedMuxFrame>? _muxSub;
  StreamSubscription<ConnectionSnapshot>? _genSub;
  StreamSubscription<String>? _cancelSub;

  final Map<String, PendingApproval> _approvals = {};
  final Map<String, PendingQuestion> _questions = {};
  final Map<String, List<Map<String, dynamic>>> _queues = {};

  Stream<List<PendingApproval>> get approvals => _approvalsController.stream;
  Stream<List<PendingQuestion>> get questions => _questionsController.stream;
  Stream<Map<String, List<Map<String, dynamic>>>> get queues => _queueController.stream;

  List<PendingApproval> get currentApprovals => List.unmodifiable(_approvals.values);
  List<PendingQuestion> get currentQuestions => List.unmodifiable(_questions.values);
  Map<String, List<Map<String, dynamic>>> get currentQueues => Map.unmodifiable(_queues);

  /// 审批应答:rpcId 槽 = waterfall eventId;value 为裸 outcome 字符串。
  /// 成功/迟到都清场(成功时 waterfall 已完结,host 不再发任何帧 ——
  /// 旧形态的 approval/resolved 清场职责由本端承担)。
  Future<RespondReceipt> respondApproval(String rpcId, String sessionId, String approvalId, {required bool allow}) async {
    final receipt = await _respondOutcome(rpcId, allow ? 'allowed-once' : 'rejected');
    if (_approvals.containsKey(rpcId)) {
      _approvals.remove(rpcId);
      _approvalsController.add(currentApprovals);
    }
    return receipt;
  }

  /// 队列项删除(按 MessageId 寻址;被 claim 的 splice 赢竞态,后来者
  /// queue-item-not-found —— 服务端语义,本地不重试)。
  Future<void> removeQueueItem(String sessionId, String itemId) => api.call(
        RpcMethods.sessionUpdateQueue,
        <String, dynamic>{
          'sessionId': sessionId,
          'itemId': itemId,
          'action': <String, dynamic>{'kind': 'remove'},
        },
        parse: SessionUpdateQueueValue.fromJson,
      );

  /// 队列项插话提升(session.updateQueue kind:'steer';web queue.steer
  /// 同款)。steer-unavailable / queue-item-not-found 是合法竞态结果
  /// (轮次刚结束/项刚被 claim),调用方应静默收敛,不当错误处理。
  Future<void> steerQueueItem(String sessionId, String itemId) => api.call(
        RpcMethods.sessionUpdateQueue,
        <String, dynamic>{
          'sessionId': sessionId,
          'itemId': itemId,
          'action': <String, dynamic>{'kind': 'steer'},
        },
        parse: SessionUpdateQueueValue.fromJson,
      );

  /// 取消当前 turn(保留 pending inbox;FIFO 认领由主机驱动,客户端永不提升)。
  Future<void> cancelSession(String sessionId) => api.call(
        RpcMethods.sessionCancel,
        <String, dynamic>{'sessionId': sessionId},
        parse: SessionCancelValue.fromJson,
      );

  /// 问答应答:批次必须完整(每个 questionId 一条),label 精确匹配,
  /// multiSelect 才可多选 + custom;custom 空串拒。成功/迟到都清场。
  Future<RespondReceipt> respondQuestions(String rpcId, String sessionId, List<Map<String, dynamic>> answers) async {
    final receipt = await _respondOutcome(rpcId, <String, dynamic>{
      'answers': answers,
    });
    if (_questions.containsKey(rpcId)) {
      _questions.remove(rpcId);
      _questionsController.add(currentQuestions);
    }
    return receipt;
  }

  /// $events/result 应答:outcome 恒 {kind:'result', value}。
  /// clientId 缺席(代际切换窗口)发空串 —— 网关按未知 clientId 折业务
  /// 错误,本地收敛为迟到;不预先短路(无连接的纯域测试也要打得到 API)。
  Future<RespondReceipt> _respondOutcome(String eventId, Object value) async {
    final clientId = _connection?.eventClientId ?? '';
    try {
      await api.call<void>(
        r'$events/result',
        <String, dynamic>{
          'clientId': clientId,
          'eventId': eventId,
          'outcome': <String, dynamic>{'kind': 'result', 'value': value},
        },
        parse: (dynamic _) => null,
      );
      return const RespondReceipt(accepted: true);
    } on RpcBusinessError {
      // 网关对未知 clientId/eventId 回业务错误(waterfall 已终结)。
      return const RespondReceipt(accepted: false, reason: 'not-pending');
    }
  }

  /// 本地预校验(纪律:先 fixture 测试再 UI;服务端是权威)。
  /// 返回 null = 可发;否则返回拒绝原因(不发请求)。
  String? validateQuestionAnswers(PendingQuestion q, List<QuestionAnswerDraft> drafts) {
    final byId = <String, QuestionAnswerDraft>{};
    for (final d in drafts) {
      if (byId.containsKey(d.questionId)) return 'duplicate answer for ' + d.questionId;
      byId[d.questionId] = d;
    }
    for (final question in q.questions) {
      final d = byId[question.id];
      if (d == null) return 'missing answer for ' + question.id;
      final allowed = q.allowedLabelsFor(question.id);
      if (d.selected.any((s) => !allowed.contains(s))) {
        return 'unknown label for ' + question.id;
      }
      final multi = question.multiSelect == true;
      if (!multi && d.selected.length > 1) return 'single-select question got multiple labels: ' + question.id;
      if (d.selected.isEmpty && (d.custom == null || d.custom!.isEmpty)) {
        return 'empty answer for ' + question.id;
      }
      if (d.custom != null && d.selected.isNotEmpty && !multi) {
        return 'custom with selection on single-select: ' + question.id;
      }
    }
    if (byId.length > q.questions.length) return 'unknown question id in answers';
    return null;
  }

  /// 测试直喂(widget 测试在 fake-async zone 下真连接的 Timer 不走,
  /// 用这个绕开 ConnectionController 直接喂帧;生产路径是 mux 订阅)。
  @visibleForTesting
  void debugFeed(AddressedMuxFrame addressed) => _onAddressedFrame(addressed);

  void _onAddressedFrame(AddressedMuxFrame addressed) {
    final frame = addressed.frame;
    if (frame is MuxFrameApprovalRequested) {
      final pending = PendingApproval(
        rpcId: addressed.rpcId,
        sessionId: frame.sessionId,
        approvalId: frame.approvalId,
        toolName: frame.toolName,
        callId: frame.callId,
        reason: frame.reason,
      );
      _approvals[addressed.rpcId] = pending;
      _approvalsController.add(currentApprovals);
    } else if (frame is MuxFrameApprovalResolved) {
      // resolved 即清场(无论 outcome)。Map.removeWhere 回调是 (key, value)。
      _approvals.removeWhere((rpcId, a) => a.approvalId == frame.approvalId);
      _approvalsController.add(currentApprovals);
    } else if (frame is MuxFrameQuestionRequested) {
      _questions[addressed.rpcId] = PendingQuestion(
        rpcId: addressed.rpcId,
        sessionId: frame.sessionId,
        questions: frame.questions,
      );
      _questionsController.add(currentQuestions);
    } else if (frame is MuxFrameQuestionResolved) {
      _questions.removeWhere((rpcId, q) => q.rpcId == frame.questionRpcId);
      _questionsController.add(currentQuestions);
    } else if (frame is MuxFrameSessionQueue) {
      _queues[frame.sessionId] = frame.items;
      _queueController.add(currentQueues);
    }
  }

  /// 新代际开始(connecting):旧代际已死、新 mux 尚未打开,基线重放帧
  /// 必然还未流入 —— 此刻清场无竞态。resolved 帧 host 只 broadcast 一次、
  /// 绝不重放(mux-open 只重放 still-pending 的 requested 帧);断线窗口
  /// 错过的 resolved 没有任何补偿,不清场会让交互卡永久滞留。对齐 web
  /// 官方 Session.resync 的语义:「Superseded, not settled: the baseline
  /// replay re-sends still-pending requested frames verbatim (same rpcId)」。
  /// 队列同清:session/queue 是整帧收敛快照,host 在 mux open 后重推;
  /// 保留旧快照可能滞留幻影(web manager 的 re-baseline 同款取舍)。
  void _onGeneration(ConnectionSnapshot snap) {
    if (snap.phase != ConnectionPhase.connecting) return;
    if (_approvals.isEmpty && _questions.isEmpty && _queues.isEmpty) return;
    _approvals.clear();
    _questions.clear();
    _queues.clear();
    _approvalsController.add(currentApprovals);
    _questionsController.add(currentQuestions);
    _queueController.add(currentQueues);
  }

  /// host 取消 waterfall(权威侧 resolve / 代际终结):按 eventId 清场
  /// (approval 与 question 共用 eventId 空间,双侧都试)。
  void _onWaterfallCancel(String eventId) {
    var changed = false;
    if (_approvals.remove(eventId) != null) changed = true;
    if (_questions.remove(eventId) != null) changed = true;
    if (changed) {
      _approvalsController.add(currentApprovals);
      _questionsController.add(currentQuestions);
    }
  }

  Future<void> dispose() async {
    await _muxSub?.cancel();
    await _genSub?.cancel();
    await _cancelSub?.cancel();
    await _approvalsController.close();
    await _questionsController.close();
    await _queueController.close();
  }
}

/// UI 收集的应答草稿(预校验用)。
class QuestionAnswerDraft {
  const QuestionAnswerDraft({required this.questionId, this.selected = const <String>[], this.custom});
  final String questionId;
  final List<String> selected;
  final String? custom;
}
