// DraftStore 单元测试(草稿保存/恢复持久化回路):
// - 读写回路 / 空串规范移除 / 值未变 no-op
// - 防抖整体落盘(短窗注入 + 手动等 timer)
// - load 恢复 / 损坏文件静默重置为空
// - 条目上限按最后写入时间淘汰最旧
// - remove 立即落盘
// - 图片草稿(带图草稿恢复失败修复):字节落盘 + manifest 回路 /
//   发送清空删文件 / v1 兼容 / 缺文件剔除 / remove+裁剪清目录 / 孤儿清扫
// 模式:overridePath + 临时目录,不碰 HOME 与 path_provider。
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/attachments.dart';
import 'package:singleman/sessions/draft_store.dart';

/// 最小 1x1 PNG 头(字节内容不校验,只当 opaque 载荷)。
final Uint8List _pngBytes = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89,
]);

final Uint8List _jpgBytes = Uint8List.fromList(List<int>.filled(16, 0xAB));

PendingImage _img({
  String mediaType = 'image/png',
  Uint8List? bytes,
  int width = 320,
  int height = 240,
  String? name,
}) =>
    PendingImage(
      bytes: bytes ?? _pngBytes,
      mediaType: mediaType,
      width: width,
      height: height,
      name: name,
    );

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('draft-store-test');
  });

  tearDown(() async {
    await tmp.delete(recursive: true);
  });

  String path(String name) => '${tmp.path}/$name';

  /// 图片根目录(overrideDirectory 注入;生产布局 drafts.json 同目录)。
  /// 局部作用域只能声明普通函数(getter 仅顶层/类合法);引用恒带括号。
  String imageRoot() => '${tmp.path}/draft-images';

  /// 会话 sid 的图片目录(sidKey = 净化前缀(保 A-Za-z0-9_-)+ FNV,
  /// 测试 sid 只含安全字符 → 前缀即原文,按 contains 定位)。
  /// 可空:目录不存在(null)= 「已删除」断言语义成立,helper 不抛。
  Directory? sessionDir(String sid) {
    for (final entity in Directory(imageRoot()).listSync()) {
      if (entity is Directory && entity.path.contains(sid)) return entity;
    }
    return null;
  }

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

  group('图片草稿(带图草稿恢复失败修复)', () {
    test('写图落盘 + readImages 回路(元数据与字节一致)', () async {
      final store = DraftStore(
        overridePath: path('img-a.json'),
        overrideDirectory: tmp.path,
        debounce: const Duration(seconds: 30),
      );
      final a = _img(name: 'a.png');
      final b = _img(
        mediaType: 'image/jpeg',
        bytes: _jpgBytes,
        width: 10,
        height: 20,
        name: 'b.jpg',
      );
      store.writeImages('s1', [a, b]);
      await store.imageIoIdleForTest;

      // 字节在盘:0.png / 1.jpg(按 mediaType 定扩展名)。
      final dir = sessionDir('s1')!;
      expect(File('${dir.path}/0.png').readAsBytesSync(), a.bytes);
      expect(File('${dir.path}/1.jpg').readAsBytesSync(), b.bytes);

      final restored = await store.readImages('s1');
      expect(restored, hasLength(2));
      expect(restored[0].bytes, a.bytes);
      expect(restored[0].mediaType, 'image/png');
      expect(restored[0].width, 320);
      expect(restored[0].height, 240);
      expect(restored[0].name, 'a.png');
      expect(restored[1].mediaType, 'image/jpeg');
      expect(restored[1].name, 'b.jpg');
      expect(store.contains('s1'), isTrue); // 仅图无文本也算条目
    });

    test('manifest 随防抖落盘;新实例 load 后 readImages 重组', () async {
      final file = path('img-b.json');
      final store = DraftStore(
        overridePath: file,
        overrideDirectory: tmp.path,
        debounce: const Duration(milliseconds: 5),
      );
      final img = _img(name: 'shot.png');
      store.writeImages('s-1', [img]);
      store.write('s-1', '配文');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      final decoded =
          jsonDecode(File(file).readAsStringSync()) as Map<String, dynamic>;
      expect(decoded['version'], 2);
      expect((decoded['imageDrafts'] as Map).keys, ['s-1']);

      final restored = DraftStore(
        overridePath: file,
        overrideDirectory: tmp.path,
      );
      await restored.load();
      expect(restored.read('s-1'), '配文');
      final images = await restored.readImages('s-1');
      expect(images, hasLength(1));
      expect(images.single.bytes, img.bytes);
      expect(images.single.name, 'shot.png');
    });

    test('发送清空:writeImages 空 → 文件删除、readImages 空、文本保留', () async {
      final store = DraftStore(
        overridePath: path('img-c.json'),
        overrideDirectory: tmp.path,
        debounce: const Duration(seconds: 30),
      );
      store.write('s1', '文本还在');
      store.writeImages('s1', [_img()]);
      await store.imageIoIdleForTest;
      expect(sessionDir('s1')?.existsSync() ?? false, isTrue);

      store.writeImages('s1', const <PendingImage>[]);
      await store.imageIoIdleForTest;
      await store.lastPersistForTest;
      expect(sessionDir('s1')?.existsSync() ?? false, isFalse);
      expect(await store.readImages('s1'), isEmpty);
      expect(store.read('s1'), '文本还在');
    });

    test('移除单张:重写后残留文件被清理(manifest 之外零残留)', () async {
      final store = DraftStore(
        overridePath: path('img-d.json'),
        overrideDirectory: tmp.path,
        debounce: const Duration(seconds: 30),
      );
      store.writeImages('s1', [_img(name: 'a'), _img(name: 'b')]);
      await store.imageIoIdleForTest;
      store.writeImages('s1', [_img(name: 'a')]); // 缩到 1 张
      await store.imageIoIdleForTest;

      final files = sessionDir('s1')!
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last)
          .toSet();
      expect(files, {'0.png'});
      expect(await store.readImages('s1'), hasLength(1));
    });

    test('v1 旧文件(无 imageDrafts 键)照常读文本', () async {
      final file = path('img-e.json');
      File(file).writeAsStringSync(
        jsonEncode({'version': 1, 'drafts': {'legacy': 'old draft'}}),
      );
      final store = DraftStore(
        overridePath: file,
        overrideDirectory: tmp.path,
      );
      await store.load();
      expect(store.read('legacy'), 'old draft');
      expect(await store.readImages('legacy'), isEmpty);
    });

    test('盘上文件缺失 → readImages 静默剔除,不炸整批', () async {
      final store = DraftStore(
        overridePath: path('img-f.json'),
        overrideDirectory: tmp.path,
        debounce: const Duration(seconds: 30),
      );
      store.writeImages('s1', [_img(name: 'keep'), _img(name: 'gone')]);
      await store.imageIoIdleForTest;
      // 模拟部分丢失:删第 0 个文件。
      final dir = sessionDir('s1')!;
      File('${dir.path}/0.png').deleteSync();

      final restored = await store.readImages('s1');
      expect(restored, hasLength(1));
      expect(restored.single.name, 'gone');
    });

    test('remove 清文本 + 图片目录;文本空写不清图片草稿', () async {
      final store = DraftStore(
        overridePath: path('img-g.json'),
        overrideDirectory: tmp.path,
        debounce: const Duration(seconds: 30),
      );
      store.writeImages('s1', [_img()]);
      await store.imageIoIdleForTest;

      // 发送只清文本(空串 write)时图片草稿必须存活。
      store.write('s1', 'temp');
      store.write('s1', '');
      expect(store.contains('s1'), isTrue);
      expect(await store.readImages('s1'), hasLength(1));

      store.remove('s1');
      await store.imageIoIdleForTest;
      await store.lastPersistForTest;
      expect(store.contains('s1'), isFalse);
      expect(sessionDir('s1')?.existsSync() ?? false, isFalse);

      final reloaded = DraftStore(
        overridePath: path('img-g.json'),
        overrideDirectory: tmp.path,
      );
      await reloaded.load();
      expect(reloaded.contains('s1'), isFalse);
    });

    test('超限裁剪:图片-only 条目同样占位、同样按 last-write 淘汰', () async {
      final store = DraftStore(
        overridePath: path('img-h.json'),
        overrideDirectory: tmp.path,
        maxEntries: 2,
        debounce: const Duration(seconds: 30),
      );
      store.writeImages('img-only', [_img()]);
      store.write('a', '1');
      store.write('b', '2'); // 超限 → 淘汰最旧 img-only
      await store.imageIoIdleForTest;

      expect(store.contains('img-only'), isFalse);
      expect(await store.readImages('img-only'), isEmpty);
      expect(sessionDir('img-only')?.existsSync() ?? false, isFalse);
      expect(store.read('a'), '1');
      expect(store.read('b'), '2');
    });

    test('装载后孤儿清扫:manifest 未引用的目录/文件被删', () async {
      final file = path('img-i.json');
      final seed = DraftStore(
        overridePath: file,
        overrideDirectory: tmp.path,
        debounce: const Duration(seconds: 30),
      );
      seed.writeImages('s1', [_img(name: 'referenced')]);
      await seed.imageIoIdleForTest;
      await seed.flushForTest();

      // 造孤儿:未引用的会话目录 + s1 目录内未引用文件。
      Directory('${imageRoot()}/garbage-ffffffff').createSync(recursive: true);
      File('${sessionDir('s1')!.path}/stale.jpg').writeAsBytesSync(_jpgBytes);

      final loaded = DraftStore(
        overridePath: file,
        overrideDirectory: tmp.path,
      );
      await loaded.load(); // load 内触发清扫
      await loaded.imageIoIdleForTest;
      expect(Directory('${imageRoot()}/garbage-ffffffff').existsSync(), isFalse);
      expect(File('${sessionDir('s1')!.path}/stale.jpg').existsSync(), isFalse);
      expect(File('${sessionDir('s1')!.path}/0.png').existsSync(), isTrue);
    });

    test('manifest 形状校验:非法条目丢弃,合法保留', () async {
      final file = path('img-j.json');
      // 合法条目须有对应盘上文件:先用 store 正常写入造盘,再手工改写
      // JSON 注入非法条目(不依赖 _fsKey 细节)。
      final seeder = DraftStore(
        overridePath: file,
        overrideDirectory: tmp.path,
        debounce: const Duration(seconds: 30),
      );
      seeder.writeImages('good', [_img()]);
      await seeder.imageIoIdleForTest;
      await seeder.flushForTest();

      final decoded = jsonDecode(File(file).readAsStringSync()) as Map<String, dynamic>;
      decoded['imageDrafts']['bad-shape'] = [
        {'file': '../escape.png', 'mediaType': 'image/png', 'width': 1, 'height': 1},
        {'file': 'a.png'},
        'not-a-map',
      ];
      File(file).writeAsStringSync(jsonEncode(decoded));

      final store = DraftStore(
        overridePath: file,
        overrideDirectory: tmp.path,
      );
      await store.load();
      expect(await store.readImages('bad-shape'), isEmpty);
      expect(await store.readImages('good'), hasLength(1));
    });
  });
}
