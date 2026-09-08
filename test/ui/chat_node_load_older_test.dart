// 主列表「向上翻加载更早历史」测试:顶部按钮门控/loading/锚定补偿/
// 异常恢复/会话切换无残留补偿。对齐 web ChatView 顶部手动按钮语义。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/ui/chat_view_model.dart';
import 'package:singleman/ui/node_widgets.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

ChatNode _msg(int seq, {int bulk = 20}) =>
    ChatNodeUser(seq: seq, type: 'user/message', text: '消息 $seq' * bulk);

double _offset(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable).first)
    .position
    .pixels;

double _maxExtent(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable).first)
    .position
    .maxScrollExtent;

class _Harness extends StatefulWidget {
  const _Harness({required this.initial});
  final List<ChatNode> initial;
  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late List<ChatNode> nodes = widget.initial;
  String sessionId = 's1';
  bool hasOlder = false;
  bool loadingOlder = false;
  Future<void> Function()? onLoadOlder;
  int calls = 0;

  Future<void> call() {
    calls += 1;
    return onLoadOlder?.call() ?? Future.value();
  }

  void mutate(void Function() fn) => setState(fn);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            height: 640,
            child: ChatNodeList(
              nodes: nodes,
              sessionId: sessionId,
              hasOlder: hasOlder,
              loadingOlder: loadingOlder,
              onLoadOlder: hasOlder ? call : null,
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _settleBottom(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  testWidgets('节点 key 含 sessionId 且不随 tail/body 位置变化', (tester) async {
    await tester.pumpWidget(_Harness(initial: [_msg(1)]));
    final st = tester.state<_HarnessState>(find.byType(_Harness));
    const s1Node1 = ValueKey('node-s1-1-user/message');
    expect(find.byKey(s1Node1), findsOneWidget);

    st.mutate(() => st.nodes = [...st.nodes, _msg(2)]);
    await tester.pump();
    expect(
      find.byKey(s1Node1),
      findsOneWidget,
      reason: '原尾节点变成中间节点时 key 必须保持稳定',
    );
    expect(
      find.byKey(const ValueKey('node-s1-2-user/message')),
      findsOneWidget,
    );

    st.mutate(() => st.sessionId = 's2');
    await tester.pump();
    expect(find.byKey(s1Node1), findsNothing);
    expect(
      find.byKey(const ValueKey('node-s2-1-user/message')),
      findsOneWidget,
    );
  });

  testWidgets('hasOlder=true 渲染顶部按钮;false 不渲染', (tester) async {
    await tester.pumpWidget(
      _Harness(initial: [for (var i = 0; i < 3; i++) _msg(i)]),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('load-older')), findsNothing);

    tester.state<_HarnessState>(find.byType(_Harness)).mutate(() {});
    tester.state<_HarnessState>(find.byType(_Harness)).hasOlder = true;
    await tester.pump();
    expect(find.byKey(const ValueKey('load-older')), findsOneWidget);
  });

  testWidgets('点击触发回调;loadingOlder 态按钮禁用+文案', (tester) async {
    final completer = Completer<void>();
    final h = _Harness(initial: [for (var i = 0; i < 3; i++) _msg(i)]);
    await tester.pumpWidget(h);
    final st = tester.state<_HarnessState>(find.byType(_Harness));
    st.mutate(() {
      st.hasOlder = true;
      st.onLoadOlder = () => completer.future;
    });
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('load-older')));
    await tester.pump();
    expect(st.calls, 1);

    // loading 中:禁用 + 「加载中…」。
    st.mutate(() => st.loadingOlder = true);
    await tester.pump();
    final btn = tester.widget<OutlinedButton>(
      find.byWidgetPredicate((w) => w is OutlinedButton).first,
    );
    expect(btn.onPressed, isNull);
    expect(find.text('加载中…'), findsOneWidget);

    // 完成后恢复可点。
    st.mutate(() => st.loadingOlder = false);
    completer.complete();
    await tester.pump();
    expect(find.text('加载更早'), findsOneWidget);
  });

  testWidgets('前插落地后锚定补偿:保持距底距离,不跳底', (tester) async {
    final h = _Harness(initial: [for (var i = 0; i < 40; i++) _msg(i)]);
    await tester.pumpWidget(h);
    final st = tester.state<_HarnessState>(find.byType(_Harness));
    await _settleBottom(tester);
    expect(_offset(tester), _maxExtent(tester));

    // 滚到顶部(用户翻历史,停跟随):直接程序置顶模拟已翻到顶的状态。
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pump();
    expect(_offset(tester), 0);

    st.mutate(() {
      st.hasOlder = true;
      st.onLoadOlder = () async {
        st.mutate(() => st.nodes = [for (var i = -20; i < 40; i++) _msg(i)]);
      };
    });
    await tester.pump();
    final distanceBefore = _maxExtent(tester) - _offset(tester);

    await tester.tap(find.byKey(const ValueKey('load-older')));
    await tester.pump();
    // 锚定收敛:逐帧追到距底距离恢复。
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final distanceAfter = _maxExtent(tester) - _offset(tester);
    expect(distanceAfter, closeTo(distanceBefore, 4));
    // 且不在底部(未跳底)。
    expect(_offset(tester), lessThan(_maxExtent(tester) - 100));
  });

  testWidgets('回调异常:静默恢复,按钮可再点', (tester) async {
    final h = _Harness(initial: [for (var i = 0; i < 3; i++) _msg(i)]);
    await tester.pumpWidget(h);
    final st = tester.state<_HarnessState>(find.byType(_Harness));
    st.mutate(() {
      st.hasOlder = true;
      st.onLoadOlder = () async => throw 'network down';
    });
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('load-older')));
    await tester.pump();
    expect(st.calls, 1);
    expect(tester.takeException(), isNull); // 异常被吞,不冒泡

    // 恢复后再点:回调再次触发。
    st.mutate(() => st.onLoadOlder = () async {});
    await tester.tap(find.byKey(const ValueKey('load-older')));
    await tester.pump();
    expect(st.calls, 2);
  });

  testWidgets('会话切换:无残留补偿(按会话切换语义贴底)', (tester) async {
    final h = _Harness(initial: [for (var i = 0; i < 40; i++) _msg(i)]);
    await tester.pumpWidget(h);
    final st = tester.state<_HarnessState>(find.byType(_Harness));
    await _settleBottom(tester);
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pump();

    // 点击后回调挂起(未完成);此刻切会话 → 新节点尾部追加形态。
    final gate = Completer<void>();
    st.mutate(() {
      st.hasOlder = true;
      st.onLoadOlder = () => gate.future;
    });
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('load-older')));
    await tester.pump();

    st.mutate(() {
      st.sessionId = 's2';
      st.nodes = [for (var i = 100; i < 140; i++) _msg(i)];
    });
    gate.complete();
    await tester.pump();
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    // 会话切换语义:回到贴底跟随(无锚定补偿把用户留在半空)。
    expect(_offset(tester), _maxExtent(tester));
  });

  group('ChatViewModel.loadingOlderSelected 时序', () {
    test('装载期间置位,完成清除;异常写 lastError 横幅(可见,不再静默)', () async {
      final view = _FakeView();
      view.current = [_summary('s1')];
      view.logFor('s1')..hasOlder = true;
      final vm = ChatViewModel(store: view, connection: null);
      view.emit();
      await Future<void>.delayed(Duration.zero);
      expect(vm.hasOlderSelected, isTrue);

      final gate = Completer<void>();
      view.loadOlderImpl = (_) => gate.future;
      final fut = vm.loadOlderSelected();
      await Future<void>.delayed(Duration.zero);
      expect(vm.loadingOlderSelected, isTrue);
      gate.complete();
      await fut;
      expect(vm.loadingOlderSelected, isFalse);
      expect(vm.lastError, isNull);

      // 异常:可见横幅(dismiss-only;重试入口 = 恢复可点的按钮本身),
      // 防重入状态复位。
      view.loadOlderImpl = (_) async => throw 'boom';
      await vm.loadOlderSelected();
      expect(vm.loadingOlderSelected, isFalse);
      expect(vm.lastError, contains('加载更早消息失败'));
      vm.dispose();
    });

    test('装载期间重入被挡', () async {
      final view = _FakeView();
      view.current = [_summary('s1')];
      view.logFor('s1')..hasOlder = true;
      final vm = ChatViewModel(store: view, connection: null);
      view.emit();
      await Future<void>.delayed(Duration.zero);

      final gate = Completer<void>();
      view.loadOlderImpl = (_) => gate.future;
      final a = vm.loadOlderSelected();
      final b = vm.loadOlderSelected(); // 重入
      await Future<void>.delayed(Duration.zero);
      expect(view.loadOlderCalls, 1);
      gate.complete();
      await a;
      await b;
      expect(view.loadOlderCalls, 1);
      vm.dispose();
    });
  });
}

SessionSummary _summary(String id) => SessionSummary(
  sessionId: id,
  updatedAt: 1786723600000,
  running: false,
  blank: false,
);

class _FakeView implements SessionStoreView {
  final summariesController =
      StreamController<List<SessionSummary>>.broadcast();
  final logs = <String, SessionLog>{};
  List<SessionSummary> current = <SessionSummary>[];
  int loadOlderCalls = 0;
  Future<void> Function(String)? loadOlderImpl;

  @override
  Stream<List<SessionSummary>> get summaries => summariesController.stream;

  @override
  List<SessionSummary> get currentSummaries => current;

  @override
  SessionLog logFor(String sessionId) =>
      logs.putIfAbsent(sessionId, () => SessionLog(sessionId));

  @override
  Future<void> loadHistory(String sessionId) async {}

  @override
  Future<void> loadOlder(String sessionId) {
    loadOlderCalls += 1;
    return loadOlderImpl?.call(sessionId) ?? Future.value();
  }

  @override
  Future<String> fork(String sessionId, {int? atSeq}) async => 'forked';

  void emit() {
    current = List.of(current);
    summariesController.add(current);
  }
}
