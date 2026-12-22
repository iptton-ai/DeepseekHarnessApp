import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 ru 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeRu implements WorktreeL10n {
  const WorktreeRu();

  @override
  String get title => 'Рабочее дерево';

  @override
  String get kindWorktree => 'Рабочее дерево';

  @override
  String get kindProject => 'Каталог проекта';

  @override
  String get sectionCheckouts => 'Созданные рабочие деревья';

  @override
  String get currentBadge => 'Текущее';

  @override
  String get inheritedBadge => 'Унаследовано';

  @override
  String get emptyCheckouts => 'Этот сеанс ещё не создавал рабочих деревьев.';

  @override
  String get note =>
      'Рабочие деревья создаёт агент через плагин Git worktree; при выходе из рабочего дерева его файлы и ветка сохраняются.';

  @override
  String get copyPathTooltip => 'Копировать путь';

  @override
  String get inWorktreeTooltip => 'В собственном рабочем дереве';

  @override
  String get noDirectory => 'Рабочий каталог не записан';

  @override
  String kindWorktreeFrom(String base) => 'Рабочее дерево · от $base';

  @override
  String branchLine(String branch) => 'Ветка $branch';

  @override
  String baseCommitLine(String commit) => 'Базовый коммит $commit';

  @override
  String repositoryLine(String root) => 'Репозиторий $root';
}
