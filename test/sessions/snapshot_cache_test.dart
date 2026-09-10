// SnapshotCache 文件机制测试(持久化层;域层水合语义在
// session_store_hydrate_test.dart):
// - 脏信号 → 防抖落盘 → 往返一致(含选择 id)
// - 原子写(无 .tmp 残留)/损坏静默回退/超 TTL 不水合/多主机隔离
// - fsKey:特殊字符净化 + 同键稳定 + 异键不同文件
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/snapshot_cache.dart';
import 'package:singleman/sessions/workspace_store.dart';

Map<String, dynamic> _eventOf(int seq) => <String, dynamic>{
      'type': 'user/message',
      'seq': seq,
      'time': 1786723605000 + seq,
      'data': <String, dynamic>{'n': seq},
    };

/// 一段可水合的 sessions 截面(直接喂 store.hydrateFromCache)。
Map<String, dynamic> _sessionsSection(List<String> ids) =>
    <String, dynamic>{
      'summaries': [
        for (final id in ids)
          <String, dynamic>{
            'sessionId': id,
            'updatedAt': 1786723600000,
            'running': false,
            'blank': false,
            'cwd': '/tmp/$id',
          },
      ],
      'projectionValues': <String, dynamic>{},
      'projectionSeqs': <String, dynamic>{},
      'logs': <Map<String, dynamic>>[
        for (final id in ids)
          <String, dynamic>{
            'sessionId': id,
            'events': [_eventOf(1), _eventOf(2)],
            'cursor': 3,
            'hasOlder': false,
            'projectionWatermark': -1,
            'projections': <String, dynamic>{},
          },
      ],
    };

Map<String, dynamic> _workspacesSection() => <String, dynamic>{
      'workspaces': <Map<String, dynamic>>[
        <String, dynamic>{
          'workspaceId': 'ws-1',
          'path': '/tmp/a',
          'title': 'A',
          'sessionIds': <String>['s-1'],
          'createdAt': '2026-08-14T00:00:00Z',
          'updatedAt': '2026-08-14T00:00:00Z',
        },
      ],
      'archivedIds': <String>['s-archived'],
    };

/// 一代未启动的 store 三件套(controller 不 start → 永无网络数据,
/// 水合守卫恒不触发)。
class _PristineStores {
  _PristineStores()
      : controller = ConnectionController(
          baseUri: Uri.parse('http://127.0.0.1:9'),
        ),
        api = ApiClient(baseUri: Uri.parse('http://127.0.0.1:9')) {
    store = SessionStore(api: api, connection: controller);
    workspaces = WorkspaceStore(api: api, connection: controller);
  }
  final ConnectionController controller;
  final ApiClient api;
  late final SessionStore store;
  late final WorkspaceStore workspaces;

  Future<void> dispose() async {
    await store.dispose();
    await workspaces.dispose();
    await controller.dispose();
    api.dispose();
  }
}

void main() {
  late Directory tmpDir;
  late SnapshotCache cache;
  late _PristineStores gen;

  setUp(() async {
    tmpDir = await Directory.systemTemp.createTemp('snapshot-cache-test');
    cache = SnapshotCache(
      overrideDirectory: tmpDir.path,
      debounce: const Duration(milliseconds: 20),
    );
    gen = _PristineStores();
  });

  tearDown(() async {
    await cache.dispose();
    await gen.dispose();
    await tmpDir.delete(recursive: true);
  });

  test('fsKey:特殊字符净化 + 同键稳定 + 异键不同文件', () {
    final key1 = cache.fsKeyForTest('https://dsh.example.cn#MacStudio.p2p');
    expect(key1, isNot(contains('/')));
    expect(key1, isNot(contains('#')));
    expect(key1, isNot(contains(':')));
    expect(cache.fsKeyForTest('https://dsh.example.cn#MacStudio.p2p'), key1);
    expect(
      cache.fsKeyForTest('https://dsh.example.cn#Other.p2p'),
      isNot(key1),
    );
  });

  test('脏信号 → 防抖落盘 → 文件可读回(往返一致)', () async {
    await cache.bind(
      hostKey: 'host-A',
      sessions: gen.store,
      workspaces: gen.workspaces,
      selectionProvider: () => 'session-x',
    );
    // 触发脏信号:水合本身在订阅前不落盘,再注一次走 emit 路径。
    gen.store.hydrateFromCache(_sessionsSection(<String>['session-a']));
    gen.workspaces.hydrateFromCache(_workspacesSection());

    await cache.flushForTest();

    final file = await cache.fileForTest('host-A');
    expect(await file.exists(), isTrue);
    // 原子写:不留临时文件。
    expect(await File('${file.path}.tmp').exists(), isFalse);
    final decoded =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    expect(decoded['version'], 1);
    expect(decoded['selectedSessionId'], 'session-x');
    final sessions = decoded['sessions'] as Map<String, dynamic>;
    final summaries = sessions['summaries'] as List;
    expect(summaries.single['sessionId'], 'session-a');
    final logs = sessions['logs'] as List;
    expect(logs.single['sessionId'], 'session-a');
    expect((logs.single['events'] as List).length, 2);
    final ws = decoded['workspaces'] as Map<String, dynamic>;
    expect((ws['workspaces'] as List).single['workspaceId'], 'ws-1');
    expect(ws['archivedIds'], <String>['s-archived']);

    // 新一代(整代重装 → 全新 store)bind 同主机键 → 水合恢复 + 选择带回。
    final gen2 = _PristineStores();
    addTearDown(gen2.dispose);
    final restored = await cache.bind(
      hostKey: 'host-A',
      sessions: gen2.store,
      workspaces: gen2.workspaces,
    );
    expect(restored, 'session-x');
    expect(gen2.store.currentSummaries.single.sessionId, 'session-a');
    expect(gen2.store.logFor('session-a').events.length, 2);
    expect(gen2.store.logFor('session-a').cursor, 3);
    expect(gen2.workspaces.currentWorkspaces.single.workspaceId, 'ws-1');
    expect(gen2.workspaces.currentArchivedSessionIds, <String>['s-archived']);
  });

  test('多主机隔离:bind 到另一主机不水合,原文件不动', () async {
    await cache.bind(
      hostKey: 'host-A',
      sessions: gen.store,
      workspaces: gen.workspaces,
    );
    gen.store.hydrateFromCache(_sessionsSection(<String>['session-a']));
    await cache.flushForTest();
    final fileA = await cache.fileForTest('host-A');
    final before = await fileA.readAsString();

    final gen2 = _PristineStores();
    addTearDown(gen2.dispose);
    final restored = await cache.bind(
      hostKey: 'host-B',
      sessions: gen2.store,
      workspaces: gen2.workspaces,
    );
    expect(restored, isNull);
    expect(gen2.store.currentSummaries, isEmpty);
    expect(await fileA.readAsString(), before);
  });

  test('损坏文件 → 静默回退(不炸、不水合)', () async {
    final file = await cache.fileForTest('host-A');
    await file.writeAsString('{not json at all');
    final restored = await cache.bind(
      hostKey: 'host-A',
      sessions: gen.store,
      workspaces: gen.workspaces,
    );
    expect(restored, isNull);
    expect(gen.store.currentSummaries, isEmpty);
  });

  test('超 TTL → 不水合(当无缓存)', () async {
    await cache.bind(
      hostKey: 'host-A',
      sessions: gen.store,
      workspaces: gen.workspaces,
    );
    gen.store.hydrateFromCache(_sessionsSection(<String>['session-a']));
    await cache.flushForTest();
    final file = await cache.fileForTest('host-A');
    final decoded =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    decoded['savedAt'] = DateTime.now()
        .subtract(const Duration(days: 8))
        .millisecondsSinceEpoch;
    await file.writeAsString(jsonEncode(decoded));

    final gen2 = _PristineStores();
    addTearDown(gen2.dispose);
    final restored = await cache.bind(
      hostKey: 'host-A',
      sessions: gen2.store,
      workspaces: gen2.workspaces,
    );
    expect(restored, isNull);
    expect(gen2.store.currentSummaries, isEmpty);
  });
}
