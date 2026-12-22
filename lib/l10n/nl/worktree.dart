import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 nl 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeNl implements WorktreeL10n {
  const WorktreeNl();

  @override
  String get title => 'Worktree';

  @override
  String get kindWorktree => 'Worktree';

  @override
  String get kindProject => 'Projectmap';

  @override
  String get sectionCheckouts => 'Gemaakte worktrees';

  @override
  String get currentBadge => 'Huidig';

  @override
  String get inheritedBadge => 'Geërfd';

  @override
  String get emptyCheckouts =>
      'Deze sessie heeft nog geen worktree aangemaakt.';

  @override
  String get note =>
      'Worktrees worden door de agent aangemaakt via de Git-worktree-plug-in; als je een worktree verlaat, blijven de bestanden en de branch behouden.';

  @override
  String get copyPathTooltip => 'Pad kopiëren';

  @override
  String get inWorktreeTooltip => 'In eigen worktree';

  @override
  String get noDirectory => 'Geen werkmap geregistreerd';

  @override
  String kindWorktreeFrom(String base) => 'Worktree · vanaf $base';

  @override
  String branchLine(String branch) => 'Branch $branch';

  @override
  String baseCommitLine(String commit) => 'Basiscommit $commit';

  @override
  String repositoryLine(String root) => 'Repository $root';
}
