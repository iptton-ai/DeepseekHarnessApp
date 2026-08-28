// 草稿保存/恢复 widget 测试(ChatScreen + DraftStore 注入):
// - 会话 A 输入 → 切 B → 切回 A 文本恢复(restore on mount/switch)
// - 发送成功后草稿移除(空串 write 规范为移除)
// - null store 时行为同旧(切会话清空,不恢复)
// 模式:假 SessionStoreView 手动喂流(镜像 chat_view_model_test),不碰 socket。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/sessions/draft_store.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/ui/chat_screen.dart';
import 'package:singleman/ui/chat_view_model.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

class _FakeView implements SessionStoreView {
  final summariesController = StreamController<List<SessionSummary>>.broadcast();
  final logs = <String, SessionLog>{};
  List<SessionSummary> current = <SessionSummary>[];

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
  Future<void> loadOlder(String sessionId) async {}

  @override
  Future<String> fork(String sessionId, {int? atSeq}) async => 'forked';

  void emit() {
    current = List.of(current);
    summariesController.add(current);
  }
}

SessionSummary _summary(String id) => SessionSummary(
      sessionId: id,
      updatedAt: 1786723600000,
      running: false,
      blank: false,
    );

const _inputKey = ValueKey('composer-input');
const _sendKey = ValueKey('composer-send');

String _inputText(WidgetTester tester) =>
    tester.widget<TextField>(find.byKey(_inputKey)).controller!.text;

/// 防抖窗拉长到 30s:测试内永不触发落盘(fake zone 真文件 IO 不推进,
/// AGENTS.md 已知坑同源);收尾 cancelPendingFlushForTest 清 pending timer。
/// overridePath 指向不存在的路径即可 —— 永不触碰磁盘。
var _seq = 0;
DraftStore _makeDraftStore() => DraftStore(
      overridePath: '/nonexistent-draft-path-${_seq++}/drafts.json',
      debounce: const Duration(seconds: 30),
    );

Future<ChatViewModel> _pumpedVm(
  WidgetTester tester,
  _FakeView view, {
  DraftStore? draftStore,
  Future<void> Function(String id, String text)? sender,
}) async {
  final vm = ChatViewModel(store: view, connection: null);
  view.emit();
  await tester.pump();
  vm.phase = ConnectionPhase.ready;
  vm.generation = 3;
  await tester.pumpWidget(MaterialApp(
    home: ChatSenderBinding(
      sender: sender ?? (id, text) async {},
      child: ChatScreen(vm: vm, draftStore: draftStore),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 100));
  return vm;
}

void main() {

  testWidgets('会话 A 输入 → 切 B 清空 → 切回 A 恢复草稿', (tester) async {
    final view = _FakeView()
      ..current = [_summary('a'), _summary('b')]
      ..logFor('a')
      ..logFor('b');
    final drafts = _makeDraftStore();
    final vm = await _pumpedVm(tester, view, draftStore: drafts);
    expect(vm.selectedId, 'a');

    await tester.enterText(find.byKey(_inputKey), '草稿 A');
    await tester.pump();
    expect(drafts.read('a'), '草稿 A');

    vm.select('b');
    await tester.pump(const Duration(milliseconds: 100));
    expect(_inputText(tester), '');

    vm.select('a');
    await tester.pump(const Duration(milliseconds: 100));
    expect(_inputText(tester), '草稿 A');
    drafts.cancelPendingFlushForTest();
    vm.dispose();
  });

  testWidgets('发送成功后草稿移除', (tester) async {
    final view = _FakeView()
      ..current = [_summary('a')]
      ..logFor('a');
    final drafts = _makeDraftStore();
    final sent = <String>[];
    final vm = await _pumpedVm(
      tester,
      view,
      draftStore: drafts,
      sender: (id, text) async {
        sent.add(text);
      },
    );

    await tester.enterText(find.byKey(_inputKey), '要发出去的');
    await tester.pump();
    expect(drafts.read('a'), '要发出去的');

    await tester.tap(find.byKey(_sendKey));
    await tester.pump(const Duration(milliseconds: 100));
    expect(sent, ['要发出去的']);
    expect(_inputText(tester), '');
    expect(drafts.read('a'), isNull);
    drafts.cancelPendingFlushForTest();
    vm.dispose();
  });

  testWidgets('null store:切会话清空、切回不恢复(旧行为)', (tester) async {
    final view = _FakeView()
      ..current = [_summary('a'), _summary('b')]
      ..logFor('a')
      ..logFor('b');
    final vm = await _pumpedVm(tester, view);

    await tester.enterText(find.byKey(_inputKey), '不会保留');
    await tester.pump();
    vm.select('b');
    await tester.pump(const Duration(milliseconds: 100));
    expect(_inputText(tester), '');
    vm.select('a');
    await tester.pump(const Duration(milliseconds: 100));
    expect(_inputText(tester), '');
    vm.dispose();
  });
}
