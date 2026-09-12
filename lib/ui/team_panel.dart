// Agent Teams 面板(web client-ui-agent-team 会话头 Team 动作的移动端
// 对齐;cordis_panel 同款交互语言)。
//
// 组成:
// - TeamEntryButton:会话标题行动作簇入口(证据驱动可见性:phase
//   ready/error 才渲染;missing = 宿主未装 experimental profile,零渲染);
//   徽标 = 运行中成员数。initState 即 setFocus(探测 + 触发器绑定)。
// - showTeamPanel:底部弹层。成员区(Lead + teammates;teammate 行可点开
//   其 transcript,复用 SubagentTranscriptPage)+ 任务板区(状态 chip +
//   owner/阻塞/范围警告行;主动作 = 领取/完成/重开,次动作收溢出菜单:
//   编辑/改派/删除)+ 内联新建表单。
// - 刷新:头部手动刷新 + store 的事件触发自动重拉(team/* 日志事件)。
//
// 移动端语义注记:面板以 root 会话身份调用 updateTask = Lead 权威
// (web leadSessionId 同款);CAS 冲突(team-task-conflict)由 store 重拉
// 权威快照,这里只提示。无 spawn/interrupt:宿主未暴露远程端点,绝不伪造。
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
    final root = widget.store.rootOf(widget.sessionId);
    if (!_snap.entryVisible || _snap.rootSessionId != root) {
      return const SizedBox.shrink();
    }
    final running = _snap.runningCount;
    return IconButton(
      key: const ValueKey('team-entry'),
      tooltip: running > 0
          ? '${tr.team.teamTitle} · ${tr.team.memberStatus("running")} $running'
          : tr.team.teamTitle,
      onPressed: () => showTeamPanel(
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

/// 打开团队面板(底部弹层,约 82% 视口高;内容自滚)。
Future<void> showTeamPanel(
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
  bool _formOpen = false;

  // 新建表单控制器(弹层生命周期内复用)。
  final _subjectCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _blockersCtrl = TextEditingController();
  final _scopesCtrl = TextEditingController();
  final Set<String> _busy = {};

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
    _subjectCtrl.dispose();
    _descriptionCtrl.dispose();
    _blockersCtrl.dispose();
    _scopesCtrl.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<String> _items(String value) => value
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  Future<void> _runAction(
      String busyKey, Future<TeamActionResult> Function() action,
      {String? conflictToast}) async {
    if (_busy.contains(busyKey)) return;
    setState(() => _busy.add(busyKey));
    try {
      final result = await action();
      if (!result.ok) {
        _toast(conflictToast != null && result.conflict
            ? conflictToast
            : (result.message ?? tr.team.rejectedFallback));
      }
    } finally {
      if (mounted) setState(() => _busy.remove(busyKey));
    }
  }

  Future<void> _submitCreate() async {
    final subject = _subjectCtrl.text.trim();
    if (subject.isEmpty) {
      _toast(tr.team.subjectRequired);
      return;
    }
    await _runAction('create', () => widget.store.createTask(
          subject: subject,
          description: _descriptionCtrl.text.trim(),
          blockedBy: _items(_blockersCtrl.text),
          writeScopes: _items(_scopesCtrl.text),
        ));
    if (!mounted) return;
    // 成功与否都收起表单(失败 toast 已提示;重开重填成本低于半成品表单)。
    setState(() {
      _formOpen = false;
      _subjectCtrl.clear();
      _descriptionCtrl.clear();
      _blockersCtrl.clear();
      _scopesCtrl.clear();
    });
  }

  Future<void> _confirmDelete(TeamTask task) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.team.deleteTaskTitle),
        content: Text(tr.team.deleteTaskBody(task.subject)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tr.team.cancelAction),
          ),
          FilledButton(
            key: ValueKey('team-delete-confirm-${task.id}'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(tr.team.deleteAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _runAction(
      'task-${task.id}',
      () => widget.store.updateTask(
        task.id,
        expectedRevision: task.revision,
        action: 'delete',
      ),
      conflictToast: tr.team.conflictToast,
    );
  }

  Future<void> _editTask(TeamTask task) async {
    final subjectCtrl = TextEditingController(text: task.subject);
    final descriptionCtrl = TextEditingController(text: task.description);
    final scopesCtrl = TextEditingController(text: task.writeScopes.join(', '));
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.team.editTaskTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: subjectCtrl,
                decoration: InputDecoration(labelText: tr.team.subjectLabel),
              ),
              TextField(
                controller: descriptionCtrl,
                decoration:
                    InputDecoration(labelText: tr.team.descriptionLabel),
                maxLines: 3,
              ),
              TextField(
                controller: scopesCtrl,
                decoration: InputDecoration(labelText: tr.team.scopesLabel),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tr.team.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(tr.team.saveAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final subject = subjectCtrl.text.trim();
    final description = descriptionCtrl.text.trim();
    final scopes = _items(scopesCtrl.text);
    if (subject.isEmpty) {
      _toast(tr.team.subjectRequired);
      return;
    }
    await _runAction(
      'task-${task.id}',
      () => widget.store.updateTask(
        task.id,
        expectedRevision: task.revision,
        action: 'edit',
        // 空字段不随包(宿主 requiredText 拒绝空串)。
        subject: subject,
        description: description.isEmpty ? null : description,
        writeScopes: scopes,
      ),
      conflictToast: tr.team.conflictToast,
    );
  }

  Future<void> _reassignTask(TeamTask task) async {
    final names = <String?>[
      for (final m in _snap.members) m.name,
      null, // 取消负责人。
    ];
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(tr.team.reassignTitle),
        children: [
          for (final name in names)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(name ?? ''),
              child: Text(name ?? tr.team.unassignAction),
            ),
        ],
      ),
    );
    if (selected == null) return;
    await _runAction(
      'task-${task.id}',
      () => widget.store.updateTask(
        task.id,
        expectedRevision: task.revision,
        action: 'reassign',
        owner: selected,
      ),
      conflictToast: tr.team.conflictToast,
    );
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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final members = _snap.members;
    final tasks = _snap.tasks;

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
              Text(
                '${members.length} · ${tasks.length}',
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
                    if (members.isNotEmpty)
                      _sectionHeader(context, tr.team.sectionMembers),
                    for (final member in members)
                      _memberRow(context, member),
                    if (_snap.ready) ...[
                      _sectionHeader(
                        context,
                        tr.team.sectionTasks,
                        trailing: TextButton.icon(
                          key: const ValueKey('team-new-task'),
                          onPressed: () =>
                              setState(() => _formOpen = !_formOpen),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(tr.team.newTaskAction),
                        ),
                      ),
                      if (_formOpen) _createForm(context),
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
                    ],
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

  Widget _createForm(BuildContext context) {
    return Padding(
      key: const ValueKey('team-create-form'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        children: [
          TextField(
            key: const ValueKey('team-create-subject'),
            controller: _subjectCtrl,
            decoration: InputDecoration(labelText: tr.team.subjectLabel),
          ),
          TextField(
            controller: _descriptionCtrl,
            decoration: InputDecoration(labelText: tr.team.descriptionLabel),
            maxLines: 2,
          ),
          TextField(
            controller: _blockersCtrl,
            decoration: InputDecoration(labelText: tr.team.blockersLabel),
          ),
          TextField(
            controller: _scopesCtrl,
            decoration: InputDecoration(labelText: tr.team.scopesLabel),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => setState(() => _formOpen = false),
                child: Text(tr.team.cancelAction),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const ValueKey('team-create-submit'),
                onPressed: _busy.contains('create') ? null : _submitCreate,
                child: _busy.contains('create')
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(tr.team.createAction),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _taskCard(BuildContext context, TeamTask task) {
    final colors = Theme.of(context).colorScheme;
    final busy = _busy.contains('task-${task.id}');
    final primary = switch (task.status) {
      'pending' =>
        task.ready ? (tr.team.claimAction, 'claim') : null,
      'in_progress' => (tr.team.completeAction, 'complete'),
      'completed' => (tr.team.reopenAction, 'reopen'),
      _ => null,
    };
    final (primaryBg, primaryFg) = task.status == 'in_progress'
        ? (colors.primaryContainer, colors.onPrimaryContainer)
        : (colors.secondaryContainer, colors.onSecondaryContainer);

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
                    task.ownerName != null
                        ? tr.team.taskOwnerLine(task.ownerName!)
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
            const SizedBox(height: 6),
            Row(
              children: [
                if (primary != null && !busy)
                  FilledButton.tonal(
                    key: ValueKey('team-task-${task.id}-${primary.$2}'),
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryBg,
                      foregroundColor: primaryFg,
                    ),
                    onPressed: () => _runAction(
                      'task-${task.id}',
                      () => widget.store.updateTask(
                        task.id,
                        expectedRevision: task.revision,
                        action: primary.$2,
                      ),
                      conflictToast: tr.team.conflictToast,
                    ),
                    child: Text(primary.$1),
                  ),
                if (busy)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                const Spacer(),
                if (!busy)
                  PopupMenuButton<String>(
                    key: ValueKey('team-task-menu-${task.id}'),
                    tooltip: MaterialLocalizations.of(context)
                        .moreButtonTooltip,
                    onSelected: (action) {
                      switch (action) {
                        case 'edit':
                          _editTask(task);
                        case 'reassign':
                          _reassignTask(task);
                        case 'delete':
                          _confirmDelete(task);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(tr.team.editAction),
                      ),
                      PopupMenuItem(
                        value: 'reassign',
                        child: Text(tr.team.reassignAction),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(tr.team.deleteAction),
                      ),
                    ],
                  ),
              ],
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
