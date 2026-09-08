// ChatViewModel + ChatScreen 测试:假 SessionStoreView 手动喂流,
// 不碰 socket(绕开 flutter_test 的 HttpClient 假货坑)。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/event_text.dart';
import 'package:singleman/ui/chat_screen.dart';
import 'package:singleman/ui/chat_view_model.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

class _FakeView implements SessionStoreView {
  final summariesController =
      StreamController<List<SessionSummary>>.broadcast();
  final logs = <String, SessionLog>{};
  List<SessionSummary> current = <SessionSummary>[];

  @override
  Stream<List<SessionSummary>> get summaries => summariesController.stream;

  @override
  List<SessionSummary> get currentSummaries => current;

  @override
  SessionLog logFor(String sessionId) =>
      logs.putIfAbsent(sessionId, () => SessionLog(sessionId));

  int historyLoads = 0;

  /// >0 时接下来 N 次装载抛错(测错误呈现与手动重试)。
  int historyFailures = 0;
  Completer<void>? historyGate;
  @override
  Future<void> loadHistory(String sessionId) async {
    historyLoads += 1;
    if (historyFailures > 0) {
      historyFailures -= 1;
      throw 'ApiTimeout(session.history after 30000ms)';
    }
    await historyGate?.future;
  }

  @override
  Future<void> loadOlder(String sessionId) async {
    if (loadOlderError != null) throw loadOlderError!;
  }

  /// 非空时 loadOlder 抛此错误(测「加载更早」失败的可见横幅)。
  Object? loadOlderError;

  @override
  Future<String> fork(String sessionId, {int? atSeq}) async => 'forked';

  void emit() {
    current = List.of(current);
    summariesController.add(current);
  }
}

SessionSummary _summary(String id, {bool running = false}) => SessionSummary(
  sessionId: id,
  updatedAt: 1786723600000,
  running: running,
  blank: false,
);

SessionEvent _msgEvent(int seq, String role, String text) => SessionEvent(
  type: '$role/message',
  seq: seq,
  time: (1786723600000 + seq).toDouble(),
  data: <String, dynamic>{
    'id': 'm-$seq',
    'role': role,
    'content': <Map<String, dynamic>>[
      <String, dynamic>{'type': 'text', 'text': text},
    ],
    'source': <String, dynamic>{'kind': role == 'user' ? 'user' : 'model'},
  },
);

void main() {
  test(
    'select() triggers loadHistory and renders after events arrive',
    () async {
      final view = _FakeView();
      view.current = [_summary('s1')];
      view.logFor('s1');
      final vm = ChatViewModel(store: view, connection: null);
      view.emit();
      await Future<void>.delayed(Duration.zero);
      expect(view.historyLoads, 1); // 自动选中首会话即触发
      vm.select('s2');
      expect(view.historyLoads, 2); // 手动切换再触发
      // 历史返回(模拟 loadHistory 后事件入 s2 的日志;选中项是 s2)→ 气泡出现。
      final log2 = view.logFor('s2');
      log2.append(_msgEvent(1, 'user', '历史消息'));
      await Future<void>.delayed(Duration.zero);
      expect(vm.bubbles.map((b) => b.text), contains('历史消息'));
      vm.dispose();
    },
  );

  test('乐观占位气泡同步进入节点流(即发即见);真帧回流后被撤', () async {
    final view = _FakeView();
    view.current = [_summary('s1')];
    view.logFor('s1');
    final vm = ChatViewModel(store: view, connection: null);
    view.emit();
    await Future<void>.delayed(Duration.zero);

    // 发送中:ephemeral 以负数 seq 的 ChatNodeUser 追加在节点流尾部。
    var sent = <String>[];
    await vm.send('hello', (id, text) async {
      sent.add(text);
      // 真帧在发送 future 完成前尚未回流;此刻节点流应含乐观占位。
      expect(
        vm.nodes.whereType<ChatNodeUser>().map((n) => n.text),
        contains('hello'),
      );
    });
    await Future<void>.delayed(Duration.zero);
    final log = view.logFor('s1');
    log.append(_msgEvent(1, 'user', 'hello'));
    await Future<void>.delayed(Duration.zero);
    // 真帧到达 → 占位被撤,只剩真实节点(seq=1)。
    final users = vm.nodes.whereType<ChatNodeUser>().toList();
    expect(users, hasLength(1));
    expect(users.single.seq, 1);
    vm.dispose();
  });

  test('历史加载失败落 lastError;retryHistory 清错重载,成功后横幅可退场', () async {
    final view = _FakeView();
    view.current = [_summary('s1')];
    view.logFor('s1');
    final vm = ChatViewModel(store: view, connection: null);
    view.emit();
    await Future<void>.delayed(Duration.zero);

    view.historyFailures = 1;
    vm.select('s2');
    await Future<void>.delayed(Duration.zero);
    expect(vm.lastError, isNotNull);
    expect(vm.lastError, contains('历史消息加载失败'));
    expect(view.historyLoads, 2);

    expect(vm.canRetryLastError, isTrue);

    // 手动重试:错误先清且立即进入 loading,装载成功后退场。
    final retryGate = Completer<void>();
    view.historyGate = retryGate;
    final retry = vm.retryHistory();
    expect(view.historyLoads, 3);
    expect(vm.lastError, isNull);
    expect(vm.canRetryLastError, isFalse);
    expect(vm.historyLoading, isTrue);
    retryGate.complete();
    await retry;
    expect(vm.historyLoading, isFalse);
    view.historyGate = null;

    // 切换会话也清旧错。
    view.historyFailures = 1;
    vm.select('s1');
    await Future<void>.delayed(Duration.zero);
    expect(vm.lastError, isNotNull);
    vm.select('s2');
    await Future<void>.delayed(Duration.zero);
    expect(vm.lastError, isNull);
    vm.lastError = '发送失败: boom';
    expect(vm.canRetryLastError, isFalse);
    var notifications = 0;
    vm.addListener(() => notifications++);
    vm.dismissLastError();
    expect(vm.lastError, isNull);
    expect(notifications, 1);
    vm.dispose();
  });

  test('canCompose 与连接状态分离,canSend 仍要求 ready', () async {
    final view = _FakeView();
    view.current = [_summary('s1')];
    final vm = ChatViewModel(store: view, connection: null);
    view.emit();
    await Future<void>.delayed(Duration.zero);

    expect(vm.phase, ConnectionPhase.connecting);
    expect(vm.canCompose, isTrue);
    expect(vm.canSend, isFalse);

    vm.phase = ConnectionPhase.ready;
    expect(vm.canCompose, isTrue);
    expect(vm.canSend, isTrue);

    vm.select('missing');
    expect(vm.canCompose, isFalse);
    expect(vm.canSend, isFalse);
    await Future<void>.delayed(Duration.zero);
    vm.dispose();
  });

  test('权威摘要移除当前会话后自动切到下一条，不再向旧 id 发送', () async {
    final view = _FakeView();
    view.current = [_summary('s1'), _summary('s2')];
    final vm = ChatViewModel(store: view, connection: null);
    view.emit();
    await Future<void>.delayed(Duration.zero);
    expect(vm.selectedId, 's1');

    view.current = [_summary('s2')];
    view.emit();
    await Future<void>.delayed(Duration.zero);

    expect(vm.selectedId, 's2');
    expect(vm.canCompose, isTrue);
    String? addressed;
    await vm.send('next', (id, _) async => addressed = id);
    expect(addressed, 's2');
    vm.dispose();
  });

  test('send 失败撤销乐观占位、不污染 lastError 并向上重抛', () async {
    final view = _FakeView();
    view.current = [_summary('s1')];
    final vm = ChatViewModel(store: view, connection: null);
    view.emit();
    await Future<void>.delayed(Duration.zero);
    final failure = StateError('send failed');

    await expectLater(
      vm.send('hello', (id, text) async {
        expect(id, 's1');
        expect(text, 'hello');
        throw failure;
      }),
      throwsA(same(failure)),
    );

    expect(vm.nodes.whereType<ChatNodeUser>(), isEmpty);
    expect(vm.lastError, isNull);
    vm.dispose();
  });

  test('extractText pulls text blocks, skips images', () {
    expect(
      extractText(<String, dynamic>{
        'content': [
          {'type': 'text', 'text': 'a'},
          {'type': 'image', 'mediaType': 'image/png', 'data': 'x'},
          {'type': 'text', 'text': 'b'},
        ],
      }),
      'a\nb',
    );
    expect(extractText(<String, dynamic>{}), '');
    expect(extractText(null), '');
  });

  test(
    'VM folds log events into user/assistant bubbles, skips injected context',
    () async {
      final view = _FakeView();
      view.current = [_summary('s1')];
      view.logFor('s1');
      final vm = ChatViewModel(store: view, connection: null);
      view.emit();
      await Future<void>.delayed(Duration.zero);
      expect(vm.sessions, hasLength(1));
      expect(vm.selectedId, 's1');

      final log = view.logFor('s1');
      log.append(_msgEvent(1, 'user', 'hello'));
      log.append(_msgEvent(2, 'assistant', 'hi there'));
      // 合成上下文(source.kind != user)不冒泡。
      log.append(
        SessionEvent(
          type: 'user/message',
          seq: 3,
          time: 1.0,
          data: <String, dynamic>{
            'content': [
              {'type': 'text', 'text': 'injected'},
            ],
            'source': <String, dynamic>{'kind': 'plugin'},
          },
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(vm.bubbles, hasLength(2));
      expect(vm.bubbles[0].role, 'user');
      expect(vm.bubbles[0].text, 'hello');
      expect(vm.bubbles[1].text, 'hi there');
      vm.dispose();
    },
  );

  SessionEvent chunkEvent(int seq, String text) => SessionEvent(
    type: 'assistant/chunk',
    seq: seq,
    time: (1786723600000 + seq).toDouble(),
    data: <String, dynamic>{
      'turn': 1,
      'step': 1,
      'chunk': <String, dynamic>{
        'type': 'text-delta',
        'index': 0,
        'text': text,
      },
    },
  );

  test('流式重算节流分档:纯 chunk 慢档(250ms)合并;结构事件立即落地', () async {
    final view = _FakeView();
    view.current = [_summary('s1')];
    final log = view.logFor('s1');
    final vm = ChatViewModel(store: view, connection: null);
    view.emit();
    await Future<void>.delayed(Duration.zero);

    var notifications = 0;
    vm.addListener(() => notifications++);

    // 突发 20 个纯 chunk delta(同一轮):microtask 合并 + leading 立即。
    for (var i = 0; i < 20; i++) {
      log.append(chunkEvent(100 + i, 'd$i '));
    }
    await Future<void>.delayed(Duration.zero);
    expect(notifications, 1);
    expect(
      vm.nodes.whereType<ChatNodeAssistant>().single.text,
      contains('d19'),
    );

    // 慢档窗口(250ms)内的后续 chunk:不重算,合并到尾沿。
    for (var i = 20; i < 40; i++) {
      log.append(chunkEvent(100 + i, 'd$i '));
    }
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(notifications, 1); // 尾沿(250ms)未到,仍是旧状态
    // 过窗后尾沿落地:最终帧可见(纯流式下 UI 每窗至多一次全量重算)。
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(notifications, 2);
    expect(
      vm.nodes.whereType<ChatNodeAssistant>().single.text,
      contains('d39'),
    );

    // 结构事件(非 chunk,如 user/message)不受慢档拖延:立即落地。
    log.append(_msgEvent(500, 'user', '结构变化'));
    await Future<void>.delayed(Duration.zero);
    expect(notifications, 3);
    expect(vm.bubbles.last.text, '结构变化');
    vm.dispose();
  });

  test(
    'selectedAgentPreset 优先回溯 agent-preset/selected 事件(blank 会话切换后选中态即时收敛)',
    () async {
      final view = _FakeView();
      // blank 会话:summary 快照无预设(主机默认)。
      view.current = [
        SessionSummary(
          sessionId: 'b1',
          updatedAt: 1786723600000,
          running: false,
          blank: true,
        ),
      ];
      final log = view.logFor('b1');
      final vm = ChatViewModel(store: view, connection: null);
      view.emit();
      await Future<void>.delayed(Duration.zero);
      expect(vm.selectedId, 'b1');
      expect(vm.selectedAgentPreset, isNull, reason: '无记录 = 主机默认');

      // host 在 agentPreset.select 成功后追加会话事件(web 同源):
      // 修复前 getter 只读 summary 快照 → 切换 popup 消失但选中态不变。
      log.append(
        const SessionEvent(
          type: 'agent-preset/selected',
          seq: 1,
          time: 1786723601000,
          data: {'agentPreset': 'code'},
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(vm.selectedAgentPreset, 'code');

      // 再次切换:最新事件胜出。
      log.append(
        const SessionEvent(
          type: 'agent-preset/selected',
          seq: 2,
          time: 1786723602000,
          data: {'agentPreset': 'minimal'},
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(vm.selectedAgentPreset, 'minimal');
      vm.dispose();
    },
  );

  testWidgets('ChatScreen renders bubbles and phase badge', (tester) async {
    // testWidgets 的 body 跑在 fake-async zone:Future.delayed 在第一次 pump
    // 前永不落地 —— 一律用 tester.pump() 当微任务冲刷原语。
    final view = _FakeView();
    view.current = [_summary('s1')];
    final log = view.logFor('s1');
    final vm = ChatViewModel(store: view, connection: null);
    view.emit();
    await tester.pump();
    log.append(_msgEvent(1, 'user', 'hello'));
    log.append(_msgEvent(2, 'assistant', 'hi'));
    await tester.pump();
    vm.phase = ConnectionPhase.ready;
    vm.generation = 3;

    await tester.pumpWidget(
      MaterialApp(
        home: ChatSenderBinding(
          sender: (id, text) async {},
          child: ChatScreen(vm: vm),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('hello'), findsOneWidget);
    expect(find.text('hi'), findsOneWidget);
    // ready 态徽标改显「已连接」(「gen N」对用户表意不明,已重构;
    // 代际诊断信息收进徽标 tooltip)。
    expect(find.text('已连接'), findsOneWidget);
    vm.dispose();
  });

  test('「加载更早」失败 → lastError 横幅可见(不再静默),防重入解除', () async {
    final view = _FakeView();
    view.current = [_summary('s1')];
    view.logFor('s1');
    view.loadOlderError = 'CarrierError(socket: connection reset)';
    final vm = ChatViewModel(store: view, connection: null);
    view.emit();
    await Future<void>.delayed(Duration.zero);
    expect(vm.lastError, isNull);

    await vm.loadOlderSelected();
    // 失败必须可见:横幅文案(非首屏装载前缀 → dismiss-only,重试入口
    // = 恢复可点的「加载更早」按钮本身)。
    expect(vm.lastError, contains('加载更早消息失败'));
    expect(vm.loadingOlderSelected, isFalse); // finally 解除防重入。

    // 成功后横幅随新动作清除。
    view.loadOlderError = null;
    await vm.loadOlderSelected();
    expect(vm.lastError, contains('加载更早消息失败')); // 旧横幅不清(仅新发送/装载清)—— 按当前语义。
    vm.dismissLastError();
    expect(vm.lastError, isNull);
    vm.dispose();
  });
}
