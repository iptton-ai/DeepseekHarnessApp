import 'package:singleman/l10n/sections/workspace.dart';

// workspace 命名空间乌克兰语(uk)实现;相对时间用紧凑缩写,复数经本地 [_p]。

/// Українські форми числа: одна (1, 21…) / дві-чотири / п'ять і більше.
String _p(int n, String one, String few, String many) {
  final m10 = n % 10;
  final m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return few;
  return many;
}

class WorkspaceUk implements WorkspaceL10n {
  const WorkspaceUk();

  // ── 分组与排序 ──
  @override
  String get groupByWorkspace => 'За робочими областями';

  @override
  String get groupByFlat => 'Одним списком';

  @override
  String get orderByUpdated => 'За часом оновлення';

  @override
  String get orderByManual => 'Вручну';

  // ── 会话行 / 组头 ──
  @override
  String get newSession => 'Нова сесія';

  @override
  String get blankSessionTitle => 'Нова сесія';

  @override
  String get ungroupedTitle => 'Без групи';

  @override
  String sessionCountLabel(int count) =>
      '$count ${_p(count, 'сесія', 'сесії', 'сесій')}';

  @override
  String get newSessionInGroupTooltip => 'Нова сесія в цій групі';

  @override
  String get moreActionsTooltip => 'Інші дії';

  @override
  String get renameAction => 'Перейменувати';

  @override
  String get forkHere => 'Відгалузити тут';

  @override
  String get archiveAction => 'Архівувати';

  @override
  String get deleteAction => 'Видалити';

  @override
  String subagentsRunningTooltip(int count) => _p(
        count,
        'Працює $count субагент',
        'Працюють $count субагенти',
        'Працюють $count субагентів',
      );

  // ── 展开/收起 ──
  @override
  String get collapse => 'Згорнути';

  @override
  String expandRemaining(int count) => 'Показати ще: $count';

  // ── 弹层对话框 ──
  @override
  String get renameWorkspaceTitle => 'Перейменувати робочу область';

  @override
  String get renameSessionTitle => 'Перейменувати сесію';

  @override
  String get newTitleHint => 'Новий заголовок';

  @override
  String get okAction => 'ОК';

  @override
  String get cancelAction => 'Скасувати';

  @override
  String deleteWorkspaceTitle(String name) =>
      'Видалити робочу область «$name»?';

  @override
  String get deleteWorkspaceBody =>
      'Сесії цієї робочої області не видаляються — вони перемістяться до '
          '«Без групи».';

  // ── 加载与相对时间 ──
  @override
  String get loadingSessions => 'Завантаження сесій…';

  @override
  String get justNow => 'щойно';

  @override
  String minutesAgo(int minutes) => '$minutes хв';

  @override
  String hoursAgo(int hours) => '$hours год';

  @override
  String daysAgo(int days) => '$days дн';

  @override
  String monthsAgo(int months) => '$months міс';

  @override
  String yearsAgo(int years) => '$years р';

  // ── 任务队列弹层 ──
  @override
  String get jobsTitle => 'Фонові завдання';

  @override
  String jobsCount(int count) => 'Фонові завдання ($count)';

  @override
  String get noJobs => 'Немає фонових завдань';
  @override
  String get loadFailedSessions => 'Список сеансів тимчасово недоступний';

}
