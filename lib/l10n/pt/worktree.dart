import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 pt 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreePt implements WorktreeL10n {
  const WorktreePt();

  @override
  String get title => 'Worktree';

  @override
  String get kindWorktree => 'Worktree';

  @override
  String get kindProject => 'Diretório do projeto';

  @override
  String get sectionCheckouts => 'Worktrees criados';

  @override
  String get currentBadge => 'Atual';

  @override
  String get inheritedBadge => 'Herdado';

  @override
  String get emptyCheckouts => 'Esta sessão ainda não criou nenhum worktree.';

  @override
  String get note =>
      'Os worktrees são criados pelo agente através do plugin de worktree do Git; ao sair de um worktree, os seus ficheiros e ramo são mantidos.';

  @override
  String get copyPathTooltip => 'Copiar caminho';

  @override
  String get inWorktreeTooltip => 'No próprio worktree';

  @override
  String get noDirectory => 'Nenhum diretório de trabalho registrado';

  @override
  String kindWorktreeFrom(String base) => 'Worktree · a partir de $base';

  @override
  String branchLine(String branch) => 'Branch $branch';

  @override
  String baseCommitLine(String commit) => 'Commit base $commit';

  @override
  String repositoryLine(String root) => 'Repositório $root';
}
