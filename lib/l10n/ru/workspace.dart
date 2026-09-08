import 'package:singleman/l10n/sections/workspace.dart';

// workspace 命名空间俄语(ru)实现;相对时间用紧凑缩写,复数经本地 [_p]。

/// Русские формы числа: одна (1, 21…) / две-четыре / пять+.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class WorkspaceRu implements WorkspaceL10n {
  const WorkspaceRu();

  // ── 分组与排序 ──
  @override
  String get groupByWorkspace => 'По рабочим областям';

  @override
  String get groupByFlat => 'Одним списком';

  @override
  String get orderByUpdated => 'По времени обновления';

  @override
  String get orderByManual => 'Вручную';

  // ── 会话行 / 组头 ──
  @override
  String get newSession => 'Новая сессия';

  @override
  String get blankSessionTitle => 'Новая сессия';

  @override
  String get ungroupedTitle => 'Без группы';

  @override
  String sessionCountLabel(int count) =>
      '$count ${_p(count, 'сессия', 'сессии', 'сессий')}';

  @override
  String get newSessionInGroupTooltip => 'Новая сессия в этой группе';

  @override
  String get moreActionsTooltip => 'Другие действия';

  @override
  String get renameAction => 'Переименовать';

  @override
  String get forkHere => 'Ответвить здесь';

  @override
  String get archiveAction => 'Архивировать';

  @override
  String get deleteAction => 'Удалить';

  @override
  String subagentsRunningTooltip(int count) => _p(
        count,
        'Работает $count субагент',
        'Работают $count субагента',
        'Работают $count субагентов',
      );

  // ── 展开/收起 ──
  @override
  String get collapse => 'Свернуть';

  @override
  String expandRemaining(int count) => 'Показать ещё: $count';

  // ── 弹层对话框 ──
  @override
  String get renameWorkspaceTitle => 'Переименовать рабочую область';

  @override
  String get renameSessionTitle => 'Переименовать сессию';

  @override
  String get newTitleHint => 'Новый заголовок';

  @override
  String get okAction => 'ОК';

  @override
  String get cancelAction => 'Отмена';

  @override
  String deleteWorkspaceTitle(String name) =>
      'Удалить рабочую область «$name»?';

  @override
  String get deleteWorkspaceBody =>
      'Сессии этой рабочей области не удаляются — они переместятся в «Без группы».';

  // ── 加载与相对时间 ──
  @override
  String get loadingSessions => 'Загрузка сессий…';

  @override
  String get justNow => 'только что';

  @override
  String minutesAgo(int minutes) => '$minutes мин';

  @override
  String hoursAgo(int hours) => '$hours ч';

  @override
  String daysAgo(int days) => '$days дн';

  @override
  String monthsAgo(int months) => '$months мес';

  @override
  String yearsAgo(int years) => '$years г';

  // ── 任务队列弹层 ──
  @override
  String get jobsTitle => 'Фоновые задачи';

  @override
  String jobsCount(int count) => 'Фоновые задачи ($count)';

  @override
  String get noJobs => 'Нет фоновых задач';
  @override
  String get loadFailedSessions => 'Список сеансов временно недоступен';

}
