import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 sv 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeSv implements WorktreeL10n {
  const WorktreeSv();

  @override
  String get title => 'Worktree';

  @override
  String get kindWorktree => 'Worktree';

  @override
  String get kindProject => 'Projektkatalog';

  @override
  String get sectionCheckouts => 'Skapade worktrees';

  @override
  String get currentBadge => 'Aktuellt';

  @override
  String get inheritedBadge => 'Ärvd';

  @override
  String get emptyCheckouts =>
      'Denna session har inte skapat några worktrees ännu.';

  @override
  String get note =>
      'Worktrees skapas av agenten via Git-worktree-insticksmodulen; när du lämnar en worktree behålls dess filer och gren.';

  @override
  String get copyPathTooltip => 'Kopiera sökväg';

  @override
  String get inWorktreeTooltip => 'I egen worktree';

  @override
  String get noDirectory => 'Ingen arbetskatalog registrerad';

  @override
  String kindWorktreeFrom(String base) => 'Worktree · från $base';

  @override
  String branchLine(String branch) => 'Gren $branch';

  @override
  String baseCommitLine(String commit) => 'Bascommit $commit';

  @override
  String repositoryLine(String root) => 'Repository $root';
}
