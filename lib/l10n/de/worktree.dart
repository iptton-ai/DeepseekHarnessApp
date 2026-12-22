import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 de 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeDe implements WorktreeL10n {
  const WorktreeDe();

  @override
  String get title => 'Worktree';

  @override
  String get kindWorktree => 'Worktree';

  @override
  String get kindProject => 'Projektverzeichnis';

  @override
  String get sectionCheckouts => 'Erstellte Worktrees';

  @override
  String get currentBadge => 'Aktuell';

  @override
  String get inheritedBadge => 'Geerbt';

  @override
  String get emptyCheckouts =>
      'Diese Sitzung hat noch keinen Worktree erstellt.';

  @override
  String get note =>
      'Worktrees werden vom Agenten über das Git-Worktree-Plugin erstellt; beim Verlassen eines Worktrees bleiben dessen Dateien und Branch erhalten.';

  @override
  String get copyPathTooltip => 'Pfad kopieren';

  @override
  String get inWorktreeTooltip => 'Im eigenen Worktree';

  @override
  String get noDirectory => 'Kein Arbeitsverzeichnis aufgezeichnet';

  @override
  String kindWorktreeFrom(String base) => 'Worktree · von $base';

  @override
  String branchLine(String branch) => 'Branch $branch';

  @override
  String baseCommitLine(String commit) => 'Basis-Commit $commit';

  @override
  String repositoryLine(String root) => 'Repository $root';
}
