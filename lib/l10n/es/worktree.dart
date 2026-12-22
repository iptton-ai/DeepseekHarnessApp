import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 es 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeEs implements WorktreeL10n {
  const WorktreeEs();

  @override
  String get title => 'Worktree';

  @override
  String get kindWorktree => 'Worktree';

  @override
  String get kindProject => 'Directorio del proyecto';

  @override
  String get sectionCheckouts => 'Worktrees creados';

  @override
  String get currentBadge => 'Actual';

  @override
  String get inheritedBadge => 'Heredado';

  @override
  String get emptyCheckouts => 'Esta sesión aún no ha creado ningún worktree.';

  @override
  String get note =>
      'Los worktrees los crea el agente mediante el plugin de worktree de Git; al salir de un worktree se conservan sus archivos y su rama.';

  @override
  String get copyPathTooltip => 'Copiar ruta';

  @override
  String get inWorktreeTooltip => 'En su propio worktree';

  @override
  String get noDirectory => 'Sin directorio de trabajo registrado';

  @override
  String kindWorktreeFrom(String base) => 'Worktree · desde $base';

  @override
  String branchLine(String branch) => 'Rama $branch';

  @override
  String baseCommitLine(String commit) => 'Commit base $commit';

  @override
  String repositoryLine(String root) => 'Repositorio $root';
}
