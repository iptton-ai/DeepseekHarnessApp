// SessionStore/WorkspaceStore 快照水合与序列化测试(域层能力;
// 持久化机制在 snapshot_cache_test.dart):
// - 水合先于网络 → 缓存可见;ready 后权威替换(缓存独有行消失)
// - 网络先到 → 水合整体 no-op(缓存永不覆盖网络)
// - 水合日志与网络 follow 快照 seq 去重合流
// - 序列化裁剪:日志 LRU 条数上限/每日志事件尾巴上限
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/workspace_store.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

import '../helpers/fake_dsh_host.dart';

Map<String, dynamic> _eventOf(int seq) => <String, dynamic>{
      'type': 'user/message',
      'seq': seq,
      'time': 1786723605000 + seq,
      'data': <String, dynamic>{'n': seq},
    };

Map<String, dynamic> _summaryOf(String id) => <String, dynamic>{
      'sessionId': id,
      'updatedAt': 1786723600000,
      'running': false,
      'blank': false,
      'cwd': '/tmp/$id',
    };

/// 一段可水合的 sessions 截面(直接喂 store.hydrateFromCache)。
Map<String, dynamic> sessionsSectionOf(List<String> ids) =>
    <String, dynamic>{
      'summaries': [for (final id in ids) _summaryOf(id)],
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

void main() {
  group('序列化裁剪(store 级)', () {
    late ConnectionController controller;
    late ApiClient api;
    late SessionStore store;

    setUp(() {
      controller = ConnectionController(
        baseUri: Uri.parse('http://127.0.0.1:9'), // 永不启动 → 无网络数据
      );
      api = ApiClient(baseUri: Uri.parse('http://127.0.0.1:9'));
      store = SessionStore(api: api, connection: controller);
    });

    tearDown(() async {
      await store.dispose();
      await controller.dispose();
      api.dispose();
    });

    test('每日志只保尾部 N 条事件', () {
      final events = <SessionEvent>[
        for (var i = 1; i <= 250; i++) SessionEvent.fromJson(_eventOf(i)),
      ];
      store.logFor('s').appendAll(events);
      final section = store.snapshotForCache();
      final logs = section['logs'] as List;
      final serialized = (logs.single['events'] as List)
          .map((e) => SessionEvent.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(serialized.length, SessionStore.kCacheMaxEventsPerLog);
      expect(serialized.first.seq, 51); // 尾巴:51..250
      expect(serialized.last.seq, 250);
    });

    test('日志 LRU:最近触碰的 N 个会话保留', () {
      for (var i = 0; i < 10; i++) {
        final log = store.logFor('s$i');
        log.appendAll([SessionEvent.fromJson(_eventOf(1))]);
        // 逐个推迟触碰时间,保证 LRU 序确定(s0 最旧,s9 最新)。
        log.lastTouchMs = 1000 + i;
      }
      final section = store.snapshotForCache();
      final logs = (section['logs'] as List)
          .map((e) => e['sessionId'] as String)
          .toList();
      expect(logs.length, SessionStore.kCacheMaxLogs);
      expect(logs.first, 's9');
      expect(logs.last, 's2');
      expect(logs, isNot(contains('s0')));
      expect(logs, isNot(contains('s1')));
    });
  });

  group('水合 vs 网络(假主机)', () {
    late FakeDshHost host;
    late ConnectionController controller;
    late ApiClient api;
    late SessionStore store;
    late WorkspaceStore workspaces;

    setUp(() async {
      host = await FakeDshHost.start();
      host.summaries.add(<String, dynamic>{
        'sessionId': 'session-net',
        'updatedAt': 1786723600000,
        'running': false,
        'blank': false,
        'cwd': '/tmp/net',
      });
      host.sessions['session-net'] = <Map<String, dynamic>>[
        _eventOf(1),
        _eventOf(2),
      ];
      controller = ConnectionController(
        baseUri: host.baseUri,
        initialBackoff: const Duration(milliseconds: 30),
        maxBackoff: const Duration(milliseconds: 150),
        probeTimeout: const Duration(milliseconds: 400),
      );
      api = ApiClient(baseUri: host.baseUri);
      store = SessionStore(api: api, connection: controller);
      workspaces = WorkspaceStore(api: api, connection: controller);
    });

    tearDown(() async {
      await store.dispose();
      await workspaces.dispose();
      await controller.dispose();
      api.dispose();
      await host.stop();
    });

    test('水合先于网络 → 缓存可见;ready 后权威替换(缓存独有行消失)',
        () async {
      // 冷启动窗口:连接未起,缓存先落地。
      expect(
        store.hydrateFromCache(sessionsSectionOf(<String>['session-cached'])),
        isTrue,
      );
      expect(store.currentSummaries.single.sessionId, 'session-cached');

      // 网络接管:代际 ready 全量对账。
      controller.start();
      store.start();
      await store.summaries.first.timeout(const Duration(seconds: 3));
      expect(store.listCalls, 1);
      final ids = store.currentSummaries.map((s) => s.sessionId).toList();
      expect(ids, contains('session-net'));
      expect(ids, isNot(contains('session-cached')));
    });

    test('网络先到 → 水合整体 no-op(缓存永不覆盖网络)', () async {
      controller.start();
      store.start();
      await store.summaries.first.timeout(const Duration(seconds: 3));
      expect(store.listCalls, 1);

      expect(
        store.hydrateFromCache(sessionsSectionOf(<String>['session-cached'])),
        isFalse,
      );
      expect(
        store.currentSummaries.map((s) => s.sessionId),
        isNot(contains('session-cached')),
      );
    });

    test('水合日志与网络 follow 快照 seq 去重合流(无重复)', () async {
      // 缓存里已有 session-net 的事件 1..2(与宿主一致)。
      expect(
        store.hydrateFromCache(sessionsSectionOf(<String>['session-net'])),
        isTrue,
      );
      controller.start();
      store.start();
      await store.loadHistory('session-net').timeout(const Duration(seconds: 3));
      final events = store.logFor('session-net').events;
      expect(events.length, 2, reason: '重叠窗口必须去重,不得重复条目');
      expect(events.map((e) => e.seq), [1, 2]);
    });

    test('WorkspaceStore 水合:baseline 先到则 no-op', () async {
      final section = <String, dynamic>{
        'workspaces': <Map<String, dynamic>>[
          <String, dynamic>{
            'workspaceId': 'ws-cached',
            'path': '/tmp/cached',
            'title': 'Cached',
            'sessionIds': <String>[],
            'createdAt': '2026-08-14T00:00:00Z',
            'updatedAt': '2026-08-14T00:00:00Z',
          },
        ],
        'archivedIds': <String>[],
      };
      expect(workspaces.hydrateFromCache(section), isTrue);
      expect(workspaces.currentWorkspaces.single.workspaceId, 'ws-cached');

      // 网络 baseline 到达 → 整表替换(缓存行让位)。
      workspaces.start();
      controller.start();
      await workspaces.workspaces.first.timeout(const Duration(seconds: 3));
      expect(
        workspaces.currentWorkspaces.map((w) => w.workspaceId),
        isNot(contains('ws-cached')),
      );
      // 再水合(模拟迟到缓存)→ no-op。
      expect(workspaces.hydrateFromCache(section), isFalse);
    });
  });
}
