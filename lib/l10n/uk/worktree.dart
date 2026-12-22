import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 uk 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeUk implements WorktreeL10n {
  const WorktreeUk();

  @override
  String get title => 'Робоче дерево';

  @override
  String get kindWorktree => 'Робоче дерево';

  @override
  String get kindProject => 'Каталог проєкту';

  @override
  String get sectionCheckouts => 'Створені робочі дерева';

  @override
  String get currentBadge => 'Поточне';

  @override
  String get inheritedBadge => 'Успадковано';

  @override
  String get emptyCheckouts => 'Цей сеанс ще не створював робочих дерев.';

  @override
  String get note =>
      'Робочі дерева створює агент через плагін Git worktree; після виходу з робочого дерева його файли та гілка зберігаються.';

  @override
  String get copyPathTooltip => 'Копіювати шлях';

  @override
  String get inWorktreeTooltip => 'У власному робочому дереві';

  @override
  String get noDirectory => 'Робочий каталог не зафіксовано';

  @override
  String kindWorktreeFrom(String base) => 'Робоче дерево · від $base';

  @override
  String branchLine(String branch) => 'Гілка $branch';

  @override
  String baseCommitLine(String commit) => 'Базовий коміт $commit';

  @override
  String repositoryLine(String root) => 'Репозиторій $root';
}
