// SessionSearchStore — 侧栏「远端会话内容搜索」域状态(web 侧栏搜索的
// session.search 部分对齐:packages/client WorkspaceBrowser SearchResults)。
//
// 纪律:
// - 纯 Dart 状态机:执行搜索的函数由构造注入(生产 = SessionStore
//   .sessionSearch,测试 = fake),不依赖 Flutter UI;
// - 250ms 防抖(SEARCH_DEBOUNCE_MS 同款):输入快速变化只发最后一次;
// - 代际守卫:请求回来时 query 已变 → 丢弃旧结果;
// - 失败 → status=error 且 items 为空(本地标题匹配合并仍在,由 UI 层
//   负责;web「搜索不可用」同语义)。
import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:singleman/wire/generated/wire_generated.dart';

/// web SEARCH_DEBOUNCE_MS。
const Duration kSessionSearchDebounce = Duration(milliseconds: 250);

enum SessionSearchStatus { idle, loading, ready, error }

class SessionSearchState {
  const SessionSearchState({
    this.status = SessionSearchStatus.idle,
    this.query = '',
    this.items = const <SessionSearchItem>[],
    this.hasMore = false,
  });

  final SessionSearchStatus status;
  final String query;
  final List<SessionSearchItem> items;
  final bool hasMore;
}

class SessionSearchStore {
  SessionSearchStore({
    required Future<SessionSearchValue> Function(String query) search,
    this.debounce = kSessionSearchDebounce,
  }) : _search = search;

  final Future<SessionSearchValue> Function(String query) _search;
  final Duration debounce;

  final ValueNotifier<SessionSearchState> _notifier =
      ValueNotifier<SessionSearchState>(const SessionSearchState());

  /// 代际序号:每次发起新请求自增,回包代际不匹配即丢弃。
  int _generation = 0;
  Timer? _timer;

  ValueListenable<SessionSearchState> get state => _notifier;

  /// 输入变化入口(web onChange → 防抖 → session.search 同构)。
  void search(String query) {
    final q = query.trim();
    _timer?.cancel();
    _timer = null;
    if (q.isEmpty) {
      // 清空 → 回 idle(丢弃在飞请求的回包)。
      _generation++;
      _setState(const SessionSearchState());
      return;
    }
    _setState(
      SessionSearchState(status: SessionSearchStatus.loading, query: q),
    );
    _timer = Timer(debounce, () => _fire(q));
  }

  Future<void> _fire(String q) async {
    final gen = ++_generation;
    try {
      final value = await _search(q);
      if (gen != _generation) return; // query 已变,旧结果作废。
      _setState(
        SessionSearchState(
          status: SessionSearchStatus.ready,
          query: q,
          items: value.items,
          hasMore: value.hasMore,
        ),
      );
    } on Object {
      if (gen != _generation) return;
      // 失败:仅标记 error,items 空 —— 本地标题匹配合并不受影响。
      _setState(
        SessionSearchState(status: SessionSearchStatus.error, query: q),
      );
    }
  }

  /// 错误态手动重试(状态行点按):按当前 query 立即重发,不走防抖。
  /// 非 error 态或空 query 为 no-op。
  void retry() {
    final s = _notifier.value;
    if (s.status != SessionSearchStatus.error || s.query.isEmpty) return;
    _timer?.cancel();
    _fire(s.query);
  }

  void _setState(SessionSearchState s) {
    _notifier.value = s;
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _generation++;
    _notifier.dispose();
  }
}
