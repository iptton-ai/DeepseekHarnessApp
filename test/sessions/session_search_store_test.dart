// SessionSearchStore 状态机验收:
// - 防抖:快速连续输入只发最后一次(web SEARCH_DEBOUNCE_MS=250 同款);
// - 代际守卫:query 已变的旧回包被丢弃;
// - 空 query → 清态 idle;
// - 失败 → error 且 items 空(本地合并不受影响);
// - 成功 → ready + items + hasMore。
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/session_search_store.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

void main() {
  test('防抖:快连续输入只发最后一次', () async {
    final calls = <String>[];
    final store = SessionSearchStore(
      search: (q) async {
        calls.add(q);
        return SessionSearchValue(items: const [], hasMore: false);
      },
    );
    addTearDown(store.dispose);
    store.search('a');
    store.search('ab');
    store.search('abc');
    await pumpEventQueue();
    expect(calls, isEmpty); // 防抖窗口内不发。
    await Future<void>.delayed(kSessionSearchDebounce * 2);
    expect(calls, ['abc']);
  });

  test('代际守卫:query 已变时旧回包丢弃', () async {
    final first = Completer<SessionSearchValue>();
    final second = Completer<SessionSearchValue>();
    var call = 0;
    final store = SessionSearchStore(
      search: (q) => ++call == 1 ? first.future : second.future,
    );
    addTearDown(store.dispose);
    store.search('old');
    await Future<void>.delayed(kSessionSearchDebounce * 2); // old 已发出在飞。
    store.search('new'); // 旧请求在飞时输入变化。
    await Future<void>.delayed(kSessionSearchDebounce * 2); // new 已发出在飞。
    // 旧回包到达:query 已是 new,必须丢弃。
    first.complete(
      SessionSearchValue(
        items: [const SessionSearchItem(sessionId: 'stale', snippet: 'x')],
        hasMore: false,
      ),
    );
    await pumpEventQueue();
    expect(store.state.value.status, SessionSearchStatus.loading);
    expect(store.state.value.items, isEmpty);
    second.complete(
      SessionSearchValue(
        items: [const SessionSearchItem(sessionId: 'fresh', snippet: 'y')],
        hasMore: false,
      ),
    );
    await pumpEventQueue();
    expect(store.state.value.status, SessionSearchStatus.ready);
    expect(
      store.state.value.items.map((i) => i.sessionId).toList(),
      ['fresh'],
    );
  });

  test('空 query 清态回 idle', () async {
    final store = SessionSearchStore(
      search: (q) async =>
          SessionSearchValue(items: const [], hasMore: false),
    );
    addTearDown(store.dispose);
    store.search('abc');
    await Future<void>.delayed(kSessionSearchDebounce * 2);
    await pumpEventQueue();
    expect(store.state.value.status, SessionSearchStatus.ready);
    store.search('   ');
    await pumpEventQueue();
    expect(store.state.value.status, SessionSearchStatus.idle);
    expect(store.state.value.query, '');
  });

  test('失败 → error 且 items 空', () async {
    final store = SessionSearchStore(
      search: (q) async => throw Exception('boom'),
    );
    addTearDown(store.dispose);
    store.search('x');
    await Future<void>.delayed(kSessionSearchDebounce);
    await pumpEventQueue();
    expect(store.state.value.status, SessionSearchStatus.error);
    expect(store.state.value.items, isEmpty);
  });

  test('成功 → ready + items + hasMore', () async {
    final store = SessionSearchStore(
      search: (q) async => SessionSearchValue(
        items: [
          const SessionSearchItem(sessionId: 's1', snippet: '命中片段'),
          const SessionSearchItem(sessionId: 's2', snippet: '另一段'),
        ],
        hasMore: true,
      ),
    );
    addTearDown(store.dispose);
    store.search('命中');
    await Future<void>.delayed(kSessionSearchDebounce);
    await pumpEventQueue();
    final s = store.state.value;
    expect(s.status, SessionSearchStatus.ready);
    expect(s.query, '命中');
    expect(s.items.length, 2);
    expect(s.hasMore, isTrue);
  });

  test('错误态 retry():立即重发当前 query(不走防抖),成功回 ready', () async {
    var fail = true;
    final calls = <String>[];
    final store = SessionSearchStore(
      search: (q) async {
        calls.add(q);
        if (fail) throw StateError('network down');
        return SessionSearchValue(
          items: const [SessionSearchItem(sessionId: 'hit', snippet: 's')],
          hasMore: false,
        );
      },
    );
    addTearDown(store.dispose);
    store.search('kw');
    await Future<void>.delayed(kSessionSearchDebounce * 2);
    expect(store.state.value.status, SessionSearchStatus.error);

    fail = false;
    store.retry(); // 状态行点按重试:立即生效,无 250ms 防抖。
    await pumpEventQueue();
    expect(store.state.value.status, SessionSearchStatus.ready);
    expect(store.state.value.items.single.sessionId, 'hit');
    expect(calls, ['kw', 'kw']);
  });

  test('retry() 在非 error 态为 no-op', () async {
    final calls = <String>[];
    final store = SessionSearchStore(
      search: (q) async {
        calls.add(q);
        return SessionSearchValue(items: const [], hasMore: false);
      },
    );
    addTearDown(store.dispose);
    store.retry(); // idle 态
    store.search('kw');
    await Future<void>.delayed(kSessionSearchDebounce * 2);
    store.retry(); // ready 态
    await pumpEventQueue();
    expect(calls, ['kw']);
  });
}
