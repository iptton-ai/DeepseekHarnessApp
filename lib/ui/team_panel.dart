// Agent Teams 面板(web client-ui-agent-team 会话头 Team 动作的移动端
// 对齐;cordis_panel 同款交互语言)。
//
// 组成:
// - TeamEntryButton:会话标题行动作簇入口(证据驱动可见性:phase
//   ready/error 才渲染;missing = 宿主未装 experimental profile,零渲染);
//   徽标 = 运行中成员数。initState 即 setFocus(探测 + 触发器绑定)。
// - showTeamPanelSheet:底部弹层。成员区(Lead + teammates;teammate 行可点开
//   其 transcript,复用 SubagentTranscriptPage)+ 任务板区(只读:状态 chip +
//   owner/阻塞/范围警告行)。dsh 0.1.7-alpha.2 起 agentTeams/createTask|
//   updateTask 从 Remote API 退役(任务由 agent 在 Lead log 创建/流转),
//   面板对齐 web 改只读;新建/领取/完成/重开/编辑/改派/删除全部移除。
// - 刷新:头部手动刷新 + store 的事件触发自动重拉(team/* 日志事件)。
// - 模式开关(dsh 0.3.0,web client-ui-agent-team TeamModeToggle/Pane 对齐):
//   投影带显式 enabled 键的宿主在面板顶部出「开启智能体团队协作」开关
//   (agentTeams/setEnabled);关闭态下任务板让位给「已关闭」占位(web
//   teamActivities 对 !enabled 返回空)。对话已开始的会话(modelSelection.
//   lastUsed ≠ null)关闭前弹确认框(web TeamDisableConfirmation 同款:
//   停止共享任务工具与协调指令 + 缓存/token 警告)。子会话不出开关
//   (store 侧 modeToggleAvailable 已判定)。保存失败内联报错 + 可重试
//   (开关仍在,失败不静默)。
// - failure(任务记录无效)以 attention 行呈现(web teamActivities 同款)。
//
// 移动端语义注记:无 spawn/interrupt:宿主未暴露远程端点,绝不伪造。
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/subagent_store.dart';
import 'package:singleman/sessions/team_store.dart';
import 'package:singleman/ui/subagent_catalog.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

// ── 标题栏入口 ───────────────────────────────────────────────────────────

/// 会话页头「团队」入口:证据驱动可见性(store 探测 ready 才渲染;
/// 未装 profile 的宿主零渲染 = cordis rc.6 降级同款)。
class TeamEntryButton extends StatefulWidget {
  const TeamEntryButton({
    super.key,
    required this.store,
    required this.sessionId,
    this.subagents,
  });

  final TeamStoreView store;
  final String sessionId;

  /// 打开 teammate transcript 用(null = 成员行不可点开)。
  final SubagentStoreView? subagents;

  @override
  State<TeamEntryButton> createState() => _TeamEntryButtonState();
}

class _TeamEntryButtonState extends State<TeamEntryButton> {
  StreamSubscription<TeamSnapshot>? _sub;
  TeamSnapshot _snap = const TeamSnapshot();

  @override
  void initState() {
    super.initState();
    _snap = widget.store.snapshot;
    _sub = widget.store.snapshots.listen((s) {
      // 引用稳定防御:store 零变化不广播,但同名对象兜底再挡一层,
      // 防任何未来路径把未变快照变成整页 rebuild。
      if (mounted && !identical(s, _snap)) setState(() => _snap = s);
    });
    // 探测 + 触发器绑定(幂等;store 内部有代际/相位节流)。
    widget.store.setFocus(widget.sessionId);
  }

  @override
  void didUpdateWidget(covariant TeamEntryButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sessionId != widget.sessionId) {
      widget.store.setFocus(widget.sessionId);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 快照必须属于当前会话的团队(root 相同),换会话瞬间不串门显示。
    if (!teamEntryVisible(widget.store, widget.sessionId)) {
      return const SizedBox.shrink();
    }
    final running = _snap.runningCount;
    return IconButton(
      key: const ValueKey('team-entry'),
      tooltip: running > 0
          ? '${tr.team.teamTitle} · ${tr.team.memberStatus("running")} $running'
          : tr.team.teamTitle,
      onPressed: () => showTeamPanelSheet(
        context,
        store: widget.store,
        sessionId: widget.sessionId,
        subagents: widget.subagents,
      ),
      icon: Badge(
        isLabelVisible: running > 0,
        label: Text('$running'),
        child: const Icon(Icons.groups_outlined, size: 22),
      ),
    );
  }
}

// ── 弹层面板 ─────────────────────────────────────────────────────────────

/// 「团队」入口证据:快照属于该会话的团队 root 且入口可见(宿主未装
/// experimental profile → entryVisible false)。
///
/// 入口按钮与标题栏「更多」弹层的团队行**共用这一判定** —— 两处可见性
/// 必须同源,否则会出现「按钮没有、弹层里有」的错位。
bool teamEntryVisible(TeamStoreView store, String sessionId) {
  final snap = store.snapshot;
  return snap.entryVisible && snap.rootSessionId == store.rootOf(sessionId);
}

/// 打开团队面板(底部弹层,约 82% 视口高;内容自滚)。
Future<void> showTeamPanelSheet(
  BuildContext context, {
  required TeamStoreView store,
  required String sessionId,
  SubagentStoreView? subagents,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .82,
    ),
    builder: (context) => _TeamPanelBody(
      store: store,
      sessionId: sessionId,
      subagents: subagents,
    ),
  );
}

class _TeamPanelBody extends StatefulWidget {
  const _TeamPanelBody({
    required this.store,
    required this.sessionId,
    this.subagents,
  });

  final TeamStoreView store;
  final String sessionId;
  final SubagentStoreView? subagents;

  @override
  State<_TeamPanelBody> createState() => _TeamPanelBodyState();
}

class _TeamPanelBodyState extends State<_TeamPanelBody> {
  StreamSubscription<TeamSnapshot>? _sub;
  TeamSnapshot _snap = const TeamSnapshot();
  bool _pending = false;
  String? _modeError;

  @override
  void initState() {
    super.initState();
    _snap = widget.store.snapshot;
    _sub = widget.store.snapshots.listen((s) {
      if (mounted && !identical(s, _snap)) setState(() => _snap = s);
    });
    // 面板打开 = 当前会话成为焦点;未就绪(首次/换会话)时补一拉。
    widget.store.setFocus(widget.sessionId);
    if (!_snap.ready || _snap.rootSessionId != widget.store.rootOf(widget.sessionId)) {
      widget.store.refresh();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _openTeammate(TeamMember member) {
    final subagents = widget.subagents;
    final root = _snap.rootSessionId;
    if (subagents == null || root == null || !member.isTeammate) return;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => SubagentTranscriptPage(
        store: subagents,
        parentSessionId: root,
        child: SubagentListEntryChild(
          id: member.id,
          mode: 'continuable',
          activity: member.status,
          hasChildren: false,
          label: member.name,
        ),
      ),
    ));
  }

  /// 模式开关变更:关闭且对话已开始 → 先确认(web 同款);写操作失败
  /// 内联报错(弹层盖住根 Scaffold 的 SnackBar 位,内联才可见)。
  Future<void> _onModeChanged(bool enabled) async {
    if (_pending) return;
    setState(() => _modeError = null);
    if (!enabled && widget.store.conversationStarted) {
      final confirmed = await _confirmDisable(context);
      if (!confirmed || !mounted) return;
    }
    setState(() => _pending = true);
    try {
      await widget.store.setEnabled(enabled);
      if (mounted) setState(() => _modeError = null);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _modeError = tr.team.modeSaveFailed(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  Future<bool> _confirmDisable(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('team-disable-confirm'),
        icon: Icon(Icons.warning_amber_outlined,
            color: Theme.of(dialogContext).colorScheme.error),
        title: Text(tr.team.disableTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.team.disableDescription),
            const SizedBox(height: 8),
            Text(tr.team.disableWarning),
          ],
        ),
        actions: [
          TextButton(
            key: const ValueKey('team-disable-cancel'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(tr.team.cancelAction),
          ),
          FilledButton(
            key: const ValueKey('team-disable-ok'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(tr.team.disableConfirm),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final members = _snap.members;
    final tasks = _snap.tasks;
    final showMode = _snap.ready && _snap.modeToggleAvailable;
    final showTasks = _snap.ready && _snap.enabled;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(tr.team.teamTitle,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              if (showMode) ...[
                _modeChip(context),
                const SizedBox(width: 8),
              ],
              // 0.3.0 形状无 members(成员浏览归子代理导航)→ 只显任务数。
              Text(
                showTasks
                    ? (members.isNotEmpty
                        ? '${members.length} · ${tasks.length}'
                        : '${tasks.length}')
                    : '',
                style:
                    TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
              IconButton(
                key: const ValueKey('team-refresh'),
                tooltip: tr.team.refreshTooltip,
                onPressed: () => widget.store.refresh(),
                icon: const Icon(Icons.refresh, size: 20),
              ),
            ],
          ),
        ),
        Expanded(
          child: _snap.phase == TeamLoadPhase.loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    if (_snap.phase == TeamLoadPhase.error)
                      _errorRow(context),
                    if (showMode) _modeRow(context),
                    if (members.isNotEmpty)
                      _sectionHeader(context, tr.team.sectionMembers),
                    for (final member in members)
                      _memberRow(context, member),
                    if (_snap.enabled && _snap.failure != null)
                      _failureRow(context),
                    if (showTasks) ...[
                      _sectionHeader(
                        context,
                        tr.team.sectionTasks,
                        // 0.1.7-alpha.2:任务板只读(任务由 agent 在 Lead log
                        // 里创建/流转,Remote 仅 view;web 同步只读)。
                      ),
                      if (tasks.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Center(
                            child: Text(
                              tr.team.tasksEmpty,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      for (final task in tasks) _taskCard(context, task),
                    ] else if (_snap.ready && !_snap.enabled)
                      _disabledHint(context),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _errorRow(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined,
              size: 14, color: colors.onSurfaceVariant),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _snap.error ?? tr.team.errorFallback,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: () => widget.store.refresh(),
            child: Text(tr.team.retryAction),
          ),
        ],
      ),
    );
  }

  /// 标题计数旁的模式状态 chip(开启/关闭)。
  Widget _modeChip(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final on = _snap.enabled;
    return Container(
      key: const ValueKey('team-mode-chip'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: on ? colors.primaryContainer : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        on ? tr.team.modeOn : tr.team.modeOff,
        style: TextStyle(
          fontSize: 10,
          color: on ? colors.onPrimaryContainer : colors.onSurfaceVariant,
        ),
      ),
    );
  }

  /// 模式开关行(web RootTeamModePane 对齐:标签 + Switch + 说明)。
  /// 保存期间开关禁用(值待权威重拉后翻转,不做乐观假翻)。
  Widget _modeRow(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      key: const ValueKey('team-mode-row'),
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tr.team.modeLabel,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Switch(
                key: const ValueKey('team-mode-switch'),
                value: _snap.enabled,
                // 保存期间置灰(不出无限转圈 —— pumpAndSettle 友好)。
                onChanged: _pending ? null : _onModeChanged,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Text(
              tr.team.modeDescription,
              style:
                  TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ),
          if (_modeError != null)
            Padding(
              key: const ValueKey('team-mode-error'),
              padding: const EdgeInsets.only(top: 6, right: 12),
              child: Text(
                _modeError!,
                style: TextStyle(fontSize: 12, color: colors.error),
              ),
            ),
        ],
      ),
    );
  }

  /// 任务记录无效(投影 failure;web teamActivities 的 attention 行)。
  Widget _failureRow(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('team-failure'),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 16, color: colors.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tr.team.failureLine(_snap.failure!),
              style: TextStyle(fontSize: 12, color: colors.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }

  /// Team 模式关闭时的任务板占位(web:关闭即无团队活动)。
  Widget _disabledHint(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      key: const ValueKey('team-disabled-hint'),
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Text(
          tr.team.disabledHint,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String label, {Widget? trailing}) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _memberRow(BuildContext context, TeamMember member) {
    final colors = Theme.of(context).colorScheme;
    final openable = member.isTeammate && widget.subagents != null;
    return Padding(
      key: ValueKey('team-member-${member.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        leading: _statusDot(context, member.status),
        title: Row(
          children: [
            Flexible(
              child: Text(
                member.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (member.isLead) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  tr.team.roleLead,
                  style:
                      TextStyle(fontSize: 10, color: colors.onPrimaryContainer),
                ),
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (member.description != null && member.description!.isNotEmpty)
              Text(
                member.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12, color: colors.onSurfaceVariant),
              ),
            if (member.model != null && member.model!.isNotEmpty)
              Text(
                tr.team.modelLine(member.model!),
                style: TextStyle(
                    fontSize: 11, color: colors.onSurfaceVariant),
              ),
          ],
        ),
        trailing: _memberStatusChip(context, member.status),
        onTap: openable ? () => _openTeammate(member) : null,
      ),
    );
  }

  Widget _statusDot(BuildContext context, String status) {
    final colors = Theme.of(context).colorScheme;
    final color = switch (status) {
      'running' => colors.primary,
      'idle' => colors.secondary,
      'provisioning' => colors.tertiary,
      'failed' => colors.error,
      _ => colors.outlineVariant, // inactive 及未知
    };
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _memberStatusChip(BuildContext context, String status) {
    final colors = Theme.of(context).colorScheme;
    final (bg, fg) = switch (status) {
      'running' => (colors.primaryContainer, colors.onPrimaryContainer),
      'failed' => (colors.errorContainer, colors.onErrorContainer),
      'provisioning' => (colors.tertiaryContainer, colors.onTertiaryContainer),
      _ => (colors.surfaceContainerHighest, colors.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        tr.team.memberStatus(status),
        style: TextStyle(fontSize: 10, color: fg),
      ),
    );
  }

  Widget _taskCard(BuildContext context, TeamTask task) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      key: ValueKey('team-task-${task.id}'),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    task.subject,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 6),
                _taskStatusChip(context, task.status),
              ],
            ),
            if (task.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  task.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12, color: colors.onSurfaceVariant),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 10,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    // web 同款:ownerName ?? ownerId ?? 未分配(0.2.2-alpha.3 起
                    // 新指派带代理名;历史记录只有会话 id —— 已分配的任务
                    // 不能误显示成「未分配」)。
                    (task.ownerName ?? task.ownerId) != null
                        ? tr.team.taskOwnerLine(task.ownerName ?? task.ownerId!)
                        : tr.team.unowned,
                    style: TextStyle(
                        fontSize: 11, color: colors.onSurfaceVariant),
                  ),
                  if (task.blockedBy.isNotEmpty)
                    Text(
                      tr.team.taskBlockedLine(task.blockedBy.length),
                      style: TextStyle(
                          fontSize: 11, color: colors.onSurfaceVariant),
                    ),
                  if (task.pending && !task.ready)
                    Text(
                      tr.team.taskBlockedShort,
                      style: TextStyle(fontSize: 11, color: colors.tertiary),
                    ),
                ],
              ),
            ),
            for (final warning in task.writeScopeWarnings.take(2))
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  warning,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: colors.tertiary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _taskStatusChip(BuildContext context, String status) {
    final colors = Theme.of(context).colorScheme;
    final (bg, fg) = switch (status) {
      'in_progress' => (colors.primaryContainer, colors.onPrimaryContainer),
      'completed' => (colors.secondaryContainer, colors.onSecondaryContainer),
      _ => (colors.surfaceContainerHighest, colors.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        tr.team.taskStatus(status),
        style: TextStyle(fontSize: 10, color: fg),
      ),
    );
  }
}
