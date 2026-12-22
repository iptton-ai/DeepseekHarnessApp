// UiPrefsStore — 设备级界面偏好持久化(多选是否含思考/工具)验收。
// 文件路径走 overridePath 注入(不碰真 HOME),读写失败静默回退。
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/ui_prefs_store.dart';
import 'package:singleman/sessions/transcript_view.dart';
import 'package:singleman/ui/message_selection.dart';
import 'package:singleman/sessions/event_nodes.dart';

void main() {
  late Directory tmp;
  late String path;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('ui-prefs-test');
    path = '${tmp.path}/ui-prefs.json';
  });

  tearDown(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  test('默认关闭:未落盘/文件缺失时 selectAuxiliary 为 false', () async {
    final store = UiPrefsStore(overridePath: path);
    await store.load();
    expect(store.selectAuxiliary, isFalse);
  });

  test('写入后落盘并可读回,且广播变更', () async {
    final store = UiPrefsStore(overridePath: path);
    var notified = 0;
    store.addListener(() => notified++);

    await store.setSelectAuxiliary(true);
    expect(store.selectAuxiliary, isTrue);
    expect(notified, 1);
    expect(File(path).readAsStringSync(), contains('"selectAuxiliary":true'));

    final reloaded = UiPrefsStore(overridePath: path);
    await reloaded.load();
    expect(reloaded.selectAuxiliary, isTrue);
  });

  test('同值写入不重复广播(开关抖动不刷屏)', () async {
    final store = UiPrefsStore(overridePath: path);
    await store.setSelectAuxiliary(true);
    var notified = 0;
    store.addListener(() => notified++);
    await store.setSelectAuxiliary(true);
    expect(notified, 0);
  });

  test('文件损坏/类型不符:读失败静默回退默认值', () async {
    File(path).writeAsStringSync('{ not json');
    final store = UiPrefsStore(overridePath: path);
    await store.load();
    expect(store.selectAuxiliary, isFalse);

    File(path).writeAsStringSync('{"selectAuxiliary":"yes"}');
    final store2 = UiPrefsStore(overridePath: path);
    await store2.load();
    expect(store2.selectAuxiliary, isFalse);
  });

  test('控制器跟随偏好:关掉辅助开关后已选辅助项被摘除', () async {
    final store = UiPrefsStore(overridePath: path);
    await store.setSelectAuxiliary(true);
    final selection = MessageSelectionController(prefs: store);
    final think = ChatNodeThink(seq: 3, type: 'assistant/chunk/reasoning', text: '想法');
    final user = ChatNodeUser(seq: 1, type: 'user/message', text: '你好');

    expect(selection.canSelect(think), isTrue);
    selection.begin(think);
    expect(selection.count, 1);
    selection.toggle(user);
    expect(selection.count, 2);

    await store.setSelectAuxiliary(false);
    expect(selection.canSelect(think), isFalse);
    expect(selection.count, 1, reason: '辅助项应被摘除,主内容保留');

    selection.exit();
    expect(selection.active, isFalse);
    expect(selection.count, 0);
  });

  test('transcriptView 默认 detailed;写入落盘并读回', () async {
    final store = UiPrefsStore(overridePath: path);
    await store.load();
    expect(store.transcriptView, TranscriptViewMode.detailed);

    var notified = 0;
    store.addListener(() => notified++);
    await store.setTranscriptView(TranscriptViewMode.verbose);
    expect(notified, 1);
    expect(store.transcriptView, TranscriptViewMode.verbose);

    final reloaded = UiPrefsStore(overridePath: path);
    await reloaded.load();
    expect(reloaded.transcriptView, TranscriptViewMode.verbose);
  });

  test('legacy/未知存档值读作 detailed,不回写', () async {
    File(path).writeAsStringSync('{"transcriptView":"expanded"}');
    final store = UiPrefsStore(overridePath: path);
    await store.load();
    expect(store.transcriptView, TranscriptViewMode.detailed);
  });

  test('多键整体写:transcriptView 写入不丢 selectAuxiliary(反之亦然)', () async {
    final store = UiPrefsStore(overridePath: path);
    await store.setSelectAuxiliary(true);
    await store.setTranscriptView(TranscriptViewMode.compact);
    final raw = File(path).readAsStringSync();
    expect(raw, contains('"selectAuxiliary":true'));
    expect(raw, contains('"transcriptView":"compact"'));

    final reloaded = UiPrefsStore(overridePath: path);
    await reloaded.load();
    expect(reloaded.selectAuxiliary, isTrue);
    expect(reloaded.transcriptView, TranscriptViewMode.compact);
  });
}
