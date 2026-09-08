import 'package:singleman/l10n/sections/workspace.dart';

// workspace 命名空间波兰语(pl)实现;相对时间用紧凑缩写,复数经本地 [_p]。

/// Polskie formy liczby: jeden (1) / dwa-cztery (2-4, bez 12-14) / pięć+.
String _p(int n, String one, String few, String many) {
  if (n == 1) return one;
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class WorkspacePl implements WorkspaceL10n {
  const WorkspacePl();

  // ── 分组与排序 ──
  @override
  String get groupByWorkspace => 'Według obszarów roboczych';

  @override
  String get groupByFlat => 'Jedna lista';

  @override
  String get orderByUpdated => 'Ostatnio aktualizowane';

  @override
  String get orderByManual => 'Ręcznie';

  // ── 会话行 / 组头 ──
  @override
  String get newSession => 'Nowa sesja';

  @override
  String get blankSessionTitle => 'Nowa sesja';

  @override
  String get ungroupedTitle => 'Bez grupy';

  @override
  String sessionCountLabel(int count) =>
      '$count ${_p(count, 'sesja', 'sesje', 'sesji')}';

  @override
  String get newSessionInGroupTooltip => 'Nowa sesja w tej grupie';

  @override
  String get moreActionsTooltip => 'Więcej działań';

  @override
  String get renameAction => 'Zmień nazwę';

  @override
  String get forkHere => 'Rozwidlij tutaj';

  @override
  String get archiveAction => 'Archiwizuj';

  @override
  String get deleteAction => 'Usuń';

  @override
  String subagentsRunningTooltip(int count) => _p(
        count,
        'Działa $count podagent',
        'Działają $count podagenci',
        'Działa $count podagentów',
      );

  // ── 展开/收起 ──
  @override
  String get collapse => 'Zwiń';

  @override
  String expandRemaining(int count) => 'Pokaż więcej: $count';

  // ── 弹层对话框 ──
  @override
  String get renameWorkspaceTitle => 'Zmień nazwę obszaru roboczego';

  @override
  String get renameSessionTitle => 'Zmień nazwę sesji';

  @override
  String get newTitleHint => 'Nowy tytuł';

  @override
  String get okAction => 'OK';

  @override
  String get cancelAction => 'Anuluj';

  @override
  String deleteWorkspaceTitle(String name) =>
      'Usunąć obszar roboczy „$name”?';

  @override
  String get deleteWorkspaceBody =>
      'Sesje w tym obszarze roboczym nie są usuwane — przeniosą się do '
          '„Bez grupy”.';

  // ── 加载与相对时间 ──
  @override
  String get loadingSessions => 'Wczytywanie sesji…';

  @override
  String get justNow => 'przed chwilą';

  @override
  String minutesAgo(int minutes) => '$minutes min';

  @override
  String hoursAgo(int hours) => '$hours godz';

  @override
  String daysAgo(int days) => '$days dni';

  @override
  String monthsAgo(int months) => '$months mies';

  @override
  String yearsAgo(int years) => '$years lat';

  // ── 任务队列弹层 ──
  @override
  String get jobsTitle => 'Zadania w tle';

  @override
  String jobsCount(int count) => 'Zadania w tle ($count)';

  @override
  String get noJobs => 'Brak zadań w tle';
  @override
  String get loadFailedSessions => 'Lista sesji jest chwilowo niedostępna';

}
