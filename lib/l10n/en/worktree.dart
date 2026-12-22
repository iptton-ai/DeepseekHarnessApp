import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 en 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeEn implements WorktreeL10n {
  const WorktreeEn();

  @override
  String get title => 'Worktree';

  @override
  String get kindWorktree => 'Worktree';

  @override
  String get kindProject => 'Project directory';

  @override
  String get sectionCheckouts => 'Created worktrees';

  @override
  String get currentBadge => 'Current';

  @override
  String get inheritedBadge => 'Inherited';

  @override
  String get emptyCheckouts => 'This session has not created any worktree yet.';

  @override
  String get note =>
      'Worktrees are created by the agent through the Git worktree plugin; leaving a worktree keeps its files and branch.';

  @override
  String get copyPathTooltip => 'Copy path';

  @override
  String get inWorktreeTooltip => 'In its own worktree';

  @override
  String get noDirectory => 'No working directory recorded';

  @override
  String kindWorktreeFrom(String base) => 'Worktree · from $base';

  @override
  String branchLine(String branch) => 'Branch $branch';

  @override
  String baseCommitLine(String commit) => 'Base commit $commit';

  @override
  String repositoryLine(String root) => 'Repository $root';
}
