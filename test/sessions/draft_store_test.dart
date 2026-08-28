// DraftStore 单元测试(草稿保存/恢复持久化回路):
// - 读写回路 / 空串规范移除 / 值未变 no-op
// - 防抖整体落盘(短窗注入 + 手动等 timer)
// - load 恢复 / 损坏文件静默重置为空
// - 条目上限按最后写入时间淘汰最旧
// - remove 立即落盘
// 模式:overridePath + 临时目录,不碰 HOME 与 path_provider。
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/draft_store.dart';

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('draft-store-test');
  });

  tearDown(() async {
    await tmp.delete(recursive: true);
  });

  String path(String name) => '${tmp.path}/$name';

  test('读写回路 + 空串移除 + 空白读为 null', () {
    final store = DraftStore(overridePath: path('a.json'));
    store.write('s1', 'hello');
    expect(store.read('s1'), 'hello');
    expect(store.contains('s1'), isTrue);

    store.write('s1', '   ');
    expect(store.read('s1'), isNull);
    expect(store.contains('s1'), isFalse);

    expect(store.read('missing'), isNull);
  });

  test('防抖落盘:窗口内合并,到点整体写盘;load 恢复', () async {
    final file = path('b.json');
    final store = DraftStore(overridePath: file, debounce: const Duration(milliseconds: 5));
    store.write('s1', 'one');
    store.write('s2', 'two');
    store.write('s1', 'one-updated'); // 重写 s1 = 最旧淘汰序维护点
    // 未到窗口:不落盘。
    expect(File(file).existsSync(), isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(File(file).existsSync(), isTrue);

    final restored = DraftStore(overridePath: file);
    await restored.load();
    expect(restored.read('s1'), 'one-updated');
    expect(restored.read('s2'), 'two');
  });

  test('remove 立即落盘', () async {
    final file = path('c.json');
    final store = DraftStore(overridePath: file, debounce: const Duration(seconds: 30));
    store.write('s1', 'keep');
    store.write('s2', 'gone');
    await store.flushForTest();
    store.remove('s2');
    await store.lastPersistForTest;
    final restored = DraftStore(overridePath: file);
    await restored.load();
    expect(restored.read('s1'), 'keep');
    expect(restored.read('s2'), isNull);
  });

  test('损坏文件 load 静默重置为空;非法形状同样静默', () async {
    final file = path('d.json');
    File(file).writeAsStringSync('{ not json !!');
    final store = DraftStore(overridePath: file);
    await store.load();
    expect(store.read('any'), isNull);

    File(file).writeAsStringSync(jsonEncode({'version': 1, 'drafts': 'oops'}));
    final store2 = DraftStore(overridePath: file);
    await store2.load();
    expect(store2.read('any'), isNull);

    // 非法条目(值非字符串/空白串)被丢弃,合法条目保留。
    File(file).writeAsStringSync(jsonEncode({
      'version': 1,
      'drafts': {'ok': 'fine', 'bad': 42, 'blank': '   '},
    }));
    final store3 = DraftStore(overridePath: file);
    await store3.load();
    expect(store3.read('ok'), 'fine');
    expect(store3.read('bad'), isNull);
    expect(store3.read('blank'), isNull);
  });

  test('load 后超限裁剪保最新;write 超限按最后写入时间淘汰最旧', () async {
    final small = 3;
    final file = path('e.json');
    final seed = DraftStore(
      overridePath: file,
      maxEntries: 10,
      debounce: const Duration(seconds: 30),
    );
    for (var i = 0; i < 5; i++) {
      seed.write('s$i', 'v$i');
    }
    await seed.flushForTest();

    final loaded = DraftStore(overridePath: file, maxEntries: small);
    await loaded.load();
    expect(loaded.read('s0'), isNull); // 装载即裁到上限,最旧丢弃
    expect(loaded.read('s4'), 'v4');

    final store = DraftStore(overridePath: path('e2.json'), maxEntries: small);
    store.write('a', '1');
    store.write('b', '2');
    store.write('c', '3');
    store.write('d', '4'); // 淘汰 a
    expect(store.read('a'), isNull);
    store.write('b', '2x'); // b 刷新为最新
    store.write('e', '5'); // 淘汰 c(而非 b)
    expect(store.read('b'), '2x');
    expect(store.read('c'), isNull);
    expect(store.read('d'), '4');
    expect(store.read('e'), '5');
  });
}
