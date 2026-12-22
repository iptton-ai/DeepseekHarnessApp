import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 it 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeIt implements WorktreeL10n {
  const WorktreeIt();

  @override
  String get title => 'Worktree';

  @override
  String get kindWorktree => 'Worktree';

  @override
  String get kindProject => 'Directory del progetto';

  @override
  String get sectionCheckouts => 'Worktree creati';

  @override
  String get currentBadge => 'Corrente';

  @override
  String get inheritedBadge => 'Ereditato';

  @override
  String get emptyCheckouts =>
      'Questa sessione non ha ancora creato alcun worktree.';

  @override
  String get note =>
      'I worktree vengono creati dall\'agente tramite il plugin worktree Git; uscendo da un worktree si conservano i suoi file e il suo branch.';

  @override
  String get copyPathTooltip => 'Copia percorso';

  @override
  String get inWorktreeTooltip => 'Nel proprio worktree';

  @override
  String get noDirectory => 'Nessuna directory di lavoro registrata';

  @override
  String kindWorktreeFrom(String base) => 'Worktree · da $base';

  @override
  String branchLine(String branch) => 'Branch $branch';

  @override
  String baseCommitLine(String commit) => 'Commit di base $commit';

  @override
  String repositoryLine(String root) => 'Repository $root';
}
