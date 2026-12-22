// Worktree — Git 工作树域(dsh experimental `worktree` + `tool-worktree`
// 包;web forge 面板「检出线」与会话列表标记的移动端对齐)。
//
// 契约(事实源:0.3.0-rc.2 注册表快照 SessionProjectionsValue + asar
// 解包树 dsh-experimental-worktree/lib/types/projection.js):
// - 数据源 = `session/projections` 的投影键,**零新增 RPC**:
//   ① `worktree` = 本会话日志记录的检出,创建序数组
//      `[{worktree:{path,branch,baseCommit,repositoryRoot}, owned}]`
//      (plugin:worktree/created 记录折叠;owned=false = 创建落在 fork
//      继承前缀内,是引用不是本会话创建);
//   ② `workingDirectory` = 会话当前目录(string|null;workspace-root/
//      change 记录);
//   ③ `forgeWorktree` = forge 面板为本会话创建的检出(带请求的基准
//      分支 from;仅装 forge bundle 的宿主下发)。
//   follow 快照给全量基线、control 投影帧按键增量(SessionLog.
//   applyProjection,无键白名单)—— 纯函数从 log.projections 派生即可,
//   与 web `useProjection('worktree')` 同源。
// - 「当前在工作树内」判定:web forge 读 Git 事实(checkout.root ===
//   created.path);App 无 Git 事实流,以 workingDirectory 命中已记录检出
//   为准 —— 相等或位于其子目录(会话 cd 进工作树子目录仍在其中工作)。
// - 检出线文案(web checkout 模型同构):在工作树内 =「工作树 · 基于
//   {base}」,base 优先 forgeWorktree.from(forge 面板请求的基准分支),
//   否则基准提交缩写(7 位);否则 =「项目目录」。
// - experimental 包无稳定性承诺:解析全防御,未知字段收窄丢弃;
//   投影缺席 = 宿主未装 Git 工作树插件 → 零渲染。
// - **只读**:创建/移除/恢复是模型工具面(create_worktree)或 forge
//   面板端点(forgePanel/*),客户端绝不伪造;离开工作树 = 对话里让
//   智能体 cd 回项目目录。

/// 一条检出记录(`worktree` 投影数组元素)。
class WorktreeCheckout {
  const WorktreeCheckout({
    required this.path,
    required this.branch,
    required this.baseCommit,
    required this.repositoryRoot,
    required this.owned,
  });

  /// 规范化的检出目录(绝对路径)。
  final String path;

  /// 为检出新建的分支名。
  final String branch;

  /// 解析出的基准提交对象名。
  final String baseCommit;

  /// 源检出的仓库根目录。
  final String repositoryRoot;

  /// false = 创建落在 fork 继承前缀内(引用,非本会话创建)。
  final bool owned;

  /// 基准提交缩写(7 位;web forge created.baseCommit.slice(0,7) 同款)。
  String get baseCommitShort =>
      baseCommit.length > 7 ? baseCommit.substring(0, 7) : baseCommit;

  static WorktreeCheckout? parse(dynamic json) {
    if (json is! Map) return null;
    final wt = json['worktree'];
    if (wt is! Map) return null;
    final path = wt['path'];
    final branch = wt['branch'];
    final baseCommit = wt['baseCommit'];
    final repositoryRoot = wt['repositoryRoot'];
    if (path is! String ||
        branch is! String ||
        baseCommit is! String ||
        repositoryRoot is! String ||
        path.isEmpty ||
        branch.isEmpty) {
      return null;
    }
    return WorktreeCheckout(
      path: path,
      branch: branch,
      baseCommit: baseCommit,
      repositoryRoot: repositoryRoot,
      owned: json['owned'] != false,
    );
  }
}

/// 会话的检出状态(从投影派生的只读视图)。
class SessionCheckoutState {
  const SessionCheckoutState({
    this.workingDirectory,
    this.checkouts = const <WorktreeCheckout>[],
    this.forgePath,
    this.forgeFrom,
  });

  /// 会话当前目录(workingDirectory 投影;null = 未记录)。
  final String? workingDirectory;

  /// 已记录的检出(创建序)。
  final List<WorktreeCheckout> checkouts;

  /// forge 面板创建的检出目录(forgeWorktree.path)。
  final String? forgePath;

  /// forge 面板请求的基准分支(forgeWorktree.from;null = 从源检出 HEAD 起)。
  final String? forgeFrom;

  /// 当前所在的检出:workingDirectory 命中已记录检出(相等或在其子目录;
  /// 多层命中取最长前缀 = 最内层检出)。
  WorktreeCheckout? get current {
    final cwd = workingDirectory;
    if (cwd == null) return null;
    final normalized = _normalizePath(cwd);
    WorktreeCheckout? hit;
    var hitLength = -1;
    for (final c in checkouts) {
      final base = _normalizePath(c.path);
      final inside =
          normalized == base || normalized.startsWith('$base/');
      if (inside && base.length > hitLength) {
        hit = c;
        hitLength = base.length;
      }
    }
    return hit;
  }

  /// 会话正在工作树内工作(自己的检出或进入的检出)。
  bool get inWorktree => current != null;

  /// 当前检出的分支名(不在工作树内 = null)。
  String? get currentBranch => current?.branch;

  /// 检出线的 base:forge 基准分支名(仅当 forge 检出就是当前所在检出)
  /// → 基准提交缩写。
  String? get currentBase {
    final c = current;
    if (c == null) return null;
    final from = forgeFrom;
    final forgeIsCurrent = forgePath != null &&
        _normalizePath(forgePath!) == _normalizePath(c.path);
    if (forgeIsCurrent && from != null && from.isNotEmpty) return from;
    return c.baseCommitShort;
  }

  /// 入口证据:有检出记录,或已知当前目录(web forge 检出线恒显示;
  /// App「更多」弹层行按证据出现 —— 两者皆无 = 宿主未装插件/未记录)。
  bool get hasEvidence => checkouts.isNotEmpty || workingDirectory != null;
}

/// 路径比较归一:反斜杠折正斜杠、去尾部分隔符(根目录 `/` 保留)。
String _normalizePath(String path) {
  var p = path.replaceAll('\\', '/');
  while (p.length > 1 && p.endsWith('/')) {
    p = p.substring(0, p.length - 1);
  }
  return p;
}

/// 从会话投影派生检出状态。
///
/// `worktree` 非数组/条目畸形 → 逐条跳过;`workingDirectory` 非字符串
/// → 视为未记录;`forgeWorktree` 非 null 时取 path/from(是否指向当前
/// 检出由 [SessionCheckoutState.currentBase] 判定,防串台)。
SessionCheckoutState sessionCheckoutOf(Map<String, dynamic>? projections) {
  if (projections == null) return const SessionCheckoutState();
  final checkouts = <WorktreeCheckout>[];
  final rawWorktree = projections['worktree'];
  if (rawWorktree is List) {
    for (final item in rawWorktree) {
      final checkout = WorktreeCheckout.parse(item);
      if (checkout != null) checkouts.add(checkout);
    }
  }
  final rawCwd = projections['workingDirectory'];
  final cwd = rawCwd is String && rawCwd.isNotEmpty ? rawCwd : null;
  final rawForge = projections['forgeWorktree'];
  final forgePath = rawForge is Map && rawForge['path'] is String
      ? rawForge['path'] as String
      : null;
  final forgeFrom = rawForge is Map && rawForge['from'] is String
      ? rawForge['from'] as String
      : null;
  return SessionCheckoutState(
    workingDirectory: cwd,
    checkouts: List.unmodifiable(checkouts),
    forgePath: forgePath,
    forgeFrom: forgeFrom,
  );
}
