// blank 会话复用判定单测(reusableBlankId,web connectWorkspace 四条件):
// blank / cwd===workspace.path / sessionIds 包含 / 未归档;workspace null → null。
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

SessionSummary _s(
  String id, {
  bool blank = false,
  String? cwd,
}) => SessionSummary(
      sessionId: id,
      updatedAt: 1786723600000,
      running: false,
      blank: blank,
      cwd: cwd,
    );

WorkspaceView _ws(
  String path, {
  List<String> sessionIds = const [],
}) => WorkspaceView(
      workspaceId: 'w-' + path,
      path: path,
      title: path,
      sessionIds: sessionIds,
      createdAt: '2026-08-19T00:00:00Z',
      updatedAt: '2026-08-19T00:00:00Z',
    );

void main() {
  test('四条件全中 → 返回该 id', () {
    final ws = _ws('/repo', sessionIds: ['a', 'b']);
    final id = reusableBlankId(
      sessions: [_s('a'), _s('b', blank: true, cwd: '/repo')],
      workspace: ws,
      archivedIds: const {},
    );
    expect(id, 'b');
  });

  test('cwd 不匹配 / 非 blank / 不在 sessionIds / 已归档 → 均不命中', () {
    final ws = _ws('/repo', sessionIds: ['ok', 'in-ws']);
    final sessions = [
      _s('ok', blank: true, cwd: '/repo'), // 命中基准
      _s('cwd-miss', blank: true, cwd: '/other'),
      _s('not-blank', blank: false, cwd: '/repo'),
      _s('not-in-ws', blank: true, cwd: '/repo'),
    ];
    // 归档命中基准那个。
    expect(
      reusableBlankId(
        sessions: sessions,
        workspace: ws,
        archivedIds: {'ok'},
      ),
      isNull,
    );
    // cwd 不匹配 → 不命中。
    expect(
      reusableBlankId(
        sessions: [_s('cwd-miss', blank: true, cwd: '/other')],
        workspace: ws,
        archivedIds: const {},
      ),
      isNull,
    );
    // 非 blank → 不命中。
    expect(
      reusableBlankId(
        sessions: [_s('not-blank', blank: false, cwd: '/repo')],
        workspace: ws,
        archivedIds: const {},
      ),
      isNull,
    );
    // 不在 workspace.sessionIds → 不命中。
    expect(
      reusableBlankId(
        sessions: [_s('not-in-ws', blank: true, cwd: '/repo')],
        workspace: ws,
        archivedIds: const {},
      ),
      isNull,
    );
  });

  test('多命中返回第一个;workspace null → null', () {
    final ws = _ws('/repo', sessionIds: ['x', 'y']);
    expect(
      reusableBlankId(
        sessions: [
          _s('x', blank: true, cwd: '/repo'),
          _s('y', blank: true, cwd: '/repo'),
        ],
        workspace: ws,
        archivedIds: const {},
      ),
      'x',
    );
    expect(
      reusableBlankId(
        sessions: [_s('x', blank: true, cwd: '/repo')],
        workspace: null,
        archivedIds: const {},
      ),
      isNull,
    );
  });
}
