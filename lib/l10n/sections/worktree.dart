// WorktreeL10n — worktree 命名空间文案契约(Git 工作树;web forge 面板
// 检出线与会话列表标记的移动端对齐,zh 词源逐字保留)。
abstract class WorktreeL10n {
  const WorktreeL10n();

  /// 弹层标题:「工作树」。
  String get title;

  /// 检出线类别:工作树(web checkout.worktree)。
  String get kindWorktree;

  /// 检出线类别:项目目录(web checkout.project)。
  String get kindProject;

  /// 分组标题:已创建的工作树。
  String get sectionCheckouts;

  /// 当前所在检出的徽标。
  String get currentBadge;

  /// fork 继承检出的徽标(owned=false)。
  String get inheritedBadge;

  /// 尚无检出记录的空态。
  String get emptyCheckouts;

  /// 面板脚注:工作树由 Git 工作树插件创建,离开保留文件与分支。
  String get note;

  /// 复制路径按钮 tooltip。
  String get copyPathTooltip;

  /// 会话头工作树徽标 tooltip(web list.worktree:在自己的工作树中)。
  String get inWorktreeTooltip;

  /// 当前目录未记录的占位。
  String get noDirectory;

  /// 检出线:工作树 · 基于 {base}(web checkout.worktreeFrom;base = 基准分支名或基准提交缩写)。
  String kindWorktreeFrom(String base);

  /// 分支行:{branch}。
  String branchLine(String branch);

  /// 基准提交行:{commit}(宿主下发全名,调用方可先缩写)。
  String baseCommitLine(String commit);

  /// 仓库行:{root}。
  String repositoryLine(String root);
}
