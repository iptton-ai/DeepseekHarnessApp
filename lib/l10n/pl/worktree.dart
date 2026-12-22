import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 pl 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreePl implements WorktreeL10n {
  const WorktreePl();

  @override
  String get title => 'Worktree';

  @override
  String get kindWorktree => 'Worktree';

  @override
  String get kindProject => 'Katalog projektu';

  @override
  String get sectionCheckouts => 'Utworzone worktrees';

  @override
  String get currentBadge => 'Bieżące';

  @override
  String get inheritedBadge => 'Odziedziczone';

  @override
  String get emptyCheckouts =>
      'Ta sesja nie utworzyła jeszcze żadnego worktree.';

  @override
  String get note =>
      'Worktree są tworzone przez agenta przez wtyczkę worktree Git; opuszczenie worktree zachowuje jego pliki i gałąź.';

  @override
  String get copyPathTooltip => 'Kopiuj ścieżkę';

  @override
  String get inWorktreeTooltip => 'We własnym worktree';

  @override
  String get noDirectory => 'Nie zarejestrowano katalogu roboczego';

  @override
  String kindWorktreeFrom(String base) => 'Worktree · od $base';

  @override
  String branchLine(String branch) => 'Branch $branch';

  @override
  String baseCommitLine(String commit) => 'Commit bazowy $commit';

  @override
  String repositoryLine(String root) => 'Repozytorium $root';
}
