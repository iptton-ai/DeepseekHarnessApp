import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 fr 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeFr implements WorktreeL10n {
  const WorktreeFr();

  @override
  String get title => 'Worktree';

  @override
  String get kindWorktree => 'Worktree';

  @override
  String get kindProject => 'Répertoire du projet';

  @override
  String get sectionCheckouts => 'Worktrees créés';

  @override
  String get currentBadge => 'Actuel';

  @override
  String get inheritedBadge => 'Hérité';

  @override
  String get emptyCheckouts =>
      'Cette session n\'a pas encore créé de worktree.';

  @override
  String get note =>
      'Les worktrees sont créés par l\'agent via le plugin worktree Git ; quitter un worktree conserve ses fichiers et sa branche.';

  @override
  String get copyPathTooltip => 'Copier le chemin';

  @override
  String get inWorktreeTooltip => 'Dans son propre worktree';

  @override
  String get noDirectory => 'Aucun répertoire de travail enregistré';

  @override
  String kindWorktreeFrom(String base) => 'Worktree · à partir de $base';

  @override
  String branchLine(String branch) => 'Branche $branch';

  @override
  String baseCommitLine(String commit) => 'Commit de base $commit';

  @override
  String repositoryLine(String root) => 'Dépôt $root';
}
