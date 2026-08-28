// Cordis 插件面板(W4):web ui-cordis 侧栏面板的移动端对齐。
//
// 组成:
// - CordisEntryRow:侧栏底部入口行(设置行上方;清单为空零渲染 = web
//   「all.length===0 → null」同款;徽标 = 待审批数)
// - CordisRailButton:折叠轨道底部的同义入口(Badge 同源)
// - showCordisPanel:底部弹层。待审批置顶(全插件跨会话),其余按
//   本会话/其他会话分组(web mine/theirs 同款);行内:状态 chip +
//   版本 chips(多版本时选目标)+ 运行/停止/删除 常显图标
// - CordisApprovalCard:审批卡(弹层与聊天交互卡区共用):拒绝/批准/
//   信任并批准(approveFutureVersions,web 双✓ 语义)
// - CordisApprovalToasts:新审批到达 → SnackBar「查看」打开面板
//   (web 面板自动弹开的移动端对应物;全局单例挂件)
//
// 移动端语义注记:批准 = 启动 Host 半;带 client 半的包停在「网页待挂」
// 状态,由任一打开的网页自动挂载 —— 面板如实展示,不伪造 client 激活。
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/cordis_store.dart';

// ── 侧栏入口 ─────────────────────────────────────────────────────────────

/// 侧栏底部「插件」入口行:清单为空零渲染(web 同款);徽标 = 待审批数。
class CordisEntryRow extends StatefulWidget {
  const CordisEntryRow({super.key, required this.store, this.onOpen});
  final CordisStoreView store;

  /// 打开面板(缺省自带 showCordisPanel;注入便于窄屏抽屉关闭等集成)。
  final VoidCallback? onOpen;

  @override
  State<CordisEntryRow> createState() => _CordisEntryRowState();
}

class _CordisEntryRowState extends State<CordisEntryRow> {
  StreamSubscription<CordisSnapshot>? _sub;
  CordisSnapshot _snap = const CordisSnapshot();

  @override
  void initState() {
    super.initState();
    _snap = widget.store.snapshot;
    _sub = widget.store.snapshots.listen((s) {
      if (mounted) setState(() => _snap = s);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_snap.hasContent) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: widget.onOpen ?? () => _openPanel(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Badge.count(
              count: _snap.approvalCount,
              isLabelVisible: _snap.approvalCount > 0,
              child: Icon(Icons.extension_outlined,
                  size: 20, color: colors.onSurfaceVariant),
            ),
            const SizedBox(width: 12),
            Text(tr.cordis.pluginsTitle, style: const TextStyle(fontSize: 14)),
            const Spacer(),
            if (_snap.runningCount > 0)
              Text(
                tr.cordis.runningCountShort(_snap.runningCount),
                style: TextStyle(
                  fontSize: 12,
                  color: colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _openPanel(BuildContext context) {
    showCordisPanel(context, store: widget.store);
  }
}

/// 折叠轨道(rail)底部入口图标:可见性与徽标同 CordisEntryRow。
class CordisRailButton extends StatefulWidget {
  const CordisRailButton({super.key, required this.store, this.onOpen});
  final CordisStoreView store;
  final VoidCallback? onOpen;

  @override
  State<CordisRailButton> createState() => _CordisRailButtonState();
}

class _CordisRailButtonState extends State<CordisRailButton> {
  StreamSubscription<CordisSnapshot>? _sub;
  CordisSnapshot _snap = const CordisSnapshot();

  @override
  void initState() {
    super.initState();
    _snap = widget.store.snapshot;
    _sub = widget.store.snapshots.listen((s) {
      if (mounted) setState(() => _snap = s);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_snap.hasContent) return const SizedBox.shrink();
    return IconButton(
      tooltip: tr.cordis.pluginsTitle,
      onPressed: widget.onOpen ?? () => showCordisPanel(context, store: widget.store),
      icon: Badge.count(
        count: _snap.approvalCount,
        isLabelVisible: _snap.approvalCount > 0,
        child: const Icon(Icons.extension_outlined, size: 20),
      ),
    );
  }
}

// ── 审批卡(弹层 + 聊天交互卡区共用) ────────────────────────────────────

/// 一条待审批的插件激活请求卡。
class CordisApprovalCard extends StatelessWidget {
  const CordisApprovalCard({
    super.key,
    required this.approval,
    required this.onApprove,
    required this.onDecline,
    this.busy = false,
  });

  final CordisApprovalRequest approval;
  final Future<void> Function(String requestId, {bool approveFutureVersions})
      onApprove;
  final Future<void> Function(String requestId) onDecline;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: colors.tertiaryContainer.withValues(alpha: .45),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.extension, size: 16, color: colors.tertiary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    approval.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: colors.tertiary.withValues(alpha: .18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tr.cordis.pendingApprovalChip,
                    style: TextStyle(fontSize: 10, color: colors.tertiary),
                  ),
                ),
              ],
            ),
            if (approval.purpose.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  approval.purpose,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                tr.cordis.approvalLine(
                  approval.pluginId,
                  approval.mode == 'update'
                      ? tr.cordis.approvalUpdateAction
                      : tr.cordis.approvalRunAction,
                ),
                style: TextStyle(
                  fontSize: 11,
                  color: colors.onSurfaceVariant.withValues(alpha: .8),
                ),
              ),
            ),
            const SizedBox(height: 4),
            if (busy)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else
              OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    key: ValueKey('cordis-decline-${approval.requestId}'),
                    onPressed: () => onDecline(approval.requestId),
                    child: Text(tr.cordis.declineAction),
                  ),
                  TextButton(
                    key: ValueKey('cordis-approve-trust-${approval.requestId}'),
                    onPressed: () =>
                        onApprove(approval.requestId, approveFutureVersions: true),
                    child: Text(tr.cordis.trustAndApprove),
                  ),
                  FilledButton.tonal(
                    key: ValueKey('cordis-approve-${approval.requestId}'),
                    onPressed: () =>
                        onApprove(approval.requestId, approveFutureVersions: false),
                    child: Text(tr.cordis.approveAction),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ── 弹层面板 ─────────────────────────────────────────────────────────────

/// 打开插件面板(底部弹层,约 82% 视口高;内容自滚)。
Future<void> showCordisPanel(
  BuildContext context, {
  required CordisStoreView store,
  String? currentSessionId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .82,
    ),
    builder: (context) => _CordisPanelBody(
      store: store,
      currentSessionId: currentSessionId,
    ),
  );
}

class _CordisPanelBody extends StatefulWidget {
  const _CordisPanelBody({required this.store, this.currentSessionId});
  final CordisStoreView store;
  final String? currentSessionId;

  @override
  State<_CordisPanelBody> createState() => _CordisPanelBodyState();
}

class _CordisPanelBodyState extends State<_CordisPanelBody> {
  StreamSubscription<CordisSnapshot>? _sub;
  CordisSnapshot _snap = const CordisSnapshot();

  /// 每插件选中的目标版本(缺省 = next → current → 最新定义)。
  final Map<String, String> _selectedPackage = {};

  /// 动作进行中(插件 id / 审批 requestId)。
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _snap = widget.store.snapshot;
    _sub = widget.store.snapshots.listen((s) {
      if (mounted) setState(() => _snap = s);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _runAction(String busyKey, Future<Object?> action()) async {
    if (_busy.contains(busyKey)) return;
    setState(() => _busy.add(busyKey));
    try {
      final result = await action();
      if (result is CordisActionResult && !result.ok && result.message != null) {
        _toast(result.message!);
      }
    } finally {
      if (mounted) setState(() => _busy.remove(busyKey));
    }
  }

  Future<void> _confirmRemove(CordisPluginRow row) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.cordis.removePluginTitle),
        content: Text(
          tr.cordis.removePluginBody(row.pluginId, row.packages.length),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tr.cordis.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(tr.cordis.removeAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _runAction(
      row.pluginId,
      () => widget.store.remove(row.pluginId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final approvals = _snap.approvals;
    final awaitingPluginIds =
        approvals.map((a) => a.pluginId).toSet();
    final rows = _snap.rows
        .where((r) =>
            !awaitingPluginIds.contains(r.pluginId) &&
            r.status != CordisPluginStatus.awaitingApproval)
        .toList();
    final mine = rows
        .where((r) => r.agentId == widget.currentSessionId)
        .toList();
    final theirs = rows
        .where((r) => r.agentId != widget.currentSessionId)
        .toList();

    return Column(
      children: [
        // 头部:标题 + 计数 + 刷新。
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  tr.cordis.pluginsTitle,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                tr.cordis.headerCounts(approvals.length, _snap.runningCount),
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
              IconButton(
                key: const ValueKey('cordis-refresh'),
                tooltip: tr.cordis.refreshTooltip,
                onPressed:
                    _busy.contains('refresh') ? null : () => _runAction('refresh', widget.store.refresh),
                icon: const Icon(Icons.refresh, size: 20),
              ),
            ],
          ),
        ),
        if (_snap.phase == CordisLoadPhase.degraded)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Row(
              children: [
                Icon(Icons.cloud_off_outlined,
                    size: 14, color: colors.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _snap.error ?? tr.cordis.fetchFailedFallback,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: _snap.phase == CordisLoadPhase.loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final a in approvals)
                      CordisApprovalCard(
                        key: ValueKey('cordis-approval-${a.requestId}'),
                        approval: a,
                        busy: _busy.contains(a.requestId),
                        onApprove: (requestId, {approveFutureVersions = false}) =>
                            _runAction(
                              requestId,
                              () => widget.store.approve(
                                requestId,
                                approveFutureVersions: approveFutureVersions,
                              ),
                            ),
                        onDecline: (requestId) => _runAction(
                          requestId,
                          () => widget.store.decline(requestId),
                        ),
                      ),
                    if (widget.currentSessionId != null && mine.isNotEmpty)
                      _sectionHeader(context, tr.cordis.sectionThisSession),
                    for (final row in mine) _pluginRow(context, row),
                    if (theirs.isNotEmpty)
                      _sectionHeader(
                        context,
                        widget.currentSessionId == null
                            ? tr.cordis.sectionAllPlugins
                            : tr.cordis.sectionOtherSessions,
                      ),
                    for (final row in theirs) _pluginRow(context, row),
                    if (approvals.isEmpty &&
                        mine.isEmpty &&
                        theirs.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            tr.cordis.emptyInventory,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 13,
                            ),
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
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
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

  Widget _pluginRow(BuildContext context, CordisPluginRow row) {
    final colors = Theme.of(context).colorScheme;
    final target = row.targetPackage(
        _selectedPackage[row.pluginId]);
    final targetId = target?.packageId;
    final busy = _busy.contains(row.pluginId);
    final isRunning = row.status == CordisPluginStatus.running ||
        row.status == CordisPluginStatus.clientPending ||
        row.status == CordisPluginStatus.starting;
    final isUpdate = row.currentPackageId != null &&
        targetId != null &&
        targetId != row.currentPackageId;
    final runLabel = isUpdate
        ? tr.cordis.updateAction
        : tr.cordis.runAction;
    final error = row.latestRun?.errorMessage;

    return Padding(
      key: ValueKey('cordis-row-${row.pluginId}'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  target?.name ?? row.pluginId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              _statusChip(context, row.status),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              target?.purpose.isNotEmpty == true
                  ? target!.purpose
                  : row.pluginId,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          if (row.agentId != widget.currentSessionId)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                tr.cordis.sessionOwnerLine(_shortId(row.agentId)),
                style: TextStyle(
                  fontSize: 11,
                  color: colors.onSurfaceVariant.withValues(alpha: .8),
                ),
              ),
            ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                error,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: colors.error),
              ),
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (row.packages.length > 1)
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final pkg in row.packages)
                        ChoiceChip(
                          label: Text(
                            pkg.name == row.pluginId ? pkg.packageId : pkg.name,
                            style: const TextStyle(fontSize: 11),
                          ),
                          selected: pkg.packageId == targetId,
                          visualDensity: VisualDensity.compact,
                          onSelected: busy
                              ? null
                              : (_) => setState(() =>
                                  _selectedPackage[row.pluginId] = pkg.packageId),
                        ),
                    ],
                  ),
                )
              else
                const Spacer(),
              if (busy)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else ...[
                IconButton(
                  key: ValueKey('cordis-run-${row.pluginId}'),
                  tooltip: runLabel,
                  onPressed: () => _runAction(
                    row.pluginId,
                    () => widget.store.run(
                      row.pluginId,
                      packageId: _selectedPackage[row.pluginId],
                    ),
                  ),
                  icon: Icon(
                    isUpdate ? Icons.swap_vert : Icons.play_arrow,
                    size: 20,
                  ),
                ),
                if (isRunning)
                  IconButton(
                    key: ValueKey('cordis-stop-${row.pluginId}'),
                    tooltip: tr.cordis.stopAction,
                    onPressed: () => _runAction(
                      row.pluginId,
                      () => widget.store.stop(row.pluginId),
                    ),
                    icon: const Icon(Icons.stop, size: 20),
                  ),
                IconButton(
                  key: ValueKey('cordis-remove-${row.pluginId}'),
                  tooltip: tr.cordis.removeAction,
                  onPressed: () => _confirmRemove(row),
                  icon: const Icon(Icons.delete_outline, size: 20),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip(BuildContext context, CordisPluginStatus status) {
    final colors = Theme.of(context).colorScheme;
    final (bg, fg) = switch (status) {
      CordisPluginStatus.awaitingApproval => (
          colors.tertiary.withValues(alpha: .18),
          colors.tertiary
        ),
      CordisPluginStatus.starting => (
          colors.secondaryContainer,
          colors.onSecondaryContainer
        ),
      CordisPluginStatus.running => (
          colors.primaryContainer,
          colors.onPrimaryContainer
        ),
      CordisPluginStatus.clientPending => (
          colors.tertiaryContainer,
          colors.onTertiaryContainer
        ),
      CordisPluginStatus.stopped => (
          colors.surfaceContainerHighest,
          colors.onSurfaceVariant
        ),
      CordisPluginStatus.failed => (colors.errorContainer, colors.onErrorContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        cordisStatusLabel(status),
        style: TextStyle(fontSize: 10, color: fg),
      ),
    );
  }
}

String _shortId(String id) =>
    id.length > 10 ? '${id.substring(0, 8)}…' : id;

// ── 新审批 toast(全局单例挂件,零尺寸) ─────────────────────────────────

/// 新审批到达 → SnackBar(查看 = 打开面板)。放 Scaffold 内一份即可。
class CordisApprovalToasts extends StatefulWidget {
  const CordisApprovalToasts({super.key, required this.store});
  final CordisStoreView store;

  @override
  State<CordisApprovalToasts> createState() => _CordisApprovalToastsState();
}

class _CordisApprovalToastsState extends State<CordisApprovalToasts> {
  StreamSubscription<CordisApprovalRequest>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.store.newApprovals.listen(_onArrival);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _onArrival(CordisApprovalRequest request) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(tr.cordis.approvalToast(request.name)),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: tr.cordis.viewAction,
            onPressed: () => showCordisPanel(context, store: widget.store),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
