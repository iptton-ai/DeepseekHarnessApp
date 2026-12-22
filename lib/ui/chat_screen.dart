// ChatScreen — 会话主界面(W1 集成:workspace 分组/单列侧栏(可切排序)+ 节点流 + jobs/subagent 入口 + 设置;
// <600dp 移动形态 = 抽屉侧栏,桌面 ≥600dp 保持双栏,见 PLAN「W1 集成规格」)。
// 只消费注入的 store 视图与 ChatViewModel,不含任何 socket/HTTP 逻辑。
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/credentials.dart';
import 'package:singleman/connection/host_info.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/attachments.dart';
import 'package:singleman/sessions/interactor_store.dart';
import 'package:singleman/sessions/job_store.dart';
import 'package:singleman/sessions/session_attention_store.dart';
import 'package:singleman/sessions/session_search_store.dart';
import 'package:singleman/sessions/settings_store.dart';
import 'package:singleman/sessions/subagent_store.dart';
import 'package:singleman/sessions/workspace_store.dart';
import 'package:singleman/sessions/attachment_fetch.dart';
import 'package:singleman/sessions/workspace_file_reader.dart';
import 'package:singleman/sessions/agent_preset_store.dart';
import 'package:singleman/sessions/command_store.dart';
import 'package:singleman/sessions/cordis_store.dart';
import 'package:singleman/sessions/directory_store.dart';
import 'package:singleman/sessions/draft_store.dart';
import 'package:singleman/sessions/goal_store.dart';
import 'package:singleman/sessions/pending_outbox.dart';
import 'package:singleman/sessions/team_store.dart';
import 'package:singleman/sessions/ui_prefs_store.dart';
import 'package:singleman/ui/chat_view_model.dart';
import 'package:singleman/ui/goal_skill_widgets.dart';
import 'package:singleman/ui/image_intake.dart';
import 'package:singleman/ui/retry_toast.dart';
import 'package:singleman/ui/stats_bar.dart';
import 'package:singleman/ui/command_menu_sheet.dart';
import 'package:singleman/ui/composer_pro.dart';
import 'package:singleman/ui/connection_notice.dart';
import 'package:singleman/ui/context_meter.dart';
import 'package:singleman/ui/directory_browse_sheet.dart';
import 'package:singleman/ui/file_viewer_page.dart';
import 'package:singleman/ui/link_launcher.dart';
import 'package:singleman/ui/message_selection.dart';
import 'package:singleman/ui/node_widgets.dart';
import 'package:singleman/sessions/theme_store.dart';
import 'package:singleman/ui/session_attention_dialog.dart';
import 'package:singleman/ui/session_state_dot.dart';
import 'package:singleman/ui/team_panel.dart';
import 'package:singleman/ui/trajectory_page.dart';
import 'package:singleman/ui/connect_config.dart';
import 'package:singleman/ui/cordis_panel.dart';
import 'package:singleman/wire/generated/wire_generated.dart';
import 'package:singleman/ui/interactor_widgets.dart';
import 'package:singleman/ui/jobs_sheet.dart';
import 'package:singleman/ui/settings_screen.dart';
import 'package:singleman/ui/subagent_catalog.dart';
import 'package:singleman/ui/todo_panel.dart';
import 'package:singleman/ui/workspace_browser.dart';
import 'package:singleman/ui/worktree_sheet.dart';

/// 当前选中会话所属工作区 id(无选中/未分组为 null)。
/// web workspaces.startSession() 无参时的继承语义由此实现。
String? _currentWorkspaceIdOf(
  ChatViewModel vm,
  WorkspaceStoreView? workspaces,
) {
  final sid = vm.selectedId;
  if (sid == null) return null;
  for (final ws in workspaces?.currentWorkspaces ?? const <WorkspaceView>[]) {
    if (ws.sessionIds.contains(sid)) return ws.workspaceId;
  }
  return null;
}

/// 会话操作回调束(M4:模型/搜索/fork/导出/重命名;main 注入)。
class SessionActions {
  const SessionActions({
    this.onPickModel,
    this.onLoadModelLabel,
    this.onRename,
    this.onFork,
    this.onExport,
  });
  final VoidCallback? onPickModel;

  /// 读当前会话模型显示名(composer 模型 chip;main 经 session.models 提供)。
  final Future<String?> Function(String sessionId)? onLoadModelLabel;
  final void Function(String sessionId, String title)? onRename;
  final void Function(String sessionId)? onFork;
  final void Function(String sessionId)? onExport;
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.vm,
    this.onNewSession,
    this.actions,
    this.workspaces,
    this.jobs,
    this.subagents,
    this.settings,
    this.scope,
    this.commands,
    this.agentPresets,
    this.directory,
    this.attachments,
    this.fileReader,
    this.draftStore,
    this.outbox,
    this.theme,
    this.onCancelSession,
    this.goals,
    this.onOpenPairing,
    this.hostStatus,
    this.hosts,
    this.onSwitchHost,
    this.onRemoveHost,
    this.onReconnect,
    this.deviceName,
    this.onSetDeviceName,
    this.attentionVibrator,
    this.cordis,
    this.team,
    this.onSessionSearch,
    this.imageIntake,
    this.imageLimits,
    this.selection,
  });
  final ChatViewModel vm;

  /// 多选控制器(R4):null = 由本 widget 自持一个兜底实例
  /// (main.dart 不注入也能用;注入方负责自己的生命周期)。
  final MessageSelectionController? selection;

  /// 会话草稿域(顶层全局单例注入,null = 功能关闭保持旧行为)。
  final DraftStore? draftStore;

  /// 离线发送排队域(可选;注入即启用断线时发送入队、恢复自动冲刷)。
  final PendingOutbox? outbox;

  /// 动态 Cordis 插件域(侧栏底部「插件」入口 + 审批卡;缺省零渲染)。
  final CordisStoreView? cordis;

  /// Agent Teams 域(标题栏「团队」入口 + 面板;缺省零渲染)。
  final TeamStoreView? team;

  /// 远端会话内容搜索(session.search;侧栏搜索合并远端命中行,
  /// web 侧栏 SearchResults 同构)。null = 关闭,仅本地标题匹配。
  final Future<SessionSearchValue> Function(String query)? onSessionSearch;

  /// composer 图片拾取器(M4;null = 「添加图片」按钮不渲染)。
  final ImageIntakeView? imageIntake;

  /// 宿主图片限额提供者(选中会话;null = 预检退化服务端权威)。
  final AttachmentLimits? Function(String? sessionId)? imageLimits;

  /// 移动端关注提醒振动器注入(测试用;缺省 HapticFeedback 脉冲串)。
  final AttentionVibrator? attentionVibrator;

  /// 新建会话;workspaceId 非空 = 归入该工作区,null = 未分组
  /// (web workspaces.startSession(workspaceId?) 语义)。
  final void Function(String? workspaceId)? onNewSession;
  final SessionActions? actions;

  // W1 域注入(均 optional:测试/过渡期可缺省)。
  final WorkspaceStoreView? workspaces;
  final JobStoreView? jobs;
  final SubagentStore? subagents;
  final SettingsStoreView? settings;
  final PrivilegeScope? scope;

  // W2 域注入。
  final CommandStoreView? commands;

  /// 工作模式域(Agent 预设;composer 上方行的第二个 chip)。
  final AgentPresetStoreView? agentPresets;
  final DirectoryBrowserView? directory;
  final AttachmentFetchView? attachments;

  /// 文件查看器下行(0.2.1 workspaceFiles/read;null = markdown 文件
  /// 链接与产出文件 chip 不进查看器,保持旧渲染行为)。
  final WorkspaceFileReadView? fileReader;

  // W3 域注入。
  final ThemeStoreView? theme;
  final void Function(String sessionId)? onCancelSession;

  /// A8 goal 域(GoalPanel 动作);缺席时面板只读展示。
  final GoalStore? goals;

  // M6/M6.1 远程连接:设置中心「连接」分区子菜单(入口在设置页内)。
  final VoidCallback? onOpenPairing;

  /// M6.4 宿主状态(设置页「已连接 <机器名>」行)。
  final ValueListenable<HostStatus>? hostStatus;
  final ValueListenable<String?>? deviceName;
  final Future<bool> Function(String)? onSetDeviceName;

  /// 方案 A 多主机:主机簿与切换/删除/重连(设置页「连接」分区)。
  final ValueListenable<HostBook>? hosts;
  final Future<void> Function(String hostId)? onSwitchHost;
  final Future<void> Function(String hostId)? onRemoveHost;
  final VoidCallback? onReconnect;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  /// 多选控制器兜底(main.dart 不注入时自持一份;注入方自理生命周期)。
  MessageSelectionController? _ownSelection;

  /// 生效的多选控制器:注入优先,否则用自持兜底。
  MessageSelectionController? get _selection =>
      widget.selection ?? _ownSelection;

  /// 最近一次驱动过入口热身的会话(见 [_syncEntryFocus])。
  String? _entryFocusSid;

  @override
  void initState() {
    super.initState();
    if (widget.selection == null) {
      // 辅助内容开关走设备级全局单例(设置页改动即时生效)。
      _ownSelection = MessageSelectionController(prefs: uiPrefsStore);
    }
    widget.vm.addListener(_onVmChanged);
    _syncEntryFocus();
  }

  @override
  void dispose() {
    widget.vm.removeListener(_onVmChanged);
    // 只释放自己 new 的那份;注入方负责自己的实例。
    _ownSelection?.dispose();
    super.dispose();
  }

  void _onVmChanged() => _syncEntryFocus();

  /// 会话切换 → 驱动「更多」弹层各行的证据来源:
  /// - team.setFocus:解析团队 root 并触发能力探测(原先由常驻的
  ///   TeamEntryButton.initState 驱动);
  /// - subagents.listChildren:子代理目录首拉(原先由常驻的
  ///   SubagentEntryButton.initState 驱动)。
  /// 入口收进弹层后这两步热身没有别的触发点,缺了会让团队/子代理行
  /// 永远等不到证据。两者在 store 内幂等,重复调用无副作用。
  void _syncEntryFocus() {
    final sid = widget.vm.selectedId;
    if (sid == _entryFocusSid) return;
    _entryFocusSid = sid;
    widget.team?.setFocus(sid);
    final subs = widget.subagents;
    if (subs == null || sid == null) return;
    unawaited(
      subs.listChildren(sid).then<void>(
        (_) {},
        // 入口热身失败不阻塞页头:弹层行仍可凭摘要流后代数出现,
        // 目录页里也有错误态与重试。
        onError: (Object e) => debugPrint('subagent list failed: $e'),
      ),
    );
  }

  /// 文件链接 / 产出文件 chip → 应用内文件查看器(2026-10-27)。
  /// [path] 相对当前会话工作区根(宿主按 workspaceFileScopeId 解析)
  /// 或绝对路径;[line] 为 #L 锚起始行。无选中会话/无查看器下行域时
  /// 静默忽略(入口本就不会出现:回调构造已带 reader 门控)。
  void _openSessionFile(String path, int? line) {
    final sid = widget.vm.selectedId;
    final reader = widget.fileReader;
    if (sid == null || reader == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FileViewerPage(
          reader: reader,
          sessionId: sid,
          path: path,
          initialLine: line,
        ),
      ),
    );
  }

  // 完整侧栏需要 292dp；在中等宽度强塞双栏会把对话区压到不足
  // 460dp。760dp 以下沿用抽屉，让分屏、小平板和大字号保持可用。
  static const _kWideBreakpoint = 760.0;

  /// 统一构造侧栏(宽屏注入 onCollapse;窄屏抽屉 closeOnSelect)。
  _Sidebar _sidebar({VoidCallback? onCollapse, bool closeOnSelect = false}) {
    return _Sidebar(
      vm: widget.vm,
      onNewSession: widget.onNewSession,
      actions: widget.actions,
      workspaces: widget.workspaces,
      settings: widget.settings,
      scope: widget.scope,
      directory: widget.directory,
      theme: widget.theme,
      cordis: widget.cordis,
      subagents: widget.subagents,
      onOpenPairing: widget.onOpenPairing,
      hostStatus: widget.hostStatus,
      deviceName: widget.deviceName,
      onSetDeviceName: widget.onSetDeviceName,
      hosts: widget.hosts,
      onSwitchHost: widget.onSwitchHost,
      onRemoveHost: widget.onRemoveHost,
      onReconnect: widget.onReconnect,
      onCollapse: onCollapse,
      closeOnSelect: closeOnSelect,
      onSessionSearch: widget.onSessionSearch,
    );
  }

  @override
  Widget build(BuildContext context) {
    // State 化后的本地别名:build 主体沿用既有「裸字段名」写法。
    final vm = widget.vm;
    final onNewSession = widget.onNewSession;
    final workspaces = widget.workspaces;
    final directory = widget.directory;
    final settings = widget.settings;
    final scope = widget.scope;
    final cordis = widget.cordis;
    final theme = widget.theme;
    final actions = widget.actions;
    final onOpenPairing = widget.onOpenPairing;
    final hostStatus = widget.hostStatus;
    final deviceName = widget.deviceName;
    final onSetDeviceName = widget.onSetDeviceName;
    final attentionVibrator = widget.attentionVibrator;
    final jobs = widget.jobs;
    final subagents = widget.subagents;
    final team = widget.team;
    final commands = widget.commands;
    final agentPresets = widget.agentPresets;
    final attachments = widget.attachments;
    final draftStore = widget.draftStore;
    final imageIntake = widget.imageIntake;
    final imageLimits = widget.imageLimits;
    final goals = widget.goals;
    final onCancelSession = widget.onCancelSession;
    final onReconnect = widget.onReconnect;
    final selection = _selection;
    return AnimatedBuilder(
      animation: vm,
      builder: (context, _) {
        // 标题行归属:窄屏顶部由 Scaffold AppBar 独占(菜单 + 新建
        // icon),pane 内 52dp 标题行仅宽屏渲染 —— 修复窄屏双标题栏
        // (用户实报:顶部出现两根标题栏,只留带菜单/新建 icon 那根)。
        Widget paneFor(bool showTitleRow) => _MessagePane(
          vm: vm,
          selection: selection,
          jobs: jobs,
          subagents: subagents,
          commands: commands,
          attachments: attachments,
          // 文件查看器回调(reader 缺席 = 入口保持旧行为)。
          onOpenFile: widget.fileReader == null ? null : _openSessionFile,
          imageIntake: imageIntake,
          imageLimits: imageLimits,
          draftStore: draftStore,
          outbox: widget.outbox,
          onCancelSession: onCancelSession,
          workspaces: workspaces,
          actions: actions,
          agentPresets: agentPresets,
          goals: goals,
          cordis: cordis,
          team: team,
          onNewSession: onNewSession,
          onReconnect: onReconnect,
          onApproval: (a, allow) async {
            final it = vm.interactor;
            if (it == null) {
              throw StateError(tr.chat.approvalChannelUnavailable);
            }
            try {
              final receipt = await it.respondApproval(
                a.rpcId,
                a.sessionId,
                a.approvalId,
                allow: allow,
              );
              if (receipt.late) {
                _toast(context, tr.chat.approvalLateProcessed);
              } else if (receipt.malformed) {
                _toast(context, tr.chat.approvalRejectedFormat);
              }
            } on Object catch (e) {
              _toast(context, tr.chat.approvalSendFailed(e));
              rethrow; // 让卡片恢复按钮并显示行内重试提示。
            }
          },
          onQuestion: (q, drafts) async {
            final it = vm.interactor;
            if (it == null) return tr.chat.questionChannelUnavailable;
            final err = it.validateQuestionAnswers(q, drafts);
            if (err != null) {
              return tr.chat.answerIncomplete(err);
            }
            final payload = drafts
                .map(
                  (d) => <String, dynamic>{
                    'id': d.questionId,
                    'selected': d.selected,
                    if (d.custom != null && d.custom!.isNotEmpty)
                      'custom': d.custom,
                  },
                )
                .toList();
            try {
              final receipt = await it.respondQuestions(
                q.rpcId,
                q.sessionId,
                payload,
              );
              if (receipt.late) return tr.chat.questionLateProcessed;
              if (receipt.malformed) return tr.chat.answerRejectedFormat;
              return null;
            } on Object catch (e) {
              return tr.chat.answerSendFailed(e);
            }
          },
          // 队列动作(session.updateQueue):移除/插话。插话的
          // steer-unavailable / queue-item-not-found 是合法竞态结果
          // (轮次刚结束/项刚被 claim),web 同款静默收敛不报错。
          onQueueRemove: (item) {
            final it = vm.interactor;
            final sid = vm.selectedId;
            final id = QueueDock.itemIdOf(item);
            if (it == null || sid == null || id == null) return;
            unawaited(
              it
                  .removeQueueItem(sid, id)
                  .then(
                    (_) {},
                    onError: (Object e) => _toast(context, tr.chat.queueRemoveFailed),
                  ),
            );
          },
          onQueueSteer: (item) {
            final it = vm.interactor;
            final sid = vm.selectedId;
            final id = QueueDock.itemIdOf(item);
            if (it == null || sid == null || id == null) return;
            unawaited(
              it
                  .steerQueueItem(sid, id)
                  .then(
                    (_) {},
                    onError: (Object e) {
                      final code = e is RpcBusinessError
                          ? e.error.toJson()['code']
                          : null;
                      if (code == 'steer-unavailable' ||
                          code == 'queue-item-not-found') {
                        return; // 竞态:轮次已结束或消息已开始发送,静默。
                      }
                      _toast(context, tr.chat.steerApplyFailed);
                    },
                  ),
            );
          },
          showTitleRow: showTitleRow,
        );
        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= _kWideBreakpoint;
            if (wide) {
              // 宽屏:侧栏支持最小化(_SidebarHost 292dp ↔ 56dp 轨道,参考
              // web ui-sidebar 折叠控件 + ui-layout COLLAPSED 56)。
              // 宽屏不振动不弹窗(watcher enabled:false):侧栏状态点已足。
              return SessionAttentionWatcher(
                vm: vm,
                enabled: false,
                vibrator: attentionVibrator,
                child: Scaffold(
                  body: Row(
                    children: [
                      Builder(
                        builder: (railContext) => _SidebarHost(
                          sidebarBuilder: (onCollapse) =>
                              _sidebar(onCollapse: onCollapse),
                          railBuilder: (onExpand) => _SidebarRail(
                            onExpand: onExpand,
                            // 轨道「+」:在当前选中会话的工作区新建
                            // (web rail New Session 继承语义)。
                            onNewSession: onNewSession == null
                                ? null
                                : () => onNewSession(
                                    _currentWorkspaceIdOf(vm, workspaces),
                                  ),
                            onNewWorkspace:
                                workspaces != null && directory != null
                                ? () => showDirectoryBrowseSheet(
                                    railContext,
                                    store: directory,
                                    onConfirm: (path) async {
                                      Future<void> run() =>
                                          workspaces.create(path);
                                      try {
                                        await run();
                                      } on Object catch (e) {
                                        debugPrint(
                                          'workspace create failed: ' +
                                              e.toString(),
                                        );
                                        // 失败必须可见(断网中途等),
                                        // 重试重发同一 path。
                                        showActionErrorSnackBar(
                                          railContext,
                                          e,
                                          onRetry: run,
                                        );
                                      }
                                    },
                                  )
                                : null,
                            cordisEntry: cordis == null
                                ? null
                                : CordisRailButton(store: cordis),
                            settingsEntry: settings != null && scope != null
                                ? IconButton(
                                    tooltip: tr.chat.settingsTooltip,
                                    icon: const Icon(
                                      Icons.settings_outlined,
                                      size: 20,
                                    ),
                                    onPressed: () => showSettingsHub(
                                      context,
                                      store: settings,
                                      scope: scope,
                                      onPickModel: actions?.onPickModel == null
                                          ? null
                                          : () {
                                              // 与侧栏设置行一致:未选会话可感知提示。
                                              if (vm.selectedId == null) {
                                                _toast(context, tr.chat.selectSessionFirst);
                                                return;
                                              }
                                              actions!.onPickModel!();
                                            },
                                      onOpenPairing: onOpenPairing,
                                      hostStatus: hostStatus,
                                      deviceName: deviceName,
                                      onSetDeviceName: onSetDeviceName,
                                      theme: theme,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      // 宽屏形态无 AppBar:Scaffold 不消费顶部安全区,内容
                      // pane 必须显式避让状态栏/刘海(侧栏各形态自带 SafeArea;
                      // 背景装饰仍全幅绘制,仅内容下移)。
                      Expanded(
                        child: _ConversationBackdrop(
                          child: SafeArea(bottom: false, child: paneFor(true)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            // 移动形态(<600dp):侧栏进抽屉,消息 pane 全屏。非当前会话的
            // 审批/问答到达 → 振动 3 秒 + 唯一聚合弹窗(watcher)。
            return SessionAttentionWatcher(
              vm: vm,
              enabled: true,
              vibrator: attentionVibrator,
              child: Scaffold(
                appBar: AppBar(
                  // 标题栏 = 会话标题 + preset + 上下文占用环(用户诉求:
                  // 替代品牌名;连接状态仍在抽屉侧栏头部可察)。
                  title: SessionHeaderTitle(
                    title: _selectedSessionTitle(vm),
                    vm: vm,
                    presets: agentPresets,
                  ),
                  actions: [
                    // R6:动作簇收进单个「更多」入口(弹层内按证据列行)。
                    ..._sessionTitleActions(
                      context,
                      vm: vm,
                      sid: vm.selectedId,
                      jobs: jobs,
                      subagents: subagents,
                      team: team,
                      selection: selection,
                    ),
                    if (onNewSession != null)
                      IconButton(
                        tooltip: tr.chat.newSessionTooltip,
                        // AppBar「+」同样继承当前选中会话的工作区(web 语义)。
                        onPressed: () => onNewSession(
                          _currentWorkspaceIdOf(vm, workspaces),
                        ),
                        icon: const Icon(Icons.add),
                      ),
                  ],
                  leading: Builder(
                    builder: (context) {
                      return IconButton(
                        tooltip: tr.chat.sessionListTooltip,
                        onPressed: () => Scaffold.of(context).openDrawer(),
                        icon: const Icon(Icons.menu),
                      );
                    },
                  ),
                ),
                // 窄屏抽屉:closeOnSelect = 选中/新建会话后自动收起抽屉。
                drawer: Drawer(
                  width: 320,
                  child: SafeArea(child: _sidebar(closeOnSelect: true)),
                ),
                body: _ConversationBackdrop(child: paneFor(false)),
              ),
            );
          },
        );
      },
    );
  }
}

/// 宽屏侧栏宿主(参考 web ui-sidebar 折叠控件 + ui-layout COLLAPSED 56):
/// 持有折叠态,展开 292dp ↔ 折叠 56dp 图标轨道;宽度/透明度交叉动画,
/// 展开内容冻结原宽淡出、容器裁剪(与 web 150ms 折叠动画语义一致)。
class _SidebarHost extends StatefulWidget {
  const _SidebarHost({required this.sidebarBuilder, required this.railBuilder});

  final Widget Function(VoidCallback onCollapse) sidebarBuilder;
  final Widget Function(VoidCallback onExpand) railBuilder;

  @override
  State<_SidebarHost> createState() => _SidebarHostState();
}

class _SidebarHostState extends State<_SidebarHost> {
  static const _kAnim = Duration(milliseconds: 160);
  static const _kExpandedWidth = 292.0;
  static const _kRailWidth = 56.0;

  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final toggle = () => setState(() => _collapsed = !_collapsed);
    return AnimatedContainer(
      key: const ValueKey('wide-sidebar-pane'),
      duration: _kAnim,
      curve: Curves.easeOutCubic,
      width: _collapsed ? _kRailWidth : _kExpandedWidth,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(color: colors.surfaceContainerLow),
      child: Stack(
        children: [
          // 展开态:内容冻结 292dp 宽,折叠时淡出并让出指针。
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _collapsed,
              child: AnimatedOpacity(
                duration: _kAnim,
                opacity: _collapsed ? 0 : 1,
                child: OverflowBox(
                  minWidth: _kExpandedWidth,
                  maxWidth: _kExpandedWidth,
                  alignment: Alignment.centerLeft,
                  child: widget.sidebarBuilder(toggle),
                ),
              ),
            ),
          ),
          // 折叠态:56dp 图标轨道。
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_collapsed,
              child: AnimatedOpacity(
                duration: _kAnim,
                opacity: _collapsed ? 1 : 0,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: widget.railBuilder(toggle),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 折叠轨道(56dp):品牌 / 展开侧栏 / 新建会话(当前工作区)/
/// 新建工作区 竖排;底部设置图标(web rail 四控件同构)。
class _SidebarRail extends StatelessWidget {
  const _SidebarRail({
    this.onExpand,
    this.onNewSession,
    this.onNewWorkspace,
    this.settingsEntry,
    this.cordisEntry,
  });

  final VoidCallback? onExpand;

  /// 新建会话:在当前选中会话的工作区新建(集成方解析后传入)。
  final VoidCallback? onNewSession;

  /// 新建工作区(应用内目录浏览 → workspaces.create)。
  final VoidCallback? onNewWorkspace;
  final Widget? settingsEntry;

  /// 插件入口(可见性由 CordisRailButton 自理:清单空零渲染)。
  final Widget? cordisEntry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          border: Border(
            right: BorderSide(
              color: colors.outlineVariant.withValues(alpha: .28),
            ),
          ),
        ),
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 16, 0, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: _BrandMark(size: 30)),
                    IconButton(
                      tooltip: tr.chat.expandSidebarTooltip,
                      onPressed: onExpand,
                      icon: const _PanelExpandIcon(),
                    ),
                    IconButton(
                      tooltip: tr.chat.newSessionHereTooltip,
                      onPressed: onNewSession,
                      icon: const Icon(Icons.add, size: 20),
                    ),
                    if (onNewWorkspace != null)
                      IconButton(
                        tooltip: tr.chat.newWorkspaceTooltip,
                        onPressed: onNewWorkspace,
                        icon: const Icon(
                          Icons.create_new_folder_outlined,
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            if (cordisEntry != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: cordisEntry,
              ),
            if (settingsEntry != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: settingsEntry,
              ),
            const SafeArea(top: false, child: SizedBox(height: 10)),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatefulWidget {
  const _Sidebar({
    required this.vm,
    this.onNewSession,
    this.actions,
    this.workspaces,
    this.settings,
    this.scope,
    this.directory,
    this.theme,
    this.subagents,
    this.onOpenPairing,
    this.hostStatus,
    this.hosts,
    this.onSwitchHost,
    this.onRemoveHost,
    this.onReconnect,
    this.onCollapse,
    this.deviceName,
    this.onSetDeviceName,
    this.cordis,
    this.closeOnSelect = false,
    this.onSessionSearch,
  });
  final ChatViewModel vm;

  /// 子代理域(会话行「N 个子代理运行中」徽标;null = 徽标不渲染)。
  final SubagentStoreView? subagents;

  /// 动态 Cordis 插件域(底部「插件」入口行;清单空零渲染)。
  final CordisStoreView? cordis;

  /// 新建会话;workspaceId 非空 = 归入该工作区,null = 未分组
  /// (web workspaces.startSession(workspaceId?) 语义)。
  final void Function(String? workspaceId)? onNewSession;
  final SessionActions? actions;
  final WorkspaceStoreView? workspaces;
  final SettingsStoreView? settings;
  final PrivilegeScope? scope;
  final DirectoryBrowserView? directory;
  final ThemeStoreView? theme;
  final VoidCallback? onOpenPairing;
  final ValueListenable<HostStatus>? hostStatus;
  final ValueListenable<String?>? deviceName;
  final Future<bool> Function(String)? onSetDeviceName;

  /// 方案 A 多主机:主机簿与切换/删除/重连(设置页「连接」分区)。
  final ValueListenable<HostBook>? hosts;
  final Future<void> Function(String hostId)? onSwitchHost;
  final Future<void> Function(String hostId)? onRemoveHost;
  final VoidCallback? onReconnect;

  /// 折叠侧栏(仅宽屏注入;null = 当前形态无折叠控件可示)。
  final VoidCallback? onCollapse;

  /// 窄屏抽屉模式:选中/新建会话后自动 pop 抽屉(参考 web 切会话即
  /// 回主界面;宽屏常驻形态恒为 false)。
  final bool closeOnSelect;

  /// 远端会话内容搜索(session.search);null = 仅本地匹配。
  final Future<SessionSearchValue> Function(String query)? onSessionSearch;

  @override
  State<_Sidebar> createState() => _SidebarState();
}

class _SidebarState extends State<_Sidebar> {
  final _searchController = TextEditingController();
  String _query = '';

  /// 远端内容搜索域(onSessionSearch 注入时创建;_query 变化驱动)。
  SessionSearchStore? _remoteSearch;

  /// 搜索框展开态:展开时输入框占工具区全行,其余工具按钮让位
  /// (web 区头 searchExpanded 同款语义)。
  bool _searchOpen = false;

  /// 视图模式(web WorkspaceViewStore 复刻,默认与 web 一致:
  /// 按工作区分组 + 最近更新优先)。经侧栏视图状态记忆跨抽屉开合持久
  /// (同代 store 键控,切主机整代重装自然回落默认)。
  WorkspaceGroupMode _groupMode = WorkspaceGroupMode.workspace;
  WorkspaceOrderMode _orderMode = WorkspaceOrderMode.updated;

  /// 该代的侧栏视图状态记忆;workspaces 缺席(纯扁平回退)时为 null,
  /// 各状态退化为进程内 ephemeral。
  SidebarViewMemory? get _viewMemory => widget.workspaces == null
      ? null
      : sidebarViewMemoryOf(widget.workspaces!);

  @override
  void initState() {
    super.initState();
    final fn = widget.onSessionSearch;
    if (fn != null) {
      _remoteSearch = SessionSearchStore(search: fn)
        ..state.addListener(() {
          if (mounted) setState(() {});
        });
    }
    final mem = _viewMemory;
    if (mem != null) {
      _groupMode = mem.groupMode;
      _orderMode = mem.orderMode;
      _searchOpen = mem.searchOpen;
      _query = mem.query;
      if (_query.isNotEmpty) {
        _searchController.text = _query;
        // 种回非空查询时补发一次远端搜索(State 随抽屉卸载而亡,store
        // 不会自动重放;250ms 防抖内合并)。
        _remoteSearch?.search(_query);
      }
    }
  }

  @override
  void dispose() {
    _remoteSearch?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// 选中会话;窄屏抽屉形态随即收起抽屉(closeOnSelect)。
  void _selectSession(String sessionId) {
    widget.vm.select(sessionId);
    _closeIfDrawer();
  }

  /// 新建会话;窄屏抽屉形态随即收起抽屉。
  /// [workspaceId] 非空 = 归入该工作区(组头「+」);null = 继承当前
  /// 选中会话的工作区,再退到未分组(web startSession 继承语义)。
  void _startNewSession([String? workspaceId]) {
    final cb = widget.onNewSession;
    if (cb == null) return;
    cb(workspaceId ?? _currentWorkspaceIdOf(widget.vm, widget.workspaces));
    _closeIfDrawer();
  }

  void _closeIfDrawer() {
    if (!widget.closeOnSelect) return;
    Navigator.of(context).maybePop();
  }

  List<SessionSummary> get _visible {
    // web sessionVisible:blank 会话仅当前选中那条可见,其余隐藏;
    // 默认按最后更新时间倒序(最新在最上面,sessionRecencyCompare)。
    final base =
        widget.vm.sessions
            .where((s) => !s.blank || s.sessionId == widget.vm.selectedId)
            .toList()
          ..sort(sessionRecencyCompare);
    if (_query.isEmpty) return base;
    final q = _query.toLowerCase();
    return base
        .where(
          (s) =>
              s.sessionId.toLowerCase().contains(q) ||
              (s.cwd ?? '').toLowerCase().contains(q) ||
              sessionDisplayTitle(s).toLowerCase().contains(q),
        )
        .toList();
  }

  void _onQueryChanged(String v) {
    setState(() => _query = v);
    _viewMemory?.query = v;
    // 远端内容搜索(web 250ms 防抖 + 代际守卫在 store 内)。
    _remoteSearch?.search(v);
  }

  /// 当前生效的远端搜索态(仅 query 非空时消费;回包 query 与当前
  /// 不一致时不消费 items,防御陈旧回包)。
  SessionSearchState? get _remoteState {
    final store = _remoteSearch;
    if (store == null) return null;
    final s = store.state.value;
    if (_query.trim().isEmpty) return null;
    if (s.status == SessionSearchStatus.ready && s.query != _query.trim()) {
      return null;
    }
    return s;
  }

  /// 搜索态合并产物:snippet 表 + 远端补充行(本地匹配之外、摘要可解析
  /// 的远端命中;孤儿 sessionId 跳过 —— web 同款保守行为)。
  (Map<String, String>, List<SessionSummary>) _remoteMerges(
    Set<String> localIds,
  ) {
    final s = _remoteState;
    if (s == null || s.status != SessionSearchStatus.ready) {
      return (const <String, String>{}, const <SessionSummary>[]);
    }
    final snippets = <String, String>{};
    final extras = <SessionSummary>[];
    final byId = <String, SessionSummary>{
      for (final sum in widget.vm.sessions) sum.sessionId: sum,
    };
    for (final item in s.items) {
      snippets[item.sessionId] = item.snippet;
      if (localIds.contains(item.sessionId)) continue;
      final sum = byId[item.sessionId];
      if (sum == null || sum.blank || sum.origin == 'subagent') continue;
      localIds.add(item.sessionId);
      extras.add(sum);
    }
    return (snippets, extras);
  }

  /// 搜索状态行(loading/error/hasMore;小字 onSurfaceVariant)。
  /// error 行可点按 = 手动重试(即时重发当前 query,不走防抖)。
  Widget? _searchStatusLine() {
    final s = _remoteState;
    if (s == null) return null;
    final colors = Theme.of(context).colorScheme;
    String? text;
    if (s.status == SessionSearchStatus.loading) {
      text = tr.chat.searchingStatus;
    } else if (s.status == SessionSearchStatus.error) {
      text = tr.chat.remoteSearchUnavailable;
    } else if (s.status == SessionSearchStatus.ready && s.hasMore) {
      text = tr.chat.searchResultLimit(s.items.length);
    }
    if (text == null) return null;
    final key = switch (s.status) {
      SessionSearchStatus.loading => ValueKey('search-status'),
      SessionSearchStatus.error => ValueKey('search-error'),
      _ => ValueKey('search-more'),
    };
    final body = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
    );
    return Padding(
      key: key,
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
      child: s.status == SessionSearchStatus.error
          ? Semantics(
              button: true,
              child: InkWell(
                key: const ValueKey('search-error-retry'),
                onTap: () => _remoteSearch?.retry(),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.refresh,
                        size: 13,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Flexible(child: body),
                    ],
                  ),
                ),
              ),
            )
          : body,
    );
  }

  /// 扁平回退路径 subtitle:远端 snippet 优先,否则相对时间。
  Widget _legacySubtitle(SessionSummary s, Map<String, String> snippets) {
    final snippet = snippets[s.sessionId];
    if (snippet != null && snippet.isNotEmpty) {
      return Text(
        snippet,
        key: ValueKey('search-snippet-' + s.sessionId),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }
    return Text(
      sessionRelativeTime(s.updatedAt),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    // 远端内容搜索合并(搜索态):本地匹配在前,远端命中补充在后
    // (web deriveSearchResults 同构;去重靠 sessionId 集合)。
    final localIds = <String>{for (final s in visible) s.sessionId};
    final (snippets, extras) = _remoteMerges(localIds);
    final legacyRows = <SessionSummary>[...visible, ...extras];
    final statusLine = _searchStatusLine();
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 292,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          border: Border(
            right: BorderSide(
              color: colors.outlineVariant.withValues(alpha: .28),
            ),
          ),
        ),
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 12, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const _BrandMark(),
                        const SizedBox(width: 10),
                        // 标题块:有主机簿 = 主机切换下拉(显示当前宿主,
                        // 点开列出全部已配对主机);无簿(桌面 loopback
                        // 零凭证)保持静态「DshAPP / AI 工作台」。
                        Expanded(child: _sidebarTitle()),
                        const SizedBox(width: 6),
                        // 连接状态徽标上移头部(原 gen1 徽标独占一行浪费空间;
                        // ready 态显示「已连接」,诊断代际收进 tooltip)。
                        _PhaseBadge(vm: widget.vm),
                        if (widget.onCollapse != null)
                          IconButton(
                            tooltip: tr.chat.collapseSidebarTooltip,
                            onPressed: widget.onCollapse,
                            icon: const _PanelCollapseIcon(),
                          )
                        else if (widget.closeOnSelect)
                          // 窄屏抽屉形态:顶部右上角同样给「收起」
                          // (用户诉求;收起 = 关抽屉,与宽屏控件同图标)。
                          IconButton(
                            tooltip: tr.chat.collapseSidebarTooltip,
                            onPressed: _closeIfDrawer,
                            icon: const _PanelCollapseIcon(),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // 工具区一行(web 区头复刻):搜索/排序方式/分组方式/
                    // 添加工作区并列;搜索展开后输入框占全行。
                    _sidebarToolbar(),
                  ],
                ),
              ),
            ),
            if (widget.vm.phase == ConnectionPhase.down &&
                widget.vm.failureReason != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                child: Text(
                  tr.chat.disconnectReason(
                    widget.vm.failureReason!.length > 120
                        ? widget.vm.failureReason!.substring(0, 120) + '…'
                        : widget.vm.failureReason!,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            const Divider(height: 1),
            // W1:workspace 分组浏览器(注入存在时显示;替代纯扁平列表的分组语义)。
            // loading = 连接未就绪:刚整代重装(切主机)/ 首启连接窗口里列表
            // 尚无数据 → 浏览器内部显示加载态;已有数据(同主机重连)照常
            // 显示旧列表,不闪空。
            if (widget.workspaces != null)
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: WorkspaceBrowser(
                        store: widget.workspaces!,
                        sessionStream: widget.vm.summaries,
                        initialSessions: widget.vm.sessions,
                        selectedSessionId: widget.vm.selectedId,
                        attention: widget.vm.attention,
                        query: _query,
                        groupMode: _groupMode,
                        orderMode: _orderMode,
                        // loading 只表示「连接建立中」;down(断网退避重试中)
                        // 单独传 —— 空列表时浏览器显示错误态 + 立即重连,
                        // 而非无限转圈(已有数据则照常显示旧列表)。
                        loading:
                            widget.vm.phase == ConnectionPhase.connecting,
                        disconnected:
                            widget.vm.phase == ConnectionPhase.down,
                        onReconnect: widget.onReconnect,
                        // 远端内容搜索合并(web SearchResults 本地匹配 +
                        // 远端补充):snippet 命中行 subtitle 优先,补充行
                        // 追加在本地匹配之后(去重/归档/blank 过滤在浏览器)。
                        searchSnippets: snippets,
                        extraSessions: extras,
                        // 运行中子代理徽标(web 状态 chip 等价物):descendants
                        // 血统聚合计数映射为 sessionId→runningCount。
                        subagentRunningCounts: widget.subagents?.descendants
                            .map(
                              (m) => <String, int>{
                                for (final e in m.entries)
                                  e.key: e.value.runningCount,
                              },
                            ),
                        initialSubagentRunningCounts: <String, int>{
                          for (final e
                              in (widget.subagents?.currentDescendants ??
                                      const <String, SubagentDescendants>{})
                                  .entries)
                            e.key: e.value.runningCount,
                        },
                        callbacks: WorkspaceBrowserCallbacks(
                          onSelectSession: _selectSession,
                          // 组头「+」显式带组 id;未分组桶为 null(继承当前工作区)。
                          onNewSession: (wsId) => _startNewSession(wsId),
                          onRenameSession: (id, title) =>
                              widget.actions?.onRename?.call(id, title),
                          onFork: (id) => widget.actions?.onFork?.call(id),
                          // 归档(web onSessionArchive 同款):非破坏性、
                          // 免确认直接提交;行在 archived 集回带(响应/
                          // changed 帧)后消失。失败必须可见 + 可重试。
                          onArchive: widget.workspaces == null
                              ? null
                              : (id) {
                                  Future<void> run() =>
                                      widget.workspaces!.archiveSession(id);
                                  unawaited(
                                    run().then(
                                      (_) {},
                                      onError: (Object e) {
                                        debugPrint(
                                          'session archive rejected: ' +
                                              e.toString(),
                                        );
                                        showActionErrorSnackBar(
                                          context,
                                          e,
                                          onRetry: run,
                                        );
                                      },
                                    ),
                                  );
                                },
                          // 手动排序落盘:真实工作区账号才到这里(未分组/单列表
                          // 在浏览器内本地生效);失败仅告警,store 广播收敛。
                          onReorderSession: widget.workspaces == null
                              ? null
                              : (wsId, sessionId, beforeSessionId) => widget
                                    .workspaces!
                                    .insertSessionBefore(
                                      wsId,
                                      sessionId,
                                      beforeSessionId: beforeSessionId,
                                    )
                                    .then((_) {}),
                          // 工作区分组排序落盘(web 组头拖拽 insertWorkspaceBefore
                          // 对应物);失败仅告警,store 广播收敛回真实顺序。
                          onReorderWorkspace: widget.workspaces == null
                              ? null
                              : (wsId, beforeWsId) => widget.workspaces!
                                    .insertBefore(
                                      wsId,
                                      beforeWorkspaceId: beforeWsId,
                                    )
                                    .then((_) {}),
                        ),
                      ),
                    ),
                    if (statusLine != null) statusLine,
                  ],
                ),
              ),
            if (widget.workspaces == null)
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: legacyRows.isEmpty
                          ? (widget.vm.phase == ConnectionPhase.down
                              ? SessionListLoadError(
                                  onReconnect: widget.onReconnect)
                              : widget.vm.phase != ConnectionPhase.ready
                                  ? const SessionListLoading()
                                  : _SidebarEmptyState(
                                      hasQuery: _query.isNotEmpty,
                                    ))
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                              itemCount: legacyRows.length,
                              itemBuilder: (context, i) {
                                final s = legacyRows[i];
                                final selected =
                                    s.sessionId == widget.vm.selectedId;
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  minVerticalPadding: 7,
                                  selected: selected,
                                  // 与 WorkspaceBrowser 会话行一致:无专门图标,
                                  // 18dp 槽内状态点(running 像素追逐/待输入/
                                  // 错误/未读)。
                                  leading: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: Center(
                                      child: SessionStateDot(
                                        status:
                                            widget.vm.attention?.statusOf(
                                              s.sessionId,
                                            ) ??
                                            (s.running
                                                ? SessionRowStatus.running
                                                : SessionRowStatus.idle),
                                      ),
                                    ),
                                  ),
                                  // 标题 = web displayTitle 链:projections title
                                  // → 工作区目录名 → 原始 id;blank 显示「新会话」。
                                  title: Text(
                                    sessionDisplayTitle(s),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  // 相对时间槽仅非 blank(web !row.blank &&
                                  // timeLabel);远端搜索命中 snippet 优先
                                  // (maxLines 2 小字,web SearchResults 同款)。
                                  subtitle: s.blank
                                      ? null
                                      : _legacySubtitle(s, snippets),
                                  onTap: () => _selectSession(s.sessionId),
                                  // 操作菜单仅非 blank(web !row.blank && rowActions)。
                                  trailing: !s.blank && _hasActions()
                                      ? PopupMenuButton<String>(
                                          icon: const Icon(
                                            Icons.more_vert,
                                            size: 16,
                                          ),
                                          itemBuilder: (context) => [
                                            if (widget.actions?.onRename !=
                                                null)
                                              PopupMenuItem(
                                                value: 'rename',
                                                child: Text(tr.chat.renameAction),
                                              ),
                                            if (widget.actions?.onFork != null)
                                              PopupMenuItem(
                                                value: 'fork',
                                                child: Text(tr.chat.forkHereAction),
                                              ),
                                            if (widget.actions?.onExport !=
                                                null)
                                              PopupMenuItem(
                                                value: 'export',
                                                child: Text(tr.chat.exportZipAction),
                                              ),
                                          ],
                                          onSelected: (v) =>
                                              _onMenu(v, s.sessionId),
                                        )
                                      : null,
                                );
                              },
                            ),
                    ),
                    if (statusLine != null) statusLine,
                  ],
                ),
              ),
            // 底部 footer(对应 web sidebar.footer):插件入口(web 左下
            // 角 Cordis 面板入口对齐;清单为空零渲染)+ 设置中心(常驻
            // 不门控):模型选择/发起配对/主题等全部作为子菜单收入设置页;
            // 特权分区(提供方/通用)在页内按 PrivilegeScope 隐藏 ——
            // 手机形态必须能进设置配对。
            if (widget.cordis != null ||
                (widget.settings != null && widget.scope != null)) ...[
              const Divider(height: 1),
              if (widget.cordis != null)
                CordisEntryRow(
                  store: widget.cordis!,
                  onOpen: () {
                    // 抽屉形态:先收抽屉再开弹层(与选中会话同款纪律)。
                    if (widget.closeOnSelect) {
                      Navigator.of(context).maybePop();
                    }
                    showCordisPanel(
                      context,
                      store: widget.cordis!,
                      currentSessionId: widget.vm.selectedId,
                    );
                  },
                ),
              if (widget.settings != null && widget.scope != null)
                SettingsEntryButton(
                  scope: widget.scope!,
                  store: widget.settings!,
                  onPickModel: widget.actions?.onPickModel == null
                      ? null
                      : () {
                          // 模型选择针对当前会话;未选会话给出可感知提示
                          // 而非静默无效。
                          if (widget.vm.selectedId == null) {
                            _toast(context, tr.chat.selectSessionFirst);
                            return;
                          }
                          widget.actions!.onPickModel!();
                        },
                  onOpenPairing: widget.onOpenPairing,
                  hostStatus: widget.hostStatus,
                  deviceName: widget.deviceName,
                  onSetDeviceName: widget.onSetDeviceName,
                  hosts: widget.hosts,
                  onSwitchHost: widget.onSwitchHost,
                  onRemoveHost: widget.onRemoveHost,
                  onReconnect: widget.onReconnect,
                  theme: widget.theme,
                ),
            ],
          ],
        ),
      ),
    );
  }

  bool _hasActions() =>
      widget.actions?.onRename != null ||
      widget.actions?.onFork != null ||
      widget.actions?.onExport != null;

  /// 头部标题块:主机簿非空 → 切换下拉;否则静态品牌文案。
  Widget _sidebarTitle() {
    final hosts = widget.hosts;
    if (hosts == null || hosts.value.active == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DshAPP',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 2),
          Text(tr.chat.brandSubtitle, style: TextStyle(fontSize: 11)),
        ],
      );
    }
    // 标签只由簿驱动(与菜单勾选态同源同拍):连接层的实时机器名属于
    // 旧代连接,簿翻转而整代重装未落地的一瞬会显示成旧宿主 —— 设置页
    // 活动行才承载实时机器名。
    return ValueListenableBuilder<HostBook>(
      valueListenable: hosts,
      builder: (context, book, _) => _HostSwitcher(
        book: book,
        onSwitchHost: widget.onSwitchHost,
        onOpenPairing: widget.onOpenPairing,
      ),
    );
  }

  /// 工具区(web 区头复刻):搜索 / 排序方式 / 分组方式 / 添加工作区
  /// 并列一行;搜索展开时输入框占全行,其余按钮让位(web sectionHeader:
  /// searchExpanded 隐藏 headerActions 同款语义)。新建会话由组头「+」承载。
  Widget _sidebarToolbar() {
    if (_searchOpen) {
      return TextField(
        controller: _searchController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: tr.chat.searchHint,
          prefixIcon: const Icon(Icons.search, size: 18),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 9,
          ),
          suffixIcon: IconButton(
            tooltip: tr.chat.closeSearchTooltip,
            icon: const Icon(Icons.close, size: 16),
            onPressed: () {
              _searchController.clear();
              _onQueryChanged('');
              setState(() => _searchOpen = false);
              _viewMemory?.searchOpen = false;
            },
          ),
        ),
        style: const TextStyle(fontSize: 13),
        onChanged: _onQueryChanged,
      );
    }
    return Row(
      children: [
        // 注:原工具区首位的「新建会话」主按钮已移除(用户诉求:窄屏
        // 抽屉里点它的表现是「收起抽屉」,以 + 呈现很怪);新建会话改由
        // 组头常显「+」承载(web ProjectRowItem 同构)。
        IconButton(
          tooltip: tr.chat.searchHint,
          onPressed: () {
            setState(() => _searchOpen = true);
            _viewMemory?.searchOpen = true;
          },
          icon: const Icon(Icons.search, size: 20),
        ),
        if (widget.workspaces != null) ...[
          _orderModeButton(),
          _groupModeButton(),
        ],
        // W2:添加工作区(应用内目录浏览,单列下钻;确认即 create)。
        if (widget.workspaces != null && widget.directory != null)
          IconButton(
            tooltip: tr.chat.addWorkspaceTooltip,
            icon: const Icon(Icons.create_new_folder_outlined, size: 20),
            onPressed: () => showDirectoryBrowseSheet(
              context,
              store: widget.directory!,
              onConfirm: (path) async {
                // 确认即创建 workspace;失败 snackBar,成功由广播刷新浏览器。
                try {
                  await widget.workspaces!.create(path);
                } on Object catch (e) {
                  debugPrint('workspace create failed: ' + e.toString());
                }
              },
            ),
          ),
      ],
    );
  }

  /// 排序方式菜单(最近更新/手动排序;图标反映当前模式)。
  Widget _orderModeButton() {
    return PopupMenuButton<WorkspaceOrderMode>(
      tooltip: tr.chat.orderModeTooltip(_orderMode.label),
      initialValue: _orderMode,
      position: PopupMenuPosition.under,
      icon: Icon(
        _orderMode == WorkspaceOrderMode.updated
            ? Icons.schedule
            : Icons.swap_vert,
        size: 20,
      ),
      itemBuilder: (context) => [
        for (final m in WorkspaceOrderMode.values)
          CheckedPopupMenuItem(
            value: m,
            checked: m == _orderMode,
            child: Text(m.label),
          ),
      ],
      onSelected: (m) => setState(() {
        _orderMode = m;
        _viewMemory?.orderMode = m;
      }),
    );
  }

  /// 分组方式菜单(按工作区/单列表;图标反映当前模式)。
  Widget _groupModeButton() {
    return PopupMenuButton<WorkspaceGroupMode>(
      tooltip: tr.chat.groupModeTooltip(_groupMode.label),
      initialValue: _groupMode,
      position: PopupMenuPosition.under,
      icon: Icon(
        _groupMode == WorkspaceGroupMode.workspace
            ? Icons.folder_copy_outlined
            : Icons.view_agenda_outlined,
        size: 20,
      ),
      itemBuilder: (context) => [
        for (final m in WorkspaceGroupMode.values)
          CheckedPopupMenuItem(
            value: m,
            checked: m == _groupMode,
            child: Text(m.label),
          ),
      ],
      onSelected: (m) => setState(() {
        _groupMode = m;
        _viewMemory?.groupMode = m;
      }),
    );
  }

  Future<void> _onMenu(String action, String sessionId) async {
    final actions = widget.actions;
    if (actions == null) return;
    switch (action) {
      case 'rename':
        final controller = TextEditingController();
        final title = await showDialog<String>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(tr.chat.renameSessionTitle),
            content: TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(hintText: tr.chat.newTitleHint, isDense: true),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(tr.chat.cancelAction),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, controller.text),
                child: Text(tr.chat.confirmAction),
              ),
            ],
          ),
        );
        if (title != null && title.trim().isNotEmpty) {
          actions.onRename?.call(sessionId, title.trim());
        }
      case 'fork':
        actions.onFork?.call(sessionId);
      case 'export':
        actions.onExport?.call(sessionId);
    }
  }
}

/// 主机切换下拉菜单里「添加主机(配对)」的动作值(与条目 id 空间隔离)。
const String _kAddHostAction = '__add_host__';

/// 侧栏头部主机切换器:当前宿主名 + 展开箭头;点开列出簿内全部主机
/// (活动项打勾)与「添加主机(配对)」。选中其他主机走设置页同款
/// onSwitchHost(活动指针翻转 + 整代重装)。标签与勾选态都由簿驱动
/// (hostLabel > 网关地址)—— 与簿同拍翻转,不受连接层旧机器名干扰。
class _HostSwitcher extends StatelessWidget {
  const _HostSwitcher({
    required this.book,
    this.onSwitchHost,
    this.onOpenPairing,
  });

  final HostBook book;
  final Future<void> Function(String hostId)? onSwitchHost;
  final VoidCallback? onOpenPairing;

  String _labelOf(StoredCredentials h) =>
      h.hostLabel.isEmpty ? h.baseUri.authority : h.hostLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final active = book.active;
    if (active == null) return const SizedBox.shrink();
    final label = _labelOf(active);
    return PopupMenuButton<String>(
      key: const ValueKey('host-switcher'),
      tooltip: tr.chat.switchHostTooltip,
      position: PopupMenuPosition.under,
      initialValue: active.id,
      onSelected: (value) {
        if (value == _kAddHostAction) {
          onOpenPairing?.call();
          return;
        }
        if (value != active.id) onSwitchHost?.call(value);
      },
      itemBuilder: (context) => [
        for (final h in book.hosts)
          CheckedPopupMenuItem(
            value: h.id,
            checked: h.id == active.id,
            // 副行 = 网关地址:同机名多条(如 rust/CF 两条通道进同一台
            // dsh)靠它分辨 —— 这类条目切换后会话列表本来就相同。
            // label 本身回落 authority 时不再重复展示。
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    _labelOf(h),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_labelOf(h) != h.baseUri.authority) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      h.baseUri.authority,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        if (onOpenPairing != null) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            value: _kAddHostAction,
            height: 48,
            child: Row(
              children: [
                Icon(Icons.add, size: 18),
                SizedBox(width: 8),
                Text(tr.chat.addHostPairAction),
              ],
            ),
          ),
        ],
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'DshAPP',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.primary.withValues(alpha: .9),
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.expand_more,
                  size: 14,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  // 图源是带内边距的整版 icon master,同盒尺寸下视觉比纯色块小一号,
  // 故默认值较旧渐变版 +2,窄轨同理 28→30。
  const _BrandMark({this.size = 36});
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .3),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: .24),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * .3),
        child: Image.asset(
          'assets/singleman_icon_master.png',
          width: size,
          height: size,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

class _ConversationBackdrop extends StatelessWidget {
  const _ConversationBackdrop({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: _BackdropPainter(Theme.of(context).colorScheme)),
        child,
      ],
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.colors);
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final wash = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          colors.primary.withValues(alpha: .07),
          colors.surface.withValues(alpha: .02),
          colors.tertiary.withValues(alpha: .045),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, wash);
    final dot = Paint()..color = colors.primary.withValues(alpha: .05);
    for (var x = 36.0; x < size.width; x += 48) {
      for (var y = 26.0; y < size.height; y += 48) {
        canvas.drawCircle(Offset(x, y), 1.1, dot);
      }
    }
    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: [colors.primary.withValues(alpha: .09), Colors.transparent],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * .86, size.height * .08),
              radius: 220,
            ),
          );
    canvas.drawCircle(Offset(size.width * .86, size.height * .08), 220, glow);
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

class _SidebarEmptyState extends StatelessWidget {
  const _SidebarEmptyState({required this.hasQuery});
  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasQuery ? Icons.search_off_rounded : Icons.forum_outlined,
            size: 30,
            color: colors.primary.withValues(alpha: .65),
          ),
          const SizedBox(height: 10),
          Text(
            hasQuery ? tr.chat.noMatchingSessions : tr.chat.noSessionsYet,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hasQuery ? tr.chat.tryAnotherKeyword : tr.chat.startWithPlusHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _PhaseBadge extends StatelessWidget {
  const _PhaseBadge({required this.vm});
  final ChatViewModel vm;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final Color color;
    final String label;
    switch (vm.phase) {
      case ConnectionPhase.ready:
        color = colors.tertiary;
        // 「gen N」对用户表意不明:ready 态改说「已连接」,
        // 诊断信息(第几代连接)收进 tooltip 悬停可见。
        label = tr.chat.phaseConnected;
      case ConnectionPhase.connecting:
        color = colors.secondary;
        label = tr.chat.phaseConnecting;
      case ConnectionPhase.down:
        color = colors.error;
        label = tr.chat.phaseDisconnected;
    }
    return Tooltip(
      message: vm.phase == ConnectionPhase.ready
          ? tr.chat.connectedGeneration(vm.generation)
          : label,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: .86, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOut,
        builder: (context, scale, child) => Transform.scale(
          scale: scale,
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: .2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 对话区连接提示已抽至 ui/connection_notice.dart(ConnectionNoticeBar,
/// 含 connecting 宽限期)。

/// 折叠指示「⟨⟨|」:双箭头 + 左缘竖条(web IconPanelLeftOutline 语义;
/// Flutter 图标库无同名面板图标,按用户要求以 <| 形拼出,箭头取双份
/// 保证 20dp 内可读)。
class _PanelCollapseIcon extends StatelessWidget {
  const _PanelCollapseIcon();

  @override
  Widget build(BuildContext context) {
    final color =
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.keyboard_double_arrow_left, size: 18),
        const SizedBox(width: 1),
        Container(
          width: 2.5,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(1.5),
          ),
        ),
      ],
    );
  }
}

/// 展开指示「|⟩⟩」:_PanelCollapseIcon 的镜像(折叠轨道内用)。
class _PanelExpandIcon extends StatelessWidget {
  const _PanelExpandIcon();

  @override
  Widget build(BuildContext context) {
    final color =
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 2.5,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(1.5),
          ),
        ),
        const SizedBox(width: 1),
        const Icon(Icons.keyboard_double_arrow_right, size: 18),
      ],
    );
  }
}

class _EmptyConversation extends StatelessWidget {
  const _EmptyConversation({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Semantics(
              image: true,
              label: tr.chat.emptyHeroImageLabel,
              child: Container(
                width: 172,
                height: 132,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: .24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: .16),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/empty_conversation_hero.png',
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              tr.chat.readyToStartTitle,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              tr.chat.emptyConversationGuide,
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.55, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _HintPill(icon: Icons.code_rounded, label: tr.chat.hintPillCode),
                _HintPill(
                  icon: Icons.lightbulb_outline_rounded,
                  label: tr.chat.hintPillIdeas,
                ),
                _HintPill(icon: Icons.task_alt_rounded, label: tr.chat.hintPillTasks),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              tr.chat.emptyConversationFooter,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryLoadError extends StatelessWidget {
  const _HistoryLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      key: const ValueKey('history-error'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.history_toggle_off_rounded,
                  color: colors.onErrorContainer,
                  size: 30,
                ),
              ),
              const SizedBox(height: 18),
              Text(tr.chat.historyLoadFailedTitle, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(tr.chat.reloadAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HintPill extends StatelessWidget {
  const _HintPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: .62),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: colors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// 当前选中会话的显示标题(web displayTitle 链:projections title →
/// 工作区目录名 → 原始 id;blank → 「新会话」);未选中回退应用名。
String _selectedSessionTitle(ChatViewModel vm) {
  final sid = vm.selectedId;
  if (sid == null) return 'DshAPP';
  for (final s in vm.sessions) {
    if (s.sessionId == sid) return sessionDisplayTitle(s);
  }
  return 'DshAPP';
}

/// 会话区标题栏动作入口(R6):右侧只留一个「更多」图标,点击弹出底部弹层
/// 按需展开 —— 团队 / 子代理 / 后台任务 / 工作树 / 轨迹 / 多选。
///
/// 证据驱动的行(团队/子代理/后台任务/工作树)在弹层构建时按 store 快照判定,与
/// 各自入口 widget 的可见性规则同源(teamEntryVisible /
/// subagentEntryEvidence / jobsEntryVisible / worktreeEntryVisible);无证据
/// 即整行不出现。
/// [sid] 为空(未选会话)时返回空列表 —— 这些动作都是按会话寻址的。
List<Widget> _sessionTitleActions(
  BuildContext context, {
  required ChatViewModel vm,
  required String? sid,
  JobStoreView? jobs,
  SubagentStore? subagents,
  TeamStoreView? team,
  MessageSelectionController? selection,
}) {
  if (sid == null) return const <Widget>[];
  return <Widget>[
    IconButton(
      key: const ValueKey('session-actions-more'),
      tooltip: tr.chat.sessionActionsTooltip,
      icon: const Icon(Icons.more_vert),
      onPressed: () => showSessionActionsSheet(
        context,
        vm: vm,
        sid: sid,
        jobs: jobs,
        subagents: subagents,
        team: team,
        selection: selection,
      ),
    ),
  ];
}

/// 轨迹页入口(整页推入;零新 RPC,纯 SessionLog 视图)。
void _openTrajectory(BuildContext context, ChatViewModel vm, String sid) {
  final log = vm.logForSelected;
  if (log == null) return;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => TrajectoryPage(
        sessionId: sid,
        events: log.events,
        eventStream: log.eventStream,
        onLoadOlder: () => vm.loadOlderSelected(),
        hasOlder: vm.hasOlderSelected,
      ),
    ),
  );
}

/// 「更多」弹层的一行(图标 + 名称 + 徽标)。
class _SessionActionSpec {
  const _SessionActionSpec({
    required this.actionKey,
    required this.icon,
    required this.label,
    required this.run,
    this.badge,
  });

  final Key actionKey;
  final IconData icon;
  final String label;
  final String? badge;
  final VoidCallback run;
}

/// pop 弹层后执行目标动作:同一帧 pop + push 两层会互相打断,延迟到下一帧。
void _runAfterSheet(BuildContext context, VoidCallback action) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    action();
  });
}

/// 标题栏「更多」弹层(R6):行 = 图标 + 名称 + 徽标;点击先 pop 再打开目标
/// 面。多选行点击 = 进入多选模式(controller.enter())。
Future<void> showSessionActionsSheet(
  BuildContext context, {
  required ChatViewModel vm,
  required String sid,
  JobStoreView? jobs,
  SubagentStore? subagents,
  TeamStoreView? team,
  MessageSelectionController? selection,
}) {
  final outer = context;
  final specs = <_SessionActionSpec>[];

  // 1) 团队(证据驱动;徽标 = 运行中成员数)。
  final teamStore = team;
  if (teamStore != null && teamEntryVisible(teamStore, sid)) {
    final running = teamStore.snapshot.runningCount;
    specs.add(_SessionActionSpec(
      actionKey: const ValueKey('session-action-team'),
      icon: Icons.groups_outlined,
      label: tr.team.teamTitle,
      badge: running > 0 ? running.toString() : null,
      run: () => showTeamPanelSheet(
        outer,
        store: teamStore,
        sessionId: sid,
        subagents: subagents,
      ),
    ));
  }

  // 2) 子代理(证据驱动;徽标 = 运行中后代数)。
  final subagentStore = subagents;
  if (subagentStore != null) {
    final evidence = subagentEntryEvidence(
      subagentStore.catalogFor(sid),
      subagentStore.currentDescendants[sid] ??
          const SubagentDescendants(count: 0, runningCount: 0),
    );
    if (evidence.visible) {
      specs.add(_SessionActionSpec(
        actionKey: const ValueKey('session-action-subagents'),
        icon: Icons.account_tree_outlined,
        label: evidence.running > 0
            ? tr.cordis.subagentsRunning(evidence.count, evidence.running)
            : tr.cordis.subagentsTotal(evidence.count),
        badge: evidence.running > 0 ? evidence.running.toString() : null,
        run: () => showSubagentSheet(
          outer,
          store: subagentStore,
          parentSessionId: sid,
        ),
      ));
    }
  }

  // 3) 后台任务(仅有任务时;徽标 = running+stopping)。
  final jobStore = jobs;
  if (jobStore != null && jobsEntryVisible(jobStore.jobsFor(sid))) {
    final badge = jobStore.badgeFor(sid);
    specs.add(_SessionActionSpec(
      actionKey: const ValueKey('session-action-jobs'),
      icon: Icons.work_outline,
      label: tr.workspace.jobsTitle,
      badge: badge > 0 ? badge.toString() : null,
      run: () => showJobsSheet(outer, store: jobStore, sessionId: sid),
    ));
  }

  // 3.5) 工作树(证据驱动:有检出记录或已知当前目录;零新 RPC,读会话
  // 投影 worktree/workingDirectory/forgeWorktree —— dsh 0.3.0 experimental
  // worktree 插件的检出状态)。
  if (vm.selectedId == sid && worktreeEntryVisible(vm.logForSelected)) {
    specs.add(_SessionActionSpec(
      actionKey: const ValueKey('session-action-worktree'),
      icon: Icons.fork_right,
      label: tr.worktree.title,
      run: () => showWorktreeSheet(outer, log: vm.logForSelected),
    ));
  }

  // 4) 轨迹(零新 RPC,纯 SessionLog 视图)。
  specs.add(_SessionActionSpec(
    actionKey: const ValueKey('session-action-trajectory'),
    icon: Icons.timeline,
    label: tr.chat.trajectoryTooltip,
    run: () => _openTrajectory(outer, vm, sid),
  ));

  // 5) 多选(R4 入口;控制器缺席即不提供)。
  final sel = selection;
  if (sel != null) {
    specs.add(_SessionActionSpec(
      actionKey: const ValueKey('session-action-select'),
      icon: Icons.checklist_rounded,
      label: tr.chat.selectMessagesTooltip,
      run: sel.enter,
    ));
  }

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final spec in specs)
            ListTile(
              key: spec.actionKey,
              leading: Icon(spec.icon),
              title: Text(spec.label),
              trailing: spec.badge == null
                  ? null
                  : Badge(label: Text(spec.badge!)),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _runAfterSheet(outer, spec.run);
              },
            ),
        ],
      ),
    ),
  );
}

/// 打开命令与技能菜单的分发决策表(对齐 web ui-commands service.dispatch +
/// ui-skill onPick;调用方为 _MessagePaneState._openCommandMenu):
/// - contribution/装饰命令 → 各自交互面(model → 模型选择器;permission →
///   权限预设表,选中即执行 '/permission <preset>');
/// - 其余宿主命令带 input.hint(leadingInput)→ 回填 '/name ' 到输入框;
/// - 裸宿主命令 → 直接 commands/execute(export 成功追加导出后续);
/// - skill → 回填 '/name '(纯文本,发送时 host pre-step 识别,
///   DSH-PROTOCOL §5)。
Future<void> _showCommandMenu(
  BuildContext context, {
  required String sessionId,
  required CommandStoreView store,
  required void Function(CommandMenuItem item) onPick,
  List<CommandMenuItem> extraItems = const <CommandMenuItem>[],
  List<CommandMenuItem> plugins = const <CommandMenuItem>[],
}) {
  return showCommandMenu(
    context,
    sessionId: sessionId,
    store: store,
    onPick: onPick,
    extraItems: extraItems,
    plugins: plugins,
  );
}

/// 当前选中会话所属工作区的显示名(无所属 = 未分组;无工作区域注入 = null)。
String? _workspaceLabelOf(ChatViewModel vm, WorkspaceStoreView? workspaces) {
  if (workspaces == null) return null;
  final sid = vm.selectedId;
  for (final ws in workspaces.currentWorkspaces) {
    if (sid != null && ws.sessionIds.contains(sid)) {
      if (ws.title.isNotEmpty) return ws.title;
      final segs = ws.path.split(RegExp('[/\\]'))
        ..removeWhere((s) => s.isEmpty);
      return segs.isEmpty ? ws.workspaceId : segs.last;
    }
  }
  return tr.chat.ungroupedLabel;
}

/// 工作区切换(web hero WorkspaceChip → picker):选中即在所选工作区新建会话
/// (web「在 {name} 中新建会话」语义;对既有会话不存在「移动工作区」)。
Future<void> _pickWorkspace(
  BuildContext context, {
  required ChatViewModel vm,
  required WorkspaceStoreView store,
  required void Function(String? workspaceId)? onNewSession,
}) {
  final current = _currentWorkspaceIdOf(vm, store);
  final newSession = onNewSession;
  if (newSession == null) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(tr.chat.switchWorkspaceTitle, style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          const Divider(height: 1),
          for (final ws in store.currentWorkspaces)
            ListTile(
              leading: const Icon(Icons.workspaces_outlined),
              title: Text(ws.title.isEmpty ? ws.path : ws.title),
              subtitle: Text(
                ws.path,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: ws.workspaceId == current
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                Navigator.pop(sheetContext);
                newSession(ws.workspaceId);
              },
            ),
          ListTile(
            leading: const Icon(Icons.folder_off_outlined),
            title: Text(tr.chat.ungroupedLabel),
            trailing: current == null ? const Icon(Icons.check) : null,
            onTap: () {
              Navigator.pop(sheetContext);
              newSession(null);
            },
          ),
        ],
      ),
    ),
  );
}

/// 预设目录默认项 id(无默认标记取首个;空目录 null)。
String? _defaultPresetIdOf(AgentPresetListValue roster) {
  for (final p in roster.presets) {
    if (p.isDefault) return p.id;
  }
  return roster.presets.isEmpty ? null : roster.presets.first.id;
}

/// 工作模式选择(web hero agentPreset chip → picker):拉取目录后底部 sheet;
/// blank 会话才可切(已开始的会话预设固定,host 拒绝换预设)。
Future<void> _pickWorkMode(
  BuildContext context, {
  required String sessionId,
  required AgentPresetStoreView store,
  required String? currentId,
  required VoidCallback onChanged,
}) async {
  AgentPresetListValue roster;
  try {
    roster = await store.list(force: true);
  } on Object catch (e) {
    _toast(context, tr.chat.presetCatalogLoadFailed(agentPresetErrorDetail(e) ?? e.toString()));
    return;
  }
  if (!context.mounted) return;
  final current = currentId ?? _defaultPresetIdOf(roster);
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    enableDrag: false,
    builder: (_) => _WorkModePickerSheet(
      roster: roster,
      currentId: current,
      sessionId: sessionId,
      store: store,
    ),
  );
  if (changed == true && context.mounted) onChanged();
}

/// 工作模式选择事务。选择在途时整张 sheet 锁定，避免连续点击启动两次
/// RPC；返回/背板也由 PopScope 拦住，慢回包不会误 pop 底层页面。
class _WorkModePickerSheet extends StatefulWidget {
  const _WorkModePickerSheet({
    required this.roster,
    required this.currentId,
    required this.sessionId,
    required this.store,
  });

  final AgentPresetListValue roster;
  final String? currentId;
  final String sessionId;
  final AgentPresetStoreView store;

  @override
  State<_WorkModePickerSheet> createState() => _WorkModePickerSheetState();
}

class _WorkModePickerSheetState extends State<_WorkModePickerSheet> {
  String? _busyId;
  String? _error;
  bool _allowPop = false;

  Future<void> _select(String id) async {
    if (_busyId != null) return;
    setState(() {
      _busyId = id;
      _error = null;
    });
    try {
      await widget.store.select(widget.sessionId, id);
      if (!mounted) return;
      // PopScope 的注册信息需要先随下一帧切到可退出，再执行 pop。
      setState(() => _allowPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop(true);
      });
    } on Object catch (e) {
      if (!mounted) return;
      // 业务拒绝码 → 专用文案(promptErrorMessage 同款);非业务异常
      // (CarrierError/ApiTimeout)保留原始 toString 便于排查传输层问题。
      final code = agentPresetErrorCode(e);
      setState(() {
        _busyId = null;
        _error = code == null
            ? tr.chat.workModeSwitchFailed(e)
            : agentPresetErrorMessage(
                code,
                serverMessage: agentPresetErrorDetail(e),
              );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _busyId != null;
    return PopScope(
      canPop: _allowPop || !busy,
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .72,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr.chat.workModeSheetTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: busy ? tr.chat.switchingNow : tr.chat.closeAction,
                      onPressed: busy
                          ? null
                          : () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              if (_error != null)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 18,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const Divider(height: 1),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
                  children: [
                    if (widget.roster.presets.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(tr.chat.noWorkModesAvailable),
                      ),
                    for (final p in widget.roster.presets)
                      ListTile(
                        enabled: !busy && p.broken == null,
                        leading: Icon(
                          p.broken != null
                              ? Icons.error_outline_rounded
                              : Icons.tune_rounded,
                        ),
                        title: Text(
                          presetDisplayName(p.id, trust: p.trust, name: p.name),
                        ),
                        subtitle:
                            presetDisplayDescription(
                                  p.id,
                                  trust: p.trust,
                                  description: p.description,
                                ) ==
                                null
                            ? null
                            : Text(
                                presetDisplayDescription(
                                  p.id,
                                  trust: p.trust,
                                  description: p.description,
                                )!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                        trailing: _busyId == p.id
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                ),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (p.isDefault)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: Text(tr.chat.defaultLabel),
                                    ),
                                  if (p.id == widget.currentId)
                                    const Icon(Icons.check_circle_rounded),
                                ],
                              ),
                        onTap: p.broken != null ? null : () => _select(p.id),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 权限档位(web PermissionSelect options 对齐;'custom' 不提供切换入口)。
const List<String> _permissionChoiceIds = [
  'read-only',
  'workspace-write',
  'danger-full-access',
];

/// 权限档 id → 显示名(文案在 chat 命名空间;与 composer 权限 chip 共用)。
String _permissionChoiceLabel(String id) => switch (id) {
  'read-only' => tr.chat.permissionReadOnly,
  'workspace-write' => tr.chat.permissionWorkspaceWrite,
  'danger-full-access' => tr.chat.permissionFullAccess,
  _ => id,
};

/// 权限切换(web PermissionSelect 对齐):经 **commands/execute** 通道执行
/// '/permission <id>'(web session.command(line) → remote.commands.execute;
/// 纯 admission 语义,**不产生用户消息** —— 之前误走 promptText 会把命令
/// 当普通文本发出,host 不执行、web 端也只多一条文本消息)。
/// permission/preset 事件回流后 composer chip 自然收敛。
Future<void> _pickPermission(
  BuildContext context, {
  required String sessionId,
  required String current,
  required CommandStoreView commands,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(tr.chat.accessModeSheetTitle, style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          const Divider(height: 1),
          for (final id in _permissionChoiceIds)
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: Text(_permissionChoiceLabel(id)),
              trailing: id == current ? const Icon(Icons.check) : null,
              onTap: () async {
                Navigator.pop(sheetContext);
                if (id == 'danger-full-access') {
                  final ok = await _confirmFullAccess(context);
                  if (ok != true) return;
                }
                try {
                  // execute 的目录预校验需要缓存就绪:先拉目录(命中缓存即免往返)。
                  await commands.listCommands(sessionId);
                  await commands.execute(sessionId, '/permission $id');
                } on Object catch (e) {
                  _toast(context, tr.chat.accessSwitchFailed(e));
                }
              },
            ),
        ],
      ),
    ),
  );
}

/// 显式风险确认(web RiskConfirmation 对齐:danger-full-access 不可跳过)。
Future<bool?> _confirmFullAccess(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(tr.chat.confirmFullAccessTitle),
      content: Text(
        tr.chat.fullAccessWarningBody,
        style: TextStyle(fontSize: 13),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(tr.chat.cancelAction),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(tr.chat.riskAcceptContinue),
        ),
      ],
    ),
  );
}

/// 消息面板:标题栏 + 节点流 + 交互面板 + composer。
///
/// 预设目录/模型名是异步数据,面板持少量本地缓存(按会话 id 失效),
/// 其余状态全部来自 [ChatViewModel](刷新安全纪律同 _InteractorPane)。
/// A8 goal 面板包装:读 VM 的 goal 投影 + GoalStore 动作(create/edit 走
/// 文本输入对话框;pause/resume/complete 直调)。域缺席只读展示。
class _GoalDock extends StatefulWidget {
  const _GoalDock({required this.vm, this.goals});
  final ChatViewModel vm;
  final GoalStore? goals;

  @override
  State<_GoalDock> createState() => _GoalDockState();
}

class _GoalDockState extends State<_GoalDock> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() op) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await op();
    } on Object catch (e) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text(tr.chat.goalOperationFailed(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _promptObjective(String title, String initial) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: 3,
          autofocus: true,
          decoration: InputDecoration(hintText: tr.chat.objectiveHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr.chat.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(tr.chat.confirmAction),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.goals;
    if (store == null) return const SizedBox.shrink();
    final proj = widget.vm.selectedGoalProjection;
    return AnimatedBuilder(
      animation: widget.vm,
      builder: (context, _) => GoalPanel(
        projection: widget.vm.selectedGoalProjection,
        busy: _busy,
        onCreate: () async {
          final text = await _promptObjective(tr.chat.createGoalTitle, '');
          if (text == null || text.isEmpty) return;
          final sid = widget.vm.selectedId;
          if (sid == null) return;
          await _run(() => store.create(sid, text));
        },
        onEdit: (ref) async {
          final current = proj?['goal'];
          final objective = current is Map && current['objective'] is String
              ? current['objective'] as String?
              : '';
          final text = await _promptObjective(tr.chat.editGoalTitle, objective ?? '');
          if (text == null || text.isEmpty) return;
          final sid = widget.vm.selectedId;
          if (sid == null) return;
          await _run(() => store.edit(sid, ref, objective: text));
        },
        onPause: (ref) {
          final sid = widget.vm.selectedId;
          if (sid == null) return;
          unawaited(_run(() => store.pause(sid, ref)));
        },
        onResume: (ref) {
          final sid = widget.vm.selectedId;
          if (sid == null) return;
          unawaited(_run(() => store.resume(sid, ref)));
        },
        onComplete: (ref) {
          final sid = widget.vm.selectedId;
          if (sid == null) return;
          unawaited(_run(() => store.complete(sid, ref)));
        },
      ),
    );
  }
}

class _MessagePane extends StatefulWidget {
  const _MessagePane({
    required this.vm,
    this.selection,
    this.onApproval,
    this.onQuestion,
    this.onQueueRemove,
    this.onQueueSteer,
    this.jobs,
    this.subagents,
    this.commands,
    this.attachments,
    this.onOpenFile,
    this.imageIntake,
    this.imageLimits,
    this.draftStore,
    this.outbox,
    this.onCancelSession,
    this.workspaces,
    this.actions,
    this.agentPresets,
    this.goals,
    this.cordis,
    this.team,
    this.onNewSession,
    this.onReconnect,
    this.showTitleRow = true,
  });
  final ChatViewModel vm;

  /// 多选控制器(R4):null = 列表零行为变化(不挂多选手势、不显操作条)。
  final MessageSelectionController? selection;

  final JobStoreView? jobs;
  final SubagentStore? subagents;
  final CommandStoreView? commands;
  final AttachmentFetchView? attachments;

  /// 文件链接/产出文件 chip → 查看器回调(_ChatScreenState 注入;
  /// reader 缺席为 null = 两类入口保持旧渲染行为)。
  final OpenFileLink? onOpenFile;

  /// composer 图片拾取器与限额提供者(透传;null = 按钮不渲染)。
  final ImageIntakeView? imageIntake;
  final AttachmentLimits? Function(String? sessionId)? imageLimits;

  /// 会话草稿域(null = 功能关闭,切会话清空输入保持旧行为)。
  final DraftStore? draftStore;

  /// 离线发送排队域(可选;null = 断线时不可发送)。
  final PendingOutbox? outbox;

  /// composer 上方行(web heroWorkspaceRow 对齐)所需域注入。
  final WorkspaceStoreView? workspaces;
  final SessionActions? actions;
  final AgentPresetStoreView? agentPresets;

  /// A8 goal 域(面板动作;缺席只读)。
  final GoalStore? goals;

  /// 动态 Cordis 插件域(交互卡区内联审批卡 + 新审批 toast;缺省零渲染)。
  final CordisStoreView? cordis;

  /// Agent Teams 域(宽屏标题行「团队」入口;缺省零渲染)。
  final TeamStoreView? team;

  /// 新建会话(工作区切换选中即在目标工作区新建)。
  final void Function(String? workspaceId)? onNewSession;

  /// 主对话区的显式重连入口；断线提示不再只藏在侧栏里。
  final VoidCallback? onReconnect;

  /// pane 内 52dp 标题行是否渲染:窄屏(<600dp)标题栏由 Scaffold
  /// AppBar 承载(菜单 + 新建 icon + 同源动作簇),此处必须让位,
  /// 否则窄屏出现两根标题栏(用户实报)。
  final bool showTitleRow;
  final void Function(String sessionId)? onCancelSession;
  final Future<void> Function(PendingApproval a, bool allow)? onApproval;
  final Future<String?> Function(
    PendingQuestion q,
    List<QuestionAnswerDraft> drafts,
  )?
  onQuestion;
  final void Function(Map<String, dynamic> item)? onQueueRemove;

  /// 插话:把排队项提升为 steering(session.updateQueue kind:'steer')。
  final void Function(Map<String, dynamic> item)? onQueueSteer;

  @override
  State<_MessagePane> createState() => _MessagePaneState();
}

class _MessagePaneState extends State<_MessagePane> {
  String? _loadedForSid;

  /// 预设目录缓存(id → 显示名)+ 默认预设 id(工作模式 chip)。
  Map<String, String> _presetNames = const <String, String>{};
  String? _defaultPresetId;

  /// 当前会话模型显示名(模型 chip;null = 未加载)。
  String? _modelName;

  /// composer 输入归属 pane(命令菜单选中 skill/leadingInput 命令后回填
  /// '/name ' 用;web 斜杠菜单 pick 的 {text:'/name '} 语义)。
  final TextEditingController _composerController = TextEditingController();
  final FocusNode _composerFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // 草稿写路径(web 每次输入即写 localStorage 的对应物):controller 是
    // 唯一文本源 —— 手输/恢复回填/发送后 clear/命令菜单回填都经它,
    // 单一 listener 覆盖全部(空串在 store 里规范为移除 = 发送即清草稿)。
    _composerController.addListener(_onComposerChanged);
    _ensureLoaded();
  }

  @override
  void dispose() {
    _composerFocus.dispose();
    _composerController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _MessagePane oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ensureLoaded();
  }

  /// 会话切换 → 预设目录/模型名按需重拉(同会话不重复);composer 恢复
  /// 该会话草稿(无草稿域/无草稿 = 清空,与旧语义一致)。
  void _ensureLoaded() {
    final sid = widget.vm.selectedId;
    if (sid == _loadedForSid) return;
    _loadedForSid = sid;
    // 选中会话 → attach 该会话的 job/list 流(0.1.7-alpha.2 起 jobs 快照
    // 不再随 control 帧下发;store 侧幂等,重连自重开)。
    if (sid != null) widget.jobs?.attach(sid);
    _presetNames = const <String, String>{};
    _defaultPresetId = null;
    _modelName = null;
    _composerController.text = (sid == null)
        ? ''
        : (widget.draftStore?.read(sid) ?? '');
    _loadRoster();
    _loadModelLabel();
  }

  /// 草稿写路径:composer 文本变化 → 写入当前会话草稿(未选会话忽略)。
  /// 恢复回填也会触发,但值未变 no-op,不会误清/重复落盘。
  void _onComposerChanged() {
    final store = widget.draftStore;
    if (store == null) return;
    final sid = widget.vm.selectedId;
    if (sid == null) return;
    store.write(sid, _composerController.text);
  }

  /// 在当前选区插入命令/插件 token，保留已有草稿。此前直接覆盖全文会让
  /// 用户在写到一半时因打开工具菜单而静默丢稿。
  void _insertComposerToken(String token) {
    final value = _composerController.value;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    final start = selection.start.clamp(0, value.text.length).toInt();
    final end = selection.end.clamp(start, value.text.length).toInt();
    final next = value.text.replaceRange(start, end, token);
    _composerController.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + token.length),
    );
    _composerFocus.requestFocus();
  }

  /// 打开命令与技能菜单(composer 工具行 terminal 按钮,全 app 唯一入口)。
  /// 点击分发对齐 web 斜杠菜单(ui-commands dispatch + ui-skill onPick):
  /// 见 _showCommandMenu 文档。
  Future<void> _openCommandMenu(String sessionId, CommandStoreView store) {
    final vm = widget.vm;
    // 插件组(web ui-cordis '@' inputTrigger 的菜单等价物):当前会话拥有
    // 的动态插件,行 = @pluginId + 目标 Package purpose(next→current→最新,
    // web candidates 同源);打开时快照 + warm 重拉(重开即新)。
    final cordis = widget.cordis;
    final pluginItems = cordis == null
        ? const <CommandMenuItem>[]
        : <CommandMenuItem>[
            for (final row in cordis.snapshot.rows.where(
              (r) => r.agentId == sessionId,
            ))
              CommandMenuItem.plugin(
                pluginId: row.pluginId,
                purpose: row.targetPackage()?.purpose ?? '',
              ),
          ];
    if (cordis != null) {
      unawaited(cordis.refresh()); // web warm():触发器打开即重拉
    }
    return _showCommandMenu(
      context,
      sessionId: sessionId,
      store: store,
      plugins: pluginItems,
      extraItems: (widget.actions?.onPickModel == null)
          ? const <CommandMenuItem>[]
          : <CommandMenuItem>[
              // web ui-model-selection 的 /model contribution 对齐:
              // 客户端注册的命令行,点击打开模型选择器。
              CommandMenuItem.command(
                CommandEntry(name: 'model', description: tr.chat.modelCommandDescription),
              ),
            ],
      onPick: (item) async {
        // 0) 插件引用(web ui-cordis onPick {text:'@id '} 同款):回填
        //    '@pluginId ' 到输入框,不直接发送 —— 发送走 prompt,host
        //    pre-step 扫描 @pluginId 注入 reference(tool-cordis),客户端
        //    不仲裁('@' 不是命令前缀,commandNameOf 天然放行)。
        if (item.isPlugin) {
          _insertComposerToken('@${item.name} ');
          return;
        }
        // 1) 客户端 contribution:model → 模型选择器(web popupSelect)。
        if (item.name == 'model' && widget.actions?.onPickModel != null) {
          widget.actions!.onPickModel!();
          return;
        }
        // 2) 装饰命令:permission → 权限预设表(web decoration popup;
        //   选中即 '/permission <preset>',与 composer 权限 chip 同路径)。
        if (item.isCommand && item.name == 'permission') {
          await _pickPermission(
            context,
            sessionId: sessionId,
            current: vm.selectedPermissionPreset ?? 'default',
            commands: store,
          );
          return;
        }
        if (item.isCommand) {
          // 3) leadingInput 命令(feedback/goal/plan):回填 '/name '
          //    (web claim 语义;提交经 _sendAdjudicated 走 commands/execute)。
          final hint = item.hint;
          if (hint != null && hint.isNotEmpty) {
            _insertComposerToken('/${item.name} ');
            return;
          }
          // 4) 裸命令(compact/export):立即执行(web detached run)。
          try {
            await store.execute(sessionId, '/${item.name}');
            // export 后续(web:命令成功 → 浏览器下载 ZIP;App 等价物 =
            // 既有导出回调,main 侧写临时 zip)。
            if (item.name == 'export' && widget.actions?.onExport != null) {
              widget.actions!.onExport!(sessionId);
            }
          } on Object catch (e) {
            _toast(context, tr.chat.commandExecuteFailed(e));
          }
          return;
        }
        // 5) skill:回填 '/name ' 纯文本,不直接发送(web onPick {text};
        //    发送时 host pre-step 识别 token 注入技能体)。
        _insertComposerToken('/${item.name} ');
      },
    );
  }

  Future<void> _loadRoster() async {
    final store = widget.agentPresets;
    if (store == null) return;
    try {
      final roster = await store.list();
      if (!mounted || _loadedForSid != widget.vm.selectedId) return;
      setState(() {
        // 显示名走 web presetDisplayText 语义(内置 trust=system → 本地文案,
        // 否则 name ?? id;内置 id 目录未拉到也能凭 presetDisplayName 出名)。
        _presetNames = <String, String>{
          for (final p in roster.presets)
            p.id: presetDisplayName(p.id, trust: p.trust, name: p.name),
        };
        _defaultPresetId = _defaultPresetIdOf(roster);
      });
    } on Object {
      // 目录拉不到:chip 退化为裸 id/兜底名,不阻塞 composer。
    }
  }

  Future<void> _loadModelLabel() async {
    final load = widget.actions?.onLoadModelLabel;
    final sid = widget.vm.selectedId;
    if (load == null || sid == null) return;
    try {
      final name = await load(sid);
      if (!mounted || _loadedForSid != widget.vm.selectedId) return;
      setState(() => _modelName = name);
    } on Object {
      // 模型名读不到:chip 显示占位「模型」。
    }
  }

  /// 多选操作条「复制」:按节点顺序拼接所选文本 → 剪贴板 → SnackBar。
  /// 空串(全部不可复制/未选中)只提示不写剪贴板;复制成功后自动退出
  /// 多选 —— 选择已完成使命,留在多选态容易误触再复制一份。
  Future<void> _copySelection() async {
    final sel = widget.selection;
    if (sel == null) return;
    final text = composeSelectionText(
      widget.vm.nodes,
      sel.selectedKeys,
      includeAuxiliary: sel.includeAuxiliary,
    );
    if (text.trim().isEmpty) {
      if (mounted) _toast(context, tr.chat.copySelectedEmpty);
      return;
    }
    final count = sel.count;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    _toast(context, tr.chat.copySelectedDone(count));
    sel.exit();
  }

  /// 工作模式 chip 文案:选中预设名 → 默认预设名 → 内置映射 → 兜底。
  String _workModeLabel() {
    final vm = widget.vm;
    final selected = vm.selectedAgentPreset;
    if (selected != null) {
      return _presetNames[selected] ?? presetDisplayName(selected);
    }
    final def = _defaultPresetId;
    if (def != null) return _presetNames[def] ?? presetDisplayName(def);
    return tr.chat.standardModeLabel;
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final sid = vm.selectedId;
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        // 新审批 toast 挂件(零尺寸;_MessagePane 每布局恰一份 = 全局单例)。
        if (widget.cordis != null) CordisApprovalToasts(store: widget.cordis!),
        // 标题栏:当前会话标题 + 动作簇(subagent 目录/后台任务/轨迹;命令与
        // 技能入口已按用户诉求移到 composer 工具行,此处不再承载)。
        // 仅宽屏渲染(showTitleRow):窄屏 AppBar 已承载同款标题 + 动作簇。
        if (widget.showTitleRow &&
            sid != null &&
            (widget.jobs != null ||
                widget.subagents != null ||
                widget.commands != null))
          Container(
            // 两行标题(标题 + preset/环)比旧单行高 → 52 → 60dp。
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: .78),
              border: Border(
                bottom: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: .3),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SessionHeaderTitle(
                    title: _selectedSessionTitle(vm),
                    vm: vm,
                    presets: widget.agentPresets,
                  ),
                ),
                ..._sessionTitleActions(
                  context,
                  vm: vm,
                  sid: sid,
                  jobs: widget.jobs,
                  subagents: widget.subagents,
                  team: widget.team,
                  selection: widget.selection,
                ),
              ],
            ),
          ),
        Expanded(
          // 点会话区任意处(消息/空白/空态)失焦收起键盘 —— 用户实报:
          // iOS 键盘常驻挡半屏。opaque:不吃命中的区域也触发;消息内
          // 按钮/链接在 gesture arena 更深、先行胜出,不受影响。
          child: GestureDetector(
            key: const ValueKey('conversation-area'),
            behavior: HitTestBehavior.opaque,
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: vm.nodes.isNotEmpty
                  ? ChatNodeList(
                      key: const ValueKey('node-list'),
                      nodes: vm.nodes,
                      sessionId: vm.selectedId,
                      attachmentFetcher: widget.attachments,
                      // 文件链接 / 产出文件 chip → 应用内查看器。
                      onOpenFile: widget.onOpenFile,
                      // 消息操作区「分叉」:fork 当前会话 → 切换到子会话
                      //(对齐 web sessions.fork → open(childId))。
                      onFork: (seq) => vm.forkSelectedAt(seq),
                      // 顶部「加载更早」(web ChatView 顶部手动按钮对齐):
                      // hasOlder 门控、loading 防重入、列表侧锚定补偿。
                      hasOlder: vm.hasOlderSelected,
                      loadingOlder: vm.loadingOlderSelected,
                      onLoadOlder: () => vm.loadOlderSelected(),
                      // R4:气泡多选(长按进入 / 点按切换;渲染由列表自理)。
                      selection: widget.selection,
                    )
                  : (vm.bubbles.isEmpty
                        ? (vm.historyLoading && !vm.selectedBlank
                              // 非空会话装载历史中:加载态,不闪「准备好开始了吗」
                              // 的空白会话 UI(blank 会话才配那个空态)。
                              ? const Center(
                                  key: ValueKey('history-loading'),
                                  child: Padding(
                                    padding: EdgeInsets.all(24),
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : (!vm.selectedBlank && vm.canRetryLastError
                                    ? _HistoryLoadError(
                                        message: vm.lastError!,
                                        onRetry: vm.retryHistory,
                                      )
                                    : const _EmptyConversation(
                                        key: ValueKey('empty-conversation'),
                                      )))
                        : ListView.builder(
                            key: const ValueKey('legacy-bubbles'),
                            padding: const EdgeInsets.all(12),
                            // 拖动列表即收键盘(iOS 标准交互;键盘挡屏实报)。
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            itemCount: vm.bubbles.length,
                            itemBuilder: (context, i) {
                              final b = vm.bubbles[i];
                              final isUser = b.role == 'user';
                              return Align(
                                alignment: isUser
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.of(context).size.width *
                                        0.78,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isUser
                                        ? Theme.of(
                                            context,
                                          ).colorScheme.primaryContainer
                                        : Theme.of(
                                            context,
                                          ).colorScheme.surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: b.role == 'assistant'
                                      ? MarkdownBody(
                                          data: b.text,
                                          // 链接分发同 node 路径:文件
                                          // destination 进查看器,其余外开。
                                          onTapLink: (_, href, __) =>
                                              openMarkdownLink(
                                                context,
                                                href,
                                                openFile: widget.onOpenFile,
                                              ),
                                          styleSheet:
                                              MarkdownStyleSheet.fromTheme(
                                                Theme.of(context),
                                              ),
                                        )
                                      : Text(
                                          b.text,
                                          style: TextStyle(
                                            color: b.ephemeral
                                                ? Theme.of(
                                                    context,
                                                  ).disabledColor
                                                : null,
                                          ),
                                        ),
                                ),
                              );
                            },
                          )),
            ),
          ),
        ),
        _InteractorPane(
          vm: vm,
          cordis: widget.cordis,
          onApproval: widget.onApproval,
          onQuestion: widget.onQuestion,
          onQueueRemove: widget.onQueueRemove,
          onQueueSteer: widget.onQueueSteer,
        ),
        // 任务清单面板(web conversation.input.dock order 0):todo/write
        // 投影,挂在输入区正上方;空清单零渲染。
        TodoPanel(todos: vm.todos),
        // A8 goal 面板(web GoalBar:composer dock 常驻,有目标才渲染)。
        _GoalDock(vm: vm, goals: widget.goals),
        // A3 统计条(web StatsLine:composer dock;空会话零渲染)。
        SessionStatsBar(stats: vm.stats),
        // 连接提示条:断线/连接中都要可见 —— 不依赖已选会话(冷启动
        // 断网 + 无会话时,对话区是唯一能解释「为什么发不了」的位置)。
        // connecting 有 1.5s 宽限(见 ConnectionNoticeBar),瞬时重连
        // 不闪横幅;down 立即可见。
        if (vm.phase != ConnectionPhase.ready)
          ConnectionNoticeBar(
            phase: vm.phase,
            diagnostic: vm.diagnostic,
            onReconnect: widget.onReconnect,
          ),
        if (vm.lastError != null && !vm.canRetryLastError)
          Semantics(
            liveRegion: true,
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 4),
              padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
              decoration: BoxDecoration(
                color: colors.errorContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: colors.onErrorContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      vm.lastError!,
                      style: TextStyle(
                        color: colors.onErrorContainer,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: tr.chat.dismissErrorTooltip,
                    onPressed: vm.dismissLastError,
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            ),
          ),
        // R4 多选操作条:挂在 composer 正上方(不遮挡输入区;底部
        // safe area 仍由下方 composer 自己的 SafeArea 消费)。
        if (widget.selection != null)
          AnimatedBuilder(
            animation: widget.selection!,
            builder: (context, _) {
              final sel = widget.selection!;
              if (!sel.active) return const SizedBox.shrink();
              return _SelectionBar(
                key: const ValueKey('selection-bar'),
                count: sel.count,
                onCopy: _copySelection,
                onCancel: sel.exit,
              );
            },
          ),
        // 离线待发送队列条(仅当当前会话存在待发项时渲染)。
        if (widget.outbox != null && sid != null)
          AnimatedBuilder(
            animation: widget.outbox!,
            builder: (context, _) {
              final queued = widget.outbox!.forSession(sid);
              if (queued.isEmpty) return const SizedBox.shrink();
              final scheme = Theme.of(context).colorScheme;
              return Container(
                key: const ValueKey('pending-outbox-bar'),
                margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: .75),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in queued)
                      Row(
                        children: [
                          Icon(
                            item.sending
                                ? Icons.sync
                                : Icons.schedule_send_outlined,
                            size: 16,
                            color: scheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.text.isEmpty
                                  ? tr.chat.pendingSendQueued
                                  : '${item.text} · ${tr.chat.pendingSendQueued}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                          if (item.lastError != null && !item.sending)
                            TextButton(
                              onPressed: () => unawaited(widget.outbox!.flush()),
                              child: Text(tr.chat.reloadAction),
                            ),
                          if (!item.sending)
                            TextButton(
                              onPressed: () => widget.outbox!.cancel(item.id),
                              child: Text(tr.chat.cancelPendingSend),
                            ),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: UpgradeComposer(
              key: ValueKey('composer-${sid ?? 'none'}'),
              running: vm.selectedRunning,
              canSend: vm.canSend,
              canCompose: vm.canCompose,
              allowOfflineQueue: widget.outbox != null && vm.canCompose,
              // 输入归属 pane:命令菜单回填 '/name ' + 聚焦续输(会话切换清空)。
              controller: _composerController,
              focusNode: _composerFocus,
              // ── web InputBar 对齐:上方行(工作区 + 工作模式) ──
              // 仅 blank 会话(尚未开始)渲染 —— web hero 形态专属;会话一旦
              // 开始,工作区/预设都已固定,上方行整体隐藏(用户诉求)。
              workspaceLabel: !vm.selectedBlank
                  ? null
                  : _workspaceLabelOf(vm, widget.workspaces),
              onSwitchWorkspace:
                  (widget.workspaces == null || widget.onNewSession == null)
                  ? null
                  : () => _pickWorkspace(
                      context,
                      vm: vm,
                      store: widget.workspaces!,
                      onNewSession: widget.onNewSession,
                    ),
              workModeLabel: (widget.agentPresets == null || !vm.selectedBlank)
                  ? null
                  : _workModeLabel(),
              // web 语义:运行会话保持开始时的预设;blank 会话才可切换
              //(非 blank 时 chip 本身已不渲染,此标志仅兜底)。
              workModeLocked: !vm.selectedBlank,
              onSwitchWorkMode:
                  (widget.agentPresets == null ||
                      sid == null ||
                      !vm.selectedBlank)
                  ? null
                  : () => _pickWorkMode(
                      context,
                      sessionId: sid,
                      store: widget.agentPresets!,
                      currentId: vm.selectedAgentPreset,
                      onChanged: _loadRoster,
                    ),
              // ── web InputBar 对齐:底部工具行(terminal 命令 / 权限 / 模型) ──
              onAddCommand: (widget.commands == null || sid == null)
                  ? null
                  : () => _openCommandMenu(sid, widget.commands!),
              // 权限切换依赖 commands/execute 通道:目录域缺席 → 不渲染 chip
              //(无法落地的切换入口只会误导)。
              permissionLabel: (sid == null || widget.commands == null)
                  ? null
                  : (vm.selectedPermissionPreset ?? 'default'),
              onSwitchPermission: (sid == null || widget.commands == null)
                  ? null
                  : () => _pickPermission(
                      context,
                      sessionId: sid,
                      current: vm.selectedPermissionPreset ?? 'default',
                      commands: widget.commands!,
                    ),
              modelLabel: widget.actions?.onLoadModelLabel == null
                  ? null
                  : (_modelName ?? ''),
              onPickModel: (widget.actions?.onPickModel == null)
                  ? null
                  : () {
                      widget.actions!.onPickModel!();
                      // 选择器异步应用后回读当前模型名(无完成信号,延迟重拉)。
                      Future.delayed(
                        const Duration(milliseconds: 1200),
                        _loadModelLabel,
                      );
                    },
              imageIntake: widget.imageIntake,
              imageLimits: widget.imageLimits != null
                  ? () => widget.imageLimits!(vm.selectedId)
                  : null,
              // 草稿图持久化回路(带图草稿恢复失败修复):挂载恢复 +
              // 变更落盘都绑定当前会话 id;composer 按会话 keyed 重挂载,
              // 迟到的旧会话恢复由 mounted 守卫丢弃。
              initialImagesLoader:
                  (sid == null || widget.draftStore == null)
                      ? null
                      : () => widget.draftStore!.readImages(sid),
              onImagesChanged: (widget.draftStore == null || sid == null)
                  ? null
                  : (images) => widget.draftStore!.writeImages(sid, images),
              onSend: (text, images, {required steer}) async {
                final sid = vm.selectedId;
                if (sid == null) return;
                // 离线普通消息(非斜杠命令)立即入队,恢复 ready 后自动按 FIFO 冲刷。
                if (!vm.canSend &&
                    widget.outbox != null &&
                    commandNameOf(text) == null) {
                  widget.outbox!.enqueue(
                    sessionId: sid,
                    text: text,
                    images: images,
                    steer: steer,
                  );
                  return;
                }
                // 斜杠仲裁(web matchEnter 对齐):首 token 命中宿主命令目录 →
                // commands/execute(裸/带参皆然);skill 行/未知行放行走
                // prompt(host pre-step 识别 '/name')。命令域缺席则不仲裁。
                final store = widget.commands;
                final name = commandNameOf(text);
                if (store != null && name != null) {
                  final dir = await store.listCommands(sid);
                  // 目录降级:agent-busy(子代理会话)按 web 语义视为空目录
                  // 放行走 prompt;其余失败强拒绝(web ensureReady 拒绝提交)。
                  if (dir.isDegraded && !dir.isAgentBusy) {
                    throw CommandExecuteException(
                      tr.chat.commandDirectoryNotReady(name),
                    );
                  }
                  final hit =
                      !dir.isDegraded &&
                      dir.commands.any((c) => c.name == name);
                  if (hit) {
                    // execute 目录内预校验(缓存已被上面的 listCommands 填好);
                    // 失败抛 → composer 内联错误,输入保留可重试。带图时
                    // images 随命令上行(宿主侧仅 input.images 命令接受,
                    // 如 /goal /plan;其余命令宿主会拒绝并回流错误)。
                    await store.execute(
                      sid,
                      text.trim(),
                      images: images.isNotEmpty ? images : null,
                    );
                    return; // 成功 → composer 清空输入
                  }
                }
                // 带图消息:走 imageSender(promptWithImages,base64 上行 +
                // 本地预拒);不做乐观占位 —— 图片节点的真帧(user/message
                // 携带 refs)很快回流,占位文本泡会闪一下错误形态。
                if (images.isNotEmpty) {
                  final senderWithImages = ChatSenderBinding.imageSenderOf(
                    context,
                  );
                  await senderWithImages(sid, text, images, steer);
                  return;
                }
                // 发送/插话同一回调;错误由组件内联映射展示。
                final senderWithSteer = ChatSenderBinding.senderWithSteerOf(
                  context,
                );
                await vm.send(text, (id, t) => senderWithSteer(id, t, steer));
              },
              onCancel:
                  (widget.onCancelSession != null && vm.selectedId != null)
                  ? () => widget.onCancelSession!(vm.selectedId!)
                  : null,
              onCommandIntent: widget.commands == null
                  ? null
                  : (query) {
                      final sid = vm.selectedId;
                      if (sid == null || query.isEmpty) return;
                      // 占位回调:真正菜单经底部 sheet 打开(见页头动作区)。
                    },
            ),
          ),
        ),
      ],
    );
  }
}

/// 多选操作条(R4):已选 N 条 + 复制 + 取消;仅 selection.active 时渲染。
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    super.key,
    required this.count,
    required this.onCopy,
    required this.onCancel,
  });

  final int count;
  final VoidCallback onCopy;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                tr.chat.selectedCount(count),
                style: TextStyle(
                  fontSize: 13,
                  color: colors.onSecondaryContainer,
                ),
              ),
            ),
          ),
          IconButton(
            key: const ValueKey('selection-copy'),
            tooltip: tr.chat.copySelectedTooltip,
            onPressed: onCopy,
            icon: const Icon(Icons.copy_rounded, size: 20),
          ),
          IconButton(
            key: const ValueKey('selection-cancel'),
            tooltip: tr.chat.cancelSelectionTooltip,
            onPressed: onCancel,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(
      duration: const Duration(milliseconds: 2000),
      content: Text(message),
    ),
  );
}

/// 交互帧面板:审批卡 + 问答表单 + 队列 Dock。
/// 刷新安全(硬性纪律 —— 交互卡不因界面刷新丢渲染):
/// - initState 先用 store.current* 快照播种(错过流事件也能自愈:
///   重连重放 pending 帧发生在面板挂载之前时,纯 listen 会永远漏渲染);
/// - 订阅随 vm.interactor 引用变化重挂(vm 是 Listenable,面板随其重建);
/// - 问答表单/审批卡以 rpcId 为 key,列表增删不丢已选/已输入状态;
/// - 切换会话时从快照重读当前会话队列(队列流只在变更时推送)。
class _InteractorPane extends StatefulWidget {
  const _InteractorPane({
    required this.vm,
    this.cordis,
    this.onApproval,
    this.onQuestion,
    this.onQueueRemove,
    this.onQueueSteer,
  });
  final ChatViewModel vm;

  /// 动态 Cordis 插件域:当前会话的待审批请求 → 内联审批卡
  /// (与工具审批卡同区;跨会话审批走侧栏插件面板)。
  final CordisStoreView? cordis;
  final Future<void> Function(PendingApproval a, bool allow)? onApproval;
  final Future<String?> Function(
    PendingQuestion q,
    List<QuestionAnswerDraft> drafts,
  )?
  onQuestion;
  final void Function(Map<String, dynamic> item)? onQueueRemove;

  /// 插话:把排队项提升为 steering(session.updateQueue kind:'steer')。
  final void Function(Map<String, dynamic> item)? onQueueSteer;

  @override
  State<_InteractorPane> createState() => _InteractorPaneState();
}

class _InteractorPaneState extends State<_InteractorPane> {
  List<PendingApproval> _approvals = const [];
  List<PendingQuestion> _questions = const [];
  List<Map<String, dynamic>> _queue = const [];
  InteractorStore? _subscribedTo;
  final _subs = <StreamSubscription<dynamic>>[];
  String? _selectedId;

  // ── Cordis 插件审批(独立于 InteractorStore 的另一通道)──
  CordisStoreView? _cordisSubscribedTo;
  StreamSubscription<CordisSnapshot>? _cordisSub;
  List<CordisApprovalRequest> _cordisApprovals = const [];
  final Set<String> _cordisBusy = {};

  @override
  void initState() {
    super.initState();
    widget.vm.addListener(_onVmChanged);
    _connect();
    _connectCordis();
  }

  void _onVmChanged() {
    if (!mounted) return;
    // interactor 换引用(测试注入/未来重装)→ 重挂订阅。
    if (widget.vm.interactor != _subscribedTo) {
      _connect();
    }
    // cordis 域换引用 → 重挂订阅(同上)。
    if (!identical(widget.cordis, _cordisSubscribedTo)) {
      _connectCordis();
    }
    // 会话切换 → 交互卡/队列按新选中会话从快照重读(跨会话的卡不在
    // 当前会话渲染 —— 用户进入该会话时才见,M5 门控语义)。
    if (widget.vm.selectedId != _selectedId) {
      _selectedId = widget.vm.selectedId;
      final it = _subscribedTo;
      final sid = _selectedId;
      setState(() {
        _approvals = (it?.currentApprovals ?? const <PendingApproval>[])
            .where((a) => a.sessionId == sid)
            .toList();
        _questions = (it?.currentQuestions ?? const <PendingQuestion>[])
            .where((q) => q.sessionId == sid)
            .toList();
        _queue = (sid != null)
            ? (it?.currentQueues[sid] ?? const [])
            : const [];
        _refilterCordis();
      });
    }
  }

  void _connect() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    final it = widget.vm.interactor;
    _subscribedTo = it;
    if (it == null) {
      _approvals = const [];
      _questions = const [];
      _queue = const [];
      return;
    }
    // 播种:current* 是最新收敛快照(广播流不重放,纯 listen 会漏)。
    // 只保留当前选中会话的卡(M5:跨会话交互不在别人的会话里弹)。
    _selectedId = widget.vm.selectedId;
    final sid0 = _selectedId;
    _approvals = it.currentApprovals.where((a) => a.sessionId == sid0).toList();
    _questions = it.currentQuestions.where((q) => q.sessionId == sid0).toList();
    _queue = sid0 == null ? const [] : (it.currentQueues[sid0] ?? const []);
    _subs.add(
      it.approvals.listen((l) {
        if (mounted) {
          setState(
            () => _approvals = l
                .where((a) => a.sessionId == widget.vm.selectedId)
                .toList(),
          );
        }
      }),
    );
    _subs.add(
      it.questions.listen((l) {
        if (mounted) {
          setState(
            () => _questions = l
                .where((q) => q.sessionId == widget.vm.selectedId)
                .toList(),
          );
        }
      }),
    );
    _subs.add(
      it.queues.listen((m) {
        final sid = widget.vm.selectedId;
        if (mounted && sid != null) {
          setState(() => _queue = m[sid] ?? const []);
        }
      }),
    );
  }

  @override
  void dispose() {
    widget.vm.removeListener(_onVmChanged);
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _cordisSub?.cancel();
    super.dispose();
  }

  // ── Cordis 插件审批:播种 + 订阅(与 interactor 同款刷新安全纪律)──

  void _connectCordis() {
    final cordis = widget.cordis;
    if (identical(cordis, _cordisSubscribedTo)) return;
    _cordisSub?.cancel();
    _cordisSubscribedTo = cordis;
    if (cordis == null) {
      _cordisApprovals = const [];
      return;
    }
    _selectedId = widget.vm.selectedId;
    _refilterCordis();
    _cordisSub = cordis.snapshots.listen((_) {
      if (mounted) {
        setState(() => _refilterCordis());
      }
    });
  }

  /// 当前选中会话拥有的待审批请求(M5 门控:跨会话审批不在此渲染)。
  void _refilterCordis() {
    final cordis = _cordisSubscribedTo;
    final sid = widget.vm.selectedId;
    _cordisApprovals = (cordis?.snapshot.approvals ?? const [])
        .where((a) => sid != null && a.agentId == sid)
        .toList();
  }

  Future<void> _onCordisApprove(
    String requestId, {
    bool approveFutureVersions = false,
  }) async {
    final cordis = _cordisSubscribedTo;
    if (cordis == null) return;
    if (_cordisBusy.contains(requestId)) return;
    setState(() => _cordisBusy.add(requestId));
    try {
      final result = await cordis.approve(
        requestId,
        approveFutureVersions: approveFutureVersions,
      );
      if (!mounted) return;
      if (!result.ok && result.message != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(result.message!)));
      }
    } finally {
      if (mounted) setState(() => _cordisBusy.remove(requestId));
    }
  }

  Future<void> _onCordisDecline(String requestId) async {
    final cordis = _cordisSubscribedTo;
    if (cordis == null) return;
    if (_cordisBusy.contains(requestId)) return;
    setState(() => _cordisBusy.add(requestId));
    try {
      final result = await cordis.decline(requestId);
      if (!mounted) return;
      if (!result.ok && result.message != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(result.message!)));
      }
    } finally {
      if (mounted) setState(() => _cordisBusy.remove(requestId));
    }
  }

  @override
  Widget build(BuildContext context) {
    // 多卡并存时限高滚动:待办审批/问答/队列可能同时堆积,不限高会把
    // composer 挤出屏幕(Column 溢出);限到视口 45%,内部滚动。
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .45,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Cordis 插件审批卡(当前会话 = 拥有者才渲染;批准 = 启动
            // Host 半,带 client 半的包之后在插件面板显示「网页待挂」)。
            for (final a in _cordisApprovals)
              CordisApprovalCard(
                key: ValueKey('cordis-inline-${a.requestId}'),
                approval: a,
                busy: _cordisBusy.contains(a.requestId),
                onApprove: (requestId, {approveFutureVersions = false}) =>
                    _onCordisApprove(
                      requestId,
                      approveFutureVersions: approveFutureVersions,
                    ),
                onDecline: _onCordisDecline,
              ),
            ApprovalCards(
              approvals: _approvals,
              onRespond: (a, allow) =>
                  widget.onApproval?.call(a, allow) ?? Future<void>.value(),
            ),
            for (final q in _questions)
              QuestionForm(
                key: ValueKey('question-form-${q.rpcId}'),
                question: q,
                onSubmit: (drafts) =>
                    widget.onQuestion?.call(q, drafts) ?? Future.value(null),
              ),
            QueueDock(
              items: _queue,
              running: widget.vm.selectedRunning,
              onRemove: widget.onQueueRemove,
              onSteer: widget.onQueueSteer,
            ),
          ],
        ),
      ),
    );
  }
}

/// composer 插话/发送统一入口壳(sender 必备,steerSender 可选;缺省插话
/// 退化为 queue)。由 SinglemanApp 注入,composer 经 dependOnInherited 取用。
class ChatSenderBinding extends InheritedWidget {
  const ChatSenderBinding({
    super.key,
    required this.sender,
    this.steerSender,
    this.imageSender,
    required super.child,
  });

  final Future<void> Function(String sessionId, String text) sender;
  final Future<void> Function(String sessionId, String text, bool steer)?
  steerSender;

  /// 带图发送(M4):null = 集成方未提供,图路径报错而非静默丢图。
  final Future<void> Function(
    String sessionId,
    String text,
    List<PendingImage> images,
    bool steer,
  )? imageSender;

  /// 带图入口:缺省时抛错(composer 内联展示),不退化为纯文本发送 ——
  /// 静默丢图比报错更糟。
  static Future<void> Function(
      String sessionId, String text, List<PendingImage> images, bool steer)
  imageSenderOf(BuildContext context) {
    final w = context.dependOnInheritedWidgetOfExactType<ChatSenderBinding>();
    assert(w != null, 'ChatSenderBinding missing in tree');
    final withImages = w!.imageSender;
    if (withImages != null) return withImages;
    return (id, text, images, steer) =>
        throw StateError(tr.chat.imagesNotSupported);
  }

  /// 便捷取用:普通发送(命令/skill/权限切换等 prompt 语义,无插话)。
  static Future<void> Function(String sessionId, String text) of(
    BuildContext context,
  ) {
    final w = context.dependOnInheritedWidgetOfExactType<ChatSenderBinding>();
    assert(w != null, 'ChatSenderBinding missing in tree');
    return w!.sender;
  }

  /// W2:composer 插话/发送统一入口;steerSender 缺席时插话退化为 queue。
  static Future<void> Function(String sessionId, String text, bool steer)
  senderWithSteerOf(BuildContext context) {
    final w = context.dependOnInheritedWidgetOfExactType<ChatSenderBinding>();
    assert(w != null, 'ChatSenderBinding missing in tree');
    final withSteer = w!.steerSender;
    final plain = w.sender;
    if (withSteer != null) return withSteer;
    return (id, text, steer) => plain(id, text);
  }

  @override
  bool updateShouldNotify(ChatSenderBinding oldWidget) =>
      oldWidget.sender != sender;
}
