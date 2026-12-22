// Worktree — 会话工作树显示:标题栏徽标 + 「更多」弹层行 + 底部弹层。
//
// 对齐(dsh 0.3.0-rc.2 web):
// - 数据 = 会话日志投影(worktree / workingDirectory / forgeWorktree),**零
//   新增 RPC**,随 follow 快照与 control 投影帧实时收敛(派生规则见
//   sessions/worktree_store.dart);web forge 面板同源读 useProjection。
// - 检出线文案对齐 web forge CheckoutRow:工作树内 =「工作树 · 基于
//   {base}」(base = 基准分支名或基准提交缩写)+ 分支/基准提交/仓库/
//   路径;否则 =「项目目录」+ 当前目录。
// - 标题栏徽标仅在工作树内时出现(web 会话列表标记「在自己的工作树中」
//   的对应物);「更多」弹层行按证据出现(有检出记录或已知当前目录;
//   两者皆无 = 宿主未装 Git 工作树插件 → 零渲染)。
// - **只读**:创建/离开工作树是模型工具面(create_worktree /
//   working_directory)与 forge 面板端点,客户端绝不伪造按钮;路径可
//   复制(供终端/对话粘贴)。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/session_store.dart';
import 'package:singleman/sessions/worktree_store.dart';

/// 「更多」弹层工作树行的证据:有检出记录,或已知当前目录。
bool worktreeEntryVisible(SessionLog? log) =>
    sessionCheckoutOf(log?.projections).hasEvidence;

/// 打开工作树弹层(底部,约 70% 视口高;内容自滚)。
Future<void> showWorktreeSheet(
  BuildContext context, {
  required SessionLog? log,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .7,
    ),
    builder: (context) =>
        _WorktreeSheetBody(state: sessionCheckoutOf(log?.projections)),
  );
}

/// 会话标题行的工作树徽标:`⎇ 分支名`;仅工作树内渲染(其余零渲染)。
class WorktreeHeaderChip extends StatelessWidget {
  const WorktreeHeaderChip({
    super.key,
    required this.state,
    required this.onTap,
  });

  final SessionCheckoutState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final branch = state.currentBranch;
    if (branch == null) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Tooltip(
      message: tr.worktree.inWorktreeTooltip,
      child: InkWell(
        key: const ValueKey('header-worktree'),
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 1, 8, 1),
          decoration: BoxDecoration(
            color: colors.secondaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.fork_right, size: 13, color: colors.onSecondaryContainer),
              const SizedBox(width: 2),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  branch,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorktreeSheetBody extends StatefulWidget {
  const _WorktreeSheetBody({required this.state});

  final SessionCheckoutState state;

  @override
  State<_WorktreeSheetBody> createState() => _WorktreeSheetBodyState();
}

class _WorktreeSheetBodyState extends State<_WorktreeSheetBody> {
  /// 刚点复制的那颗按钮(短暂变 ✓;弹层盖住根 Scaffold 的 SnackBar 位,
  /// 内联反馈才可见。按按钮 key 记,同一路径的其它复制钮不跟着变)。
  String? _copied;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy(String path, String key) async {
    await Clipboard.setData(ClipboardData(text: path));
    if (!mounted) return;
    setState(() => _copied = key);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _copied = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final current = state.current;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  tr.worktree.title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              _currentCard(context, state, current),
              _sectionHeader(context, tr.worktree.sectionCheckouts),
              if (state.checkouts.isEmpty)
                Padding(
                  key: const ValueKey('worktree-empty'),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Text(
                    tr.worktree.emptyCheckouts,
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              for (var i = 0; i < state.checkouts.length; i++)
                _checkoutRow(context, state.checkouts[i], state, i),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Text(
                  tr.worktree.note,
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(BuildContext context, String label) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 2),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
  }

  /// 检出线(web CheckoutRow 对齐):类别 + 分支/目录 + 元数据 + 路径。
  Widget _currentCard(
    BuildContext context,
    SessionCheckoutState state,
    WorktreeCheckout? current,
  ) {
    final colors = Theme.of(context).colorScheme;
    final inWorktree = current != null;
    final kind = inWorktree
        ? tr.worktree.kindWorktreeFrom(state.currentBase!)
        : tr.worktree.kindProject;
    final cwd = state.workingDirectory;
    final name = inWorktree
        ? current.branch
        : (cwd == null
            ? tr.worktree.noDirectory
            : cwd.split(RegExp(r'[\\/]')).where((s) => s.isNotEmpty).last);
    final path = inWorktree ? current.path : cwd;
    return Card(
      key: const ValueKey('worktree-current'),
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              kind,
              key: const ValueKey('worktree-current-kind'),
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.fork_right,
                    size: 16, color: colors.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    name,
                    key: const ValueKey('worktree-current-name'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            if (inWorktree) ...[
              const SizedBox(height: 4),
              Text(
                tr.worktree.baseCommitLine(current.baseCommitShort),
                style: TextStyle(
                    fontSize: 12, color: colors.onSurfaceVariant),
              ),
              Text(
                tr.worktree.repositoryLine(current.repositoryRoot),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12, color: colors.onSurfaceVariant),
              ),
            ],
            if (path != null) _pathRow(context, path, 'worktree-current'),
          ],
        ),
      ),
    );
  }

  Widget _checkoutRow(
    BuildContext context,
    WorktreeCheckout checkout,
    SessionCheckoutState state,
    int index,
  ) {
    final colors = Theme.of(context).colorScheme;
    final isCurrent = state.current?.path == checkout.path;
    return ListTile(
      key: ValueKey('worktree-checkout-$index'),
      dense: true,
      contentPadding: const EdgeInsets.only(left: 20, right: 6),
      leading: Icon(Icons.fork_right, size: 18, color: colors.onSurfaceVariant),
      title: Text(
        checkout.branch,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        checkout.path,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            fontFamily: 'monospace', fontSize: 11, color: colors.onSurfaceVariant),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isCurrent)
            _badge(context, tr.worktree.currentBadge,
                colors.primaryContainer, colors.onPrimaryContainer,
                key: const ValueKey('worktree-current-badge')),
          if (!checkout.owned)
            _badge(context, tr.worktree.inheritedBadge,
                colors.surfaceContainerHighest, colors.onSurfaceVariant,
                key: const ValueKey('worktree-inherited-badge')),
          _copyButton(context, checkout.path, 'worktree-copy-$index'),
        ],
      ),
    );
  }

  Widget _badge(
    BuildContext context,
    String label,
    Color bg,
    Color fg, {
    Key? key,
  }) {
    return Container(
      key: key,
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: TextStyle(fontSize: 10, color: fg)),
    );
  }

  Widget _pathRow(BuildContext context, String path, String keyPrefix) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      key: ValueKey('$keyPrefix-path-row'),
      children: [
        Expanded(
          child: Text(
            path,
            key: ValueKey('$keyPrefix-path'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontFamily: 'monospace', fontSize: 11, color: colors.onSurfaceVariant),
          ),
        ),
        _copyButton(context, path, '$keyPrefix-copy'),
      ],
    );
  }

  Widget _copyButton(BuildContext context, String path, String key) {
    final done = _copied == key;
    return IconButton(
      key: ValueKey(key),
      tooltip: done ? tr.chat.copiedTooltip : tr.worktree.copyPathTooltip,
      visualDensity: VisualDensity.compact,
      onPressed: () => _copy(path, key),
      icon: Icon(
        done ? Icons.check : Icons.copy_all_outlined,
        size: 16,
        color: done ? Theme.of(context).colorScheme.primary : null,
      ),
    );
  }
}
