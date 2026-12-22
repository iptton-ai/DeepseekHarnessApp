// UpgradeComposer — W2-A composer 升级(独立交付组件,不动 _Composer)。
//
// 集成方摆放:替换 lib/ui/chat_screen.dart 里 _Composer 的位置(消息流下方、
// 交互面板下方),传入当前会话的 running / canSend(取自 ChatViewModel 与
// SessionSummary.running)与回调束。回调契约见文件尾「集成契约」。
//
// 行为(W2-A 规格 + web InputBar 对齐):
// - 上方行(可注入):当前工作区 chip(可切换)+ 工作模式 chip(Agent 预设,
//   会话开始后只读)—— 对齐 web conversation.hero.workspaceRow
// - 多行输入:移动端回车换行(全按钮化,无 busyEnter 快捷键依赖);
//   桌面 Enter 发送、Shift+Enter 换行,输入法 composing 期不拦截
// - 底部工具行:左 terminal 图标(命令与技能菜单唯一入口,图标取自原
//   标题栏 terminal;用户诉求:全 app 只保留这一个命令入口)/ 添加图片 /
//   权限切换 chip;右模型切换 chip / 发送 / 停止 —— 对齐 web InputBar.row
// - 斜杠命令检测:文本以 '/' 开头 → 输入框上方出现集成方注入的
//   commandMenu;未注入时不显示开发占位内容;query 经 onCommandIntent 上抛
// - 图片附件(M4 收尾,2026-08-22):imageIntake 注入 → 工具行「添加图片」
//   button内部拾取,草稿图自持(AttachmentRail 缩略图栏 + 移除 + 预览),
//   imageLimits 提供者做 intake 预检(web InputBar.intakeImages 对齐);
//   发送时随 onSend(text, images, steer) 上抛 —— 集成方分流:
//   斜杠命令命中目录 → commands/execute images 参数;/goal /plan 是宿主
//   声明接受图的仅有命令;否则 session.prompt 图片块。
// - 草稿图持久化(2026-09-11 修复「带图草稿恢复失败」):组件挂载时经
//   initialImagesLoader 异步恢复该会话的持久化草稿图(用户已动手则弃迟
//   到结果);每次变更(拾取/移除/发送清空)经 onImagesChanged 上抛给
//   集成方落盘 —— 恢复本身不上抛(存储已有该内容)。
// - 发送失败:内联错误(role=alert,文案经 promptErrorMessage 映射),保留输入可
//   重试;成功清空输入与图片草稿
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/attachments.dart';
import 'package:singleman/sessions/prompt_modes.dart';
import 'package:singleman/ui/attachment_rail.dart';
import 'package:singleman/ui/image_intake.dart';

/// 从发送异常提取业务错误码;非业务异常返回 null(走兜底文案)。
///
/// 业务错误在 ApiClient 折叠为 [RpcBusinessError],其 error 是生成的 sealed
/// RpcError;code 取 toJson 的 'code' 键(对 codegen 变化稳健)。
String? promptErrorCode(Object error) {
  if (error is RpcBusinessError) {
    final code = error.error.toJson()['code'];
    if (code is String) return code;
  }
  return null;
}

class UpgradeComposer extends StatefulWidget {
  const UpgradeComposer({
    super.key,
    required this.running,
    required this.canSend,
    this.canCompose = true,
    this.allowOfflineQueue = false,
    required this.onSend,
    this.onCancel,
    this.onCommandIntent,
    this.commandMenu,
    this.imageIntake,
    this.imageLimits,
    this.initialImagesLoader,
    this.onImagesChanged,
    this.controller,
    this.focusNode,
    this.hintText,
    // ── web InputBar 对齐(上方行:工作区 + 工作模式) ──
    this.workspaceLabel,
    this.onSwitchWorkspace,
    this.workModeLabel,
    this.workModeLocked = false,
    this.onSwitchWorkMode,
    // ── web InputBar 对齐(底部工具行:+ 命令 / 权限 / 模型) ──
    this.onAddCommand,
    this.permissionLabel,
    this.onSwitchPermission,
    this.modelLabel,
    this.onPickModel,
  });

  /// 当前会话 running 状态(host/session-status 折叠而来;集成方从选中会话
  /// SessionSummary.running 取)。
  final bool running;

  /// 是否可发送(连接就绪 + 已选会话等;集成方从 ChatViewModel.canSend 取)。
  final bool canSend;

  /// 是否可编辑消息。与 [canSend] 分离,使会话在断线/重连期仍可
  /// 继续写草稿;无有效选中会话时集成方应传 false。默认 true 保持
  /// 独立构造点的向后兼容。
  final bool canCompose;

  /// 是否允许在离线时点击发送并入队(PendingOutbox)。
  final bool allowOfflineQueue;

  /// 发送回调:steer=true 走 session.prompt mode:'steer'(插话),否则
  /// mode:'queue'。失败抛异常 → 内联错误(steer-unavailable / agent-busy 等)。
  /// images = composer 草稿图(可空列表):集成方分流 —— 斜杠命令命中目录 →
  /// commands/execute 的 images 参数;否则 session.prompt 图片块。
  final Future<void> Function(
    String text,
    List<PendingImage> images, {
    required bool steer,
  }) onSend;

  /// 停止回调(对应 session.cancel;仅 running 且非空时渲染,非 running 禁用)。
  final VoidCallback? onCancel;

  /// 斜杠命令查询回调:文本以 '/' 开头时 query = '/' 后内容(trim);
  /// 退出斜杠态时回调 ''。随输入变化去重触发。
  final void Function(String query)? onCommandIntent;

  /// 图片拾取器(注入 → 工具行渲染「添加图片」;null = 功能关闭)。
  /// 拾取在组件内完成,草稿图自持 + rail 展示 + 发送随 onSend 上抛。
  final ImageIntakeView? imageIntake;

  /// 宿主图片限额提供者(选中会话的 imageLimits 投影;null/返回 null =
  /// 未装载历史,预检退化为服务端权威)。
  final AttachmentLimits? Function()? imageLimits;

  /// 草稿图恢复器(挂载时调用一次,返回该会话的持久化草稿图;null =
  /// 功能关闭)。恢复应用有守卫:用户已拾取/移除过则弃迟到结果。
  final Future<List<PendingImage>> Function()? initialImagesLoader;

  /// 草稿图变更上抛(拾取追加/移除/发送清空后调用,载荷为当前全量;
  /// 挂载恢复不上抛)。集成方落盘到会话草稿。
  final void Function(List<PendingImage> images)? onImagesChanged;

  /// 命令菜单本体(集成方注入;null 时不渲染菜单区)。
  final Widget? commandMenu;

  /// 可选外部控制器(命令菜单选中命令/skill 后插入 '/name ' 文本用;
  /// null 则内部自建并自管生命周期)。
  final TextEditingController? controller;

  /// 可选外部焦点节点(集成方插入文本后 requestFocus 拉起键盘续输参数;
  /// null 则内部自建并自管生命周期)。与 [controller] 同款注入模式。
  final FocusNode? focusNode;

  /// 输入框占位文本(null = 用当前语言的 [ChatL10n] 缺省占位)。
  /// 构造参数保持 const 可用:文案取运行期值不能做 const 默认参。
  final String? hintText;

  // ── 上方行(web conversation.hero.workspaceRow 对齐) ──

  /// 当前工作区名(null = 集成方无工作区域 → 不渲染 chip)。
  final String? workspaceLabel;

  /// 打开工作区切换(web WorkspaceChip → workspace picker)。
  final VoidCallback? onSwitchWorkspace;

  /// 当前工作模式名(Agent 预设;null = 域不可用 → 不渲染 chip)。
  final String? workModeLabel;

  /// 会话已开始,预设固定(web:运行会话保持开始时的预设;chip 只读)。
  final bool workModeLocked;

  /// 打开工作模式选择(web conversation.hero.agentPreset)。
  final VoidCallback? onSwitchWorkMode;

  // ── 底部工具行(web InputBar.row 对齐) ──

  /// 打开命令与技能菜单(web input.commands → 命令/技能菜单;全 app 唯一
  /// 入口,terminal 图标)。
  final VoidCallback? onAddCommand;

  /// 当前访问模式/权限名(null = 集成方无命令域 → 不渲染 chip)。
  final String? permissionLabel;

  /// 打开权限选择(web PermissionSelect;/permission 斜杠命令落地)。
  final VoidCallback? onSwitchPermission;

  /// 当前模型名(null = 不渲染;空串渲染占位「模型」)。
  final String? modelLabel;

  /// 打开模型选择(web conversation.input.model slot)。
  final VoidCallback? onPickModel;

  @override
  State<UpgradeComposer> createState() => _UpgradeComposerState();
}

class _UpgradeComposerState extends State<UpgradeComposer> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  String? _error;
  bool _sending = false;
  String? _lastEmittedQuery;

  /// 草稿图(组件自持;发送成功清空,失败保留可重试)。
  /// 会话切换由外层 key 重挂载自然清空(composer 按会话 id keyed)。
  final List<PendingImage> _images = <PendingImage>[];
  bool _picking = false;

  /// 用户是否动过草稿图(拾取/移除/发送清空):置位后迟到的挂载恢复
  /// 一律弃用 —— 用户的新意图优先于磁盘旧稿。
  bool _imagesTouched = false;

  @override
  void initState() {
    super.initState();
    _restoreDraftImages();
  }

  /// 挂载恢复该会话的持久化草稿图(带图草稿恢复失败修复)。失败/迟到/
  /// 用户已动手/无内容 → 静默放弃。
  Future<void> _restoreDraftImages() async {
    final loader = widget.initialImagesLoader;
    if (loader == null) return;
    List<PendingImage> restored;
    try {
      restored = await loader();
    } on Object {
      return; // 尽力而为:读不出当没有。
    }
    if (!mounted || _imagesTouched || _images.isNotEmpty || restored.isEmpty) {
      return;
    }
    setState(() => _images.addAll(restored));
  }

  /// 草稿图变更统一出口:置 touched 标记 + 全量上抛集成方落盘。
  void _notifyImagesChanged() {
    _imagesTouched = true;
    widget.onImagesChanged?.call(List.of(_images));
  }

  @override
  void dispose() {
    if (widget.focusNode == null) _focus.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  String get _text => _controller.text;

  /// 斜杠查询:文本以 '/' 开头(允许前导空白)→ '/' 之后内容 trim;否则 null。
  String? get _slashQuery {
    final t = _text.trimLeft();
    if (!t.startsWith('/')) return null;
    return t.substring(1).trim();
  }

  bool get _slashActive => _slashQuery != null;

  bool get _canQueueOffline => widget.allowOfflineQueue && widget.canCompose;

  /// 主按钮可用性:(可发送或允许离线入队) + (有文本或有图)+ 不在发送中
  /// (web InputBar.empty 对齐:文本空白且无附件才算空)。
  bool get _canPrimary =>
      (widget.canSend || _canQueueOffline) &&
      (_text.trim().isNotEmpty || _images.isNotEmpty) &&
      !_sending;

  void _onChanged(String _) {
    setState(() => _error = null); // 重新输入即清除旧错误
    _emitCommandIntent();
  }

  /// 斜杠查询变化才上抛(去重;退出斜杠态抛 '')。
  void _emitCommandIntent() {
    final q = _slashQuery ?? '';
    if (q == _lastEmittedQuery) return;
    _lastEmittedQuery = q;
    widget.onCommandIntent?.call(q);
  }

  Future<void> _send() async {
    if (_sending || (!widget.canSend && !_canQueueOffline)) return;
    final sentValue = _controller.value;
    final text = sentValue.text.trim();
    final images = List<PendingImage>.of(_images);
    if (text.isEmpty && images.isEmpty) return;
    // 发送恒走队列(web busyEnter 默认 queue):AI 运行中发消息进 Queue,
    // 想插话去队列 Dock 按每条的「插话」(session.updateQueue kind:steer)。
    setState(() => _sending = true);
    try {
      await widget.onSend(text, images, steer: false);
      if (!mounted) return;
      // 发送在途时用户可继续写下一条。只有文本、选区与 composing
      // 区域都仍等于发送快照时才清空,避免覆盖新输入。
      if (_controller.value == sentValue) {
        _controller.clear();
      }
      setState(() {
        _error = null;
        _sending = false;
        // 图片只在成功后清空(失败保留草稿可重试)。
        if (images.isNotEmpty) {
          _images.removeWhere(images.contains);
          _notifyImagesChanged(); // 草稿图清空落盘(文本经 controller 清)。
        }
      });
      _emitCommandIntent(); // 清空后斜杠态退出,通知菜单关闭
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _describeError(e);
        _sending = false;
      });
    }
  }

  /// 拾取草稿图:imageIntake 拉起选择器 → 限额预检(有提供者时)→
  /// 追加进 rail。取消/全拒 = no-op;预检失败 → 内联错误(web
  /// intakeImages toast 的内联对应物),不动已有草稿。
  Future<void> _pickImages() async {
    final intake = widget.imageIntake;
    if (intake == null || _picking) return;
    setState(() {
      _picking = true;
      _error = null;
    });
    List<PendingImage> picked;
    try {
      picked = await intake.pickFromGallery();
    } on ImageIntakeException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _picking = false;
      });
      return;
    }
    if (!mounted) return;
    if (picked.isEmpty) {
      setState(() => _picking = false);
      return; // 用户取消/全部被拒,静默。
    }
    final limits = widget.imageLimits?.call();
    if (limits != null) {
      final merged = <PendingImage>[..._images, ...picked];
      final err = validateImages(merged, limits);
      if (err != null) {
        setState(() {
          _error = err;
          _picking = false;
        });
        return;
      }
    }
    setState(() {
      _images.addAll(picked);
      _picking = false;
    });
    _notifyImagesChanged(); // 草稿图落盘(切会话/重启可恢复)。
  }

  String _describeError(Object e) {
    final code = promptErrorCode(e);
    final server = e is RpcBusinessError ? e.error.toJson()['message'] : null;
    final serverMessage = server is String && server.isNotEmpty ? server : null;
    if (code == null && serverMessage == null) {
      // 非业务异常:直出异常原文,便于排查。
      return tr.chat.sendFailedFallback(e);
    }
    return promptErrorMessage(code, serverMessage: serverMessage);
  }

  bool get _hasActiveComposing {
    final composing = _controller.value.composing;
    return composing.isValid && !composing.isCollapsed;
  }

  /// 软键盘 action 兜底:移动端保持换行;桌面端在非组字、未按
  /// Shift 时发送。物理键盘走 [_handleComposerKeyEvent]。
  void _onSubmitted(String _) {
    if (_isDesktop &&
        !HardwareKeyboard.instance.isShiftPressed &&
        !_hasActiveComposing) {
      _send();
    }
  }

  KeyEventResult _handleComposerKeyEvent(FocusNode _, KeyEvent event) {
    if (!_isDesktop ||
        !widget.canCompose ||
        event is! KeyDownEvent ||
        (event.logicalKey != LogicalKeyboardKey.enter &&
            event.logicalKey != LogicalKeyboardKey.numpadEnter)) {
      return KeyEventResult.ignored;
    }

    // Enter 在输入法组字期是「确认候选」,必须留给 IME。
    if (_hasActiveComposing) return KeyEventResult.ignored;

    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isShiftPressed) {
      _insertNewline();
      return KeyEventResult.handled;
    }
    if (keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }

    _send();
    return KeyEventResult.handled;
  }

  void _insertNewline() {
    final value = _controller.value;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    final text = value.text.replaceRange(selection.start, selection.end, '\n');
    _controller.value = value.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: selection.start + 1),
      composing: TextRange.empty,
    );
    _onChanged(text);
  }

  bool get _isDesktop {
    switch (Theme.of(context).platform) {
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        return true;
      default:
        // 不逐个枚举 android/iOS/fuchsia:TargetPlatform.ohos 是 OHOS fork
        // 独有成员,枚举写法在上游 Flutter(F-Droid 构建)编译不过;
        // default 下 ohos → false,与原判一致。
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stopEnabled = widget.running && !_sending;
    final colors = theme.colorScheme;
    final hasTopRow =
        widget.workspaceLabel != null || widget.workModeLabel != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow.withValues(alpha: .96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: widget.running
              ? colors.tertiary.withValues(alpha: .42)
              : colors.outlineVariant.withValues(alpha: .65),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: .06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // web 对齐:输入框上方行(hero workspaceRow)—— 当前工作区 + 工作模式。
          if (hasTopRow) _buildTopRow(theme),
          if (_slashActive && widget.commandMenu != null) _buildCommandMenu(),
          // 草稿图缩略图栏(web ComposerAttachments rail 的对应物)。
          if (_images.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AttachmentRail(
                images: _images,
                onRemove: (i) {
                  setState(() => _images.removeAt(i));
                  _notifyImagesChanged(); // 草稿图落盘。
                },
              ),
            ),
          // 输入区独立成行(web InputBar textarea + mirror)。
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _handleComposerKeyEvent,
            child: TextField(
              key: const ValueKey('composer-input'),
              controller: _controller,
              focusNode: _focus,
              enabled: widget.canCompose,
              minLines: 1,
              maxLines: 4,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              onChanged: _onChanged,
              onSubmitted: _onSubmitted,
              decoration: InputDecoration(
                // Composer 自身已是完整输入卡片；局部移除全局表单的 filled
                // 外框，避免出现「卡片边框套输入框边框」的双重描边。
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                // placeholder 恒单行(用户诉求:长提示折两行把默认
                // 高度撑得太高)—— 用 hint widget 强制 maxLines:1 +
                // 省略号,hintText 字符串会跟随输入框 maxLines 折行。
                hint: Text(
                  widget.hintText ?? tr.chat.composerPlaceholder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: theme.hintColor, fontSize: 15),
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // web 对齐:底部工具行(InputBar.row)—— 左侧 terminal 命令按钮/
          // 图片/权限,右侧模型 + 发送/停止。
          _buildToolbarRow(theme, stopEnabled),
          if (_error != null)
            Semantics(
              liveRegion: true,
              container: true,
              child: Container(
                key: const ValueKey('composer-error'),
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 16,
                      color: theme.colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  /// 上方行:工作区 chip + 工作模式 chip(web heroWorkspaceRow 对齐)。
  Widget _buildTopRow(ThemeData theme) {
    final ws = widget.workspaceLabel;
    final mode = widget.workModeLabel;
    return Padding(
      padding: const EdgeInsets.only(left: 2, right: 2, bottom: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (ws != null)
            _ComposerChip(
              key: const ValueKey('composer-workspace'),
              icon: Icons.workspaces_outlined,
              label: ws,
              onTap: widget.onSwitchWorkspace,
            ),
          if (mode != null)
            _ComposerChip(
              key: const ValueKey('composer-workmode'),
              icon: Icons.tune,
              label: mode,
              locked: widget.workModeLocked,
              onTap: widget.onSwitchWorkMode,
            ),
        ],
      ),
    );
  }

  /// 底部工具行:左 terminal 命令/图片/权限,右模型/发送/停止(web InputBar.row)。
  ///
  /// 窄屏降级(用户诉求:宽度不足时只显示图标,绝不让文本穿透按钮/Row 溢出):
  /// 余量 ≥220 → chip 带文案;
  /// 余量 ≥100 → 权限/模型 chip 仅图标(完整名进 Tooltip);
  /// 更窄 → 模型 chip 隐藏 + 发送钮收成图标(Tooltip 补「发送」)。
  Widget _buildToolbarRow(ThemeData theme, bool stopEnabled) {
    final perm = widget.permissionLabel;
    final model = widget.modelLabel;
    return LayoutBuilder(
      builder: (context, constraints) {
        // 固定元素宽度账本(与下方渲染分支一一对应,改动需同步):
        // 命令 48 / 图片 2+48 / 权限位 6 / 发送 80 / 模型位 6 / 停止 6+48。
        var fixed = 0.0;
        if (widget.onAddCommand != null) fixed += 48;
        if (widget.imageIntake != null) fixed += 50;
        if (perm != null) fixed += 6;
        fixed += 80;
        if (model != null) fixed += 6;
        if (widget.onCancel != null && widget.running) fixed += 54;
        final remaining = constraints.maxWidth - fixed;
        final chipsIconOnly = remaining < 220;
        final squeezeSend = remaining < 100;
        return Row(
          children: [
            if (widget.onAddCommand != null)
              _ToolIconButton(
                key: const ValueKey('composer-add-command'),
                tooltip: tr.chat.commandsTooltip,
                // 命令与技能菜单唯一入口;图标沿用原标题栏 terminal
                // (用户诉求:移除标题栏入口,只留 composer 这一个)。
                icon: Icons.terminal,
                onTap: widget.onAddCommand,
              ),
            if (widget.imageIntake != null) ...[
              const SizedBox(width: 2),
              _ToolIconButton(
                key: const ValueKey('composer-attach'),
                tooltip: tr.chat.addImageTooltip,
                icon: _picking
                    ? Icons.hourglass_top
                    : Icons.add_photo_alternate_outlined,
                onTap: widget.canCompose ? _pickImages : null,
              ),
            ],
            if (perm != null) ...[
              const SizedBox(width: 6),
              // 权限 chip 不进 Flexible:flex 份额会小于 chip 内在宽度,
              // 把内部 Row(不可收缩的图标/文本)压出溢出 —— 放得下与否
              // 由上面的余量分级保证。
              _ComposerChip(
                key: const ValueKey('composer-permission'),
                icon: _permissionIcon(perm),
                label: _permissionLabel(perm),
                onTap: widget.onSwitchPermission,
                compact: chipsIconOnly,
              ),
            ],
            const Spacer(),
            if (model != null && !squeezeSend)
              // 模型名可长:带文案时进 Flexible 让文本 ellipsize 收缩;
              // 仅图标形态内在宽度固定,同样不进 Flexible(份额平分问题)。
              chipsIconOnly
                  ? _ComposerChip(
                      key: const ValueKey('composer-model'),
                      icon: Icons.memory,
                      label: model.isEmpty ? tr.chat.modelChipPlaceholder : model,
                      onTap: widget.onPickModel,
                      compact: true,
                    )
                  : Flexible(
                      child: _ComposerChip(
                        key: const ValueKey('composer-model'),
                        icon: Icons.memory,
                        label: model.isEmpty ? tr.chat.modelChipPlaceholder : model,
                        onTap: widget.onPickModel,
                      ),
                    ),
            if (model != null && !squeezeSend) const SizedBox(width: 6),
            squeezeSend
                ? Tooltip(
                    message: tr.chat.sendLabel,
                    child: FilledButton(
                      key: const ValueKey('composer-send'),
                      onPressed: _canPrimary ? _send : null,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: _sendSwitcher(),
                    ),
                  )
                : FilledButton.icon(
                    key: const ValueKey('composer-send'),
                    onPressed: _canPrimary ? _send : null,
                    icon: _sendSwitcher(),
                    label: Text(tr.chat.sendLabel),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(80, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                  ),
            if (widget.onCancel != null && widget.running) ...[
              const SizedBox(width: 6),
              // 停止保持 48dp 方块(移动可用性硬性:触控目标 ≥48dp)。
              SizedBox(
                width: 48,
                height: 48,
                child: Tooltip(
                  message: tr.chat.stopLabel,
                  child: FilledButton(
                    key: const ValueKey('composer-stop'),
                    onPressed: stopEnabled ? widget.onCancel : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.error,
                      foregroundColor: theme.colorScheme.onError,
                      minimumSize: const Size(48, 48),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Icon(Icons.stop, size: 22),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  /// 发送钮视觉:发送中转圈,离线排队时时钟纸飞机,平时纸飞机。
  Widget _sendSwitcher() => AnimatedSwitcher(
    duration: const Duration(milliseconds: 160),
    child: _sending
        ? const SizedBox(
            key: ValueKey('sending-spinner'),
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          )
        : Icon(
            key: ValueKey(
              !widget.canSend && _canQueueOffline
                  ? 'send-queued-icon'
                  : 'send-icon',
            ),
            !widget.canSend && _canQueueOffline
                ? Icons.schedule_send_outlined
                : Icons.send,
          ),
  );

  /// 权限值 → 图标(web permissionGlyph 对齐:按档位换盾形)。
  static IconData _permissionIcon(String value) {
    switch (value) {
      case 'read-only':
        return Icons.verified_user_outlined;
      case 'workspace-write':
        return Icons.edit_note_outlined;
      case 'danger-full-access':
        return Icons.gpp_maybe_outlined;
      default:
        return Icons.shield_outlined;
    }
  }

  /// 权限值 → 用户可读名(与 chat 权限档 sheet 共用同一命名空间文案)。
  static String _permissionLabel(String value) {
    switch (value) {
      case 'default':
        return tr.chat.defaultLabel;
      case 'read-only':
        return tr.chat.permissionReadOnly;
      case 'workspace-write':
        return tr.chat.permissionWorkspaceWrite;
      case 'danger-full-access':
        return tr.chat.permissionFullAccess;
      default:
        return value;
    }
  }

  /// 命令菜单由集成方注入;调用处已确保非 null。
  Widget _buildCommandMenu() {
    return KeyedSubtree(
      key: const ValueKey('composer-command-menu'),
      child: widget.commandMenu!,
    );
  }
}

/// composer 内的窄 chip(工作区/工作模式/权限/模型;web WorkspaceChip 与
/// PermissionSelect trigger 的移动端形态):图标 + 单行文本 + 尾随箭头,
/// [locked] 时箭头换成锁(web:会话开始后预设固定只读)。
///
/// [compact](窄屏降级):只显图标,文本/箭头/锁全部让位(完整名进 Tooltip)
/// —— 宽度不足时保住可点击性,绝不撑破工具行。
class _ComposerChip extends StatelessWidget {
  const _ComposerChip({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.locked = false,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool locked;

  /// 紧凑形态:仅图标(Tooltip 补全名)。
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final enabled = onTap != null;
    final chip = Material(
      color: colors.surfaceContainerHigh.withValues(alpha: .9),
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 14 : 10,
              vertical: 7,
            ),
            child: ClipRect(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 15, color: colors.onSurfaceVariant),
                  if (!compact) ...[
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: enabled
                              ? colors.onSurfaceVariant
                              : colors.onSurfaceVariant.withValues(alpha: .6),
                        ),
                      ),
                    ),
                    const SizedBox(width: 3),
                    Icon(
                      locked ? Icons.lock_outline : Icons.keyboard_arrow_down,
                      size: 14,
                      color: colors.onSurfaceVariant.withValues(alpha: .7),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (compact) return Tooltip(message: label, child: chip);
    return chip;
  }
}

/// 底部工具行的方形图标按钮(terminal 命令 / 添加图片);48dp 触控区
/// (移动可用性硬性:≥48dp,同发送/停止)。
class _ToolIconButton extends StatelessWidget {
  const _ToolIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 48,
      height: 48,
      child: Tooltip(
        message: tooltip,
        child: IconButton(
          onPressed: onTap,
          icon: Icon(icon, size: 22),
          style: IconButton.styleFrom(
            foregroundColor: colors.onSurfaceVariant,
            backgroundColor: colors.surfaceContainerHigh.withValues(alpha: .9),
          ),
        ),
      ),
    );
  }
}

// ─── 集成契约 ────────────────────────────────────────────────────────────
// 回调签名:
//   onSend(String text, List<PendingImage> images, {required bool steer}) → Future<void>
//     - steer=true 时集成方调 session.prompt mode:'steer'(插话),否则 mode:'queue';
//     - images 非空时:斜杠命令命中宿主目录 → commands/execute 带 images 参数
//       (仅 /goal /plan 声明接受图);否则 session.prompt 图片块(base64 上行);
//     - 抛 RpcBusinessError(steer-unavailable/agent-busy 等)→ 组件内联展示映射文案;
//     - 成功返回后组件清空输入与图片草稿。
//   onCancel() → void               —— 集成方调 session.cancel(仅中止当前 turn)。
//   onCommandIntent(String query)   —— query='/' 后内容(trim);退出斜杠态回调 ''。
//   imageIntake: ImageIntakeView?   —— 注入拾取器(生产 const ImageIntake();
//                                     测试注假实现)→ 工具行渲染「添加图片」。
//   imageLimits: AttachmentLimits? Function()? —— 选中会话的宿主限额提供者
//                                     (store.attachmentLimitsFor(sid)),预检用。
// 摆放位置:chat_screen.dart _MessagePane 中 _Composer(vm:vm, controller:...) 处,
// 替换为 UpgradeComposer(running: <选中会话 running>, canSend: vm.canSend, ...)。
// 命令菜单需要向输入框插入命令文本(选中 skill/leadingInput 命令后回填
// '/name '):集成方持有并传入 controller + focusNode,即可直接
// controller.text = ... 注入并 requestFocus 拉起键盘续输参数。
