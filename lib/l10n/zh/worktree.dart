import 'package:singleman/l10n/sections/worktree.dart';

// worktree 命名空间 zh 实现(web forge 面板 checkout.* 词条对齐)。
class WorktreeZh implements WorktreeL10n {
  const WorktreeZh();

  @override
  String get title => '工作树';

  @override
  String get kindWorktree => '工作树';

  @override
  String get kindProject => '项目目录';

  @override
  String get sectionCheckouts => '已创建的工作树';

  @override
  String get currentBadge => '当前';

  @override
  String get inheritedBadge => '继承';

  @override
  String get emptyCheckouts => '本会话还没有创建工作树。';

  @override
  String get note => '工作树由智能体通过「Git 工作树」插件创建；离开工作树会保留其文件与分支。';

  @override
  String get copyPathTooltip => '复制路径';

  @override
  String get inWorktreeTooltip => '在自己的工作树中';

  @override
  String get noDirectory => '未记录当前目录';

  @override
  String kindWorktreeFrom(String base) => '工作树 · 基于 $base';

  @override
  String branchLine(String branch) => '分支 $branch';

  @override
  String baseCommitLine(String commit) => '基准提交 $commit';

  @override
  String repositoryLine(String root) => '仓库 $root';
}
