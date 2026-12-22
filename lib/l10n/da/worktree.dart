import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 da 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeDa implements WorktreeL10n {
  const WorktreeDa();

  @override
  String get title => 'Worktree';

  @override
  String get kindWorktree => 'Worktree';

  @override
  String get kindProject => 'Projektmappe';

  @override
  String get sectionCheckouts => 'Oprettede worktrees';

  @override
  String get currentBadge => 'Aktuelt';

  @override
  String get inheritedBadge => 'Arvet';

  @override
  String get emptyCheckouts =>
      'Denne session har endnu ikke oprettet nogen worktree.';

  @override
  String get note =>
      'Worktrees oprettes af agenten via Git worktree-plugin\'et; når du forlader en worktree, bevares dens filer og branch.';

  @override
  String get copyPathTooltip => 'Kopiér sti';

  @override
  String get inWorktreeTooltip => 'I egen worktree';

  @override
  String get noDirectory => 'Intet arbejdskatalog registreret';

  @override
  String kindWorktreeFrom(String base) => 'Worktree · fra $base';

  @override
  String branchLine(String branch) => 'Branch $branch';

  @override
  String baseCommitLine(String commit) => 'Basiscommit $commit';

  @override
  String repositoryLine(String root) => 'Repository $root';
}
