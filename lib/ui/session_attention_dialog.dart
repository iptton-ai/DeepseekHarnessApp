// 移动端「会话需要关注」提醒(M5,优化为非阻塞顶部浮动条):
// - 非当前会话的审批/问答不再弹出锁屏模态 dialog(不打断当前阅读与输入);
// - 在主视图顶部渲染紧凑浮动条,有待审批项时直接提供内联「批准 / 拒绝」
//   按钮,无需切换会话即可放行;点条目可一键切换到该会话查看完整上下文;
// - 振动改为单次轻触(不再连续震动 3 秒);
// - 宽屏(enabled: false)不振动不渲染浮动条:侧栏琥珀点已足够。
import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/interactor_store.dart';
import 'package:singleman/sessions/session_attention_store.dart';
import 'package:singleman/ui/chat_view_model.dart';
import 'package:singleman/ui/session_state_dot.dart';
import 'package:singleman/ui/workspace_browser.dart' show sessionDisplayTitle;

/// 振动器抽象(测试注入假实现;生产 = 单次轻触反馈)。
abstract class AttentionVibrator {
  void vibrate3s();
}

/// 生产振动:移动平台单次 mediumImpact 轻触反馈;桌面平台 no-op。
class HapticAttentionVibrator implements AttentionVibrator {
  @visibleForTesting
  static bool get mobilePlatform =>
      Platform.isAndroid || Platform.isIOS || Platform.operatingSystem == 'ohos';

  @override
  void vibrate3s() {
    if (!mobilePlatform) return;
    unawaited(HapticFeedback.mediumImpact());
  }

  /// 保持与历史调用兼容(无定时器需要释放)。
  void stop() {}
}

/// 包在 ChatScreen 外层:enabled(移动形态)且存在非当前会话待关注项时
/// 在顶部展示非阻塞浮动提示条,绝不抢焦点或阻断输入。
class SessionAttentionWatcher extends StatefulWidget {
  const SessionAttentionWatcher({
    super.key,
    required this.vm,
    required this.enabled,
    required this.child,
    this.vibrator,
  });

  final ChatViewModel vm;
  final bool enabled;
  final Widget child;
  final AttentionVibrator? vibrator;

  @override
  State<SessionAttentionWatcher> createState() =>
      _SessionAttentionWatcherState();
}

class _SessionAttentionWatcherState extends State<SessionAttentionWatcher> {
  StreamSubscription<String>? _arrivalSub;
  bool _bannerVisible = false;
  bool _dismissedForCurrent = false;
  AttentionVibrator? _ownedVibrator;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(covariant SessionAttentionWatcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vm.attention != widget.vm.attention) _subscribe();
  }

  void _subscribe() {
    _arrivalSub?.cancel();
    _arrivalSub = widget.vm.attention?.attentionArrivals.listen(_onArrival);
  }

  void _onArrival(String sessionId) {
    if (!mounted || !widget.enabled) return;
    final vibrator =
        widget.vibrator ?? (_ownedVibrator ??= HapticAttentionVibrator());
    if (_bannerVisible && !_dismissedForCurrent) {
      // 浮动条已显示:新条目实时汇入列表,不再重复振动。
      return;
    }
    vibrator.vibrate3s();
    setState(() {
      _bannerVisible = true;
      _dismissedForCurrent = false;
    });
  }

  @override
  void dispose() {
    _arrivalSub?.cancel();
    if (_ownedVibrator is HapticAttentionVibrator) {
      (_ownedVibrator as HapticAttentionVibrator).stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final attention = widget.vm.attention;
    if (!widget.enabled || attention == null) return widget.child;
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[attention, widget.vm]),
      builder: (context, _) {
        final entries = attention
            .pendingInputSessions()
            .where((id) => id != widget.vm.selectedId)
            .toList();
        if (entries.isEmpty) {
          _bannerVisible = false;
          _dismissedForCurrent = false;
          return widget.child;
        }
        if (!_bannerVisible || _dismissedForCurrent) {
          return widget.child;
        }
        return Column(
          children: [
            _AttentionBanner(
              vm: widget.vm,
              attention: attention,
              entries: entries,
              onDismiss: () => setState(() => _dismissedForCurrent = true),
            ),
            Expanded(child: widget.child),
          ],
        );
      },
    );
  }
}

class _AttentionBanner extends StatelessWidget {
  const _AttentionBanner({
    required this.vm,
    required this.attention,
    required this.entries,
    required this.onDismiss,
  });

  final ChatViewModel vm;
  final SessionAttentionStore attention;
  final List<String> entries;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      key: const ValueKey('attention-banner'),
      color: colors.secondaryContainer,
      elevation: 2,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const SessionStateDot(
                    status: SessionRowStatus.needsInput,
                    size: 14,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr.settings.attentionTitle,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    tooltip: tr.settings.attendLater,
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              for (final id in entries)
                _AttentionBannerEntry(
                  vm: vm,
                  attention: attention,
                  sessionId: id,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttentionBannerEntry extends StatelessWidget {
  const _AttentionBannerEntry({
    required this.vm,
    required this.attention,
    required this.sessionId,
  });

  final ChatViewModel vm;
  final SessionAttentionStore attention;
  final String sessionId;

  PendingApproval? _firstApproval() {
    final it = vm.interactor;
    if (it == null) return null;
    for (final a in it.currentApprovals) {
      if (a.sessionId == sessionId) return a;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasApproval = attention.hasPendingApproval(sessionId);
    final hasQuestion = attention.hasPendingQuestion(sessionId);
    final detail = hasApproval && hasQuestion
        ? tr.settings.awaitingApprovalAndAnswer
        : (hasApproval
              ? tr.settings.awaitingApproval
              : tr.settings.awaitingAnswer);
    String title = sessionId;
    for (final s in vm.sessions) {
      if (s.sessionId == sessionId) {
        title = sessionDisplayTitle(s);
        break;
      }
    }
    final approval = hasApproval ? _firstApproval() : null;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => vm.select(sessionId),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                  Text(
                    approval != null
                        ? '$detail · ${approval.toolName}'
                        : detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSecondaryContainer.withValues(alpha: .85),
                    ),
                  ),
                ],
              ),
            ),
            if (approval != null && vm.interactor != null) ...[
              TextButton(
                key: ValueKey('attention-deny-${approval.approvalId}'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: colors.error,
                ),
                onPressed: () => unawaited(
                  vm.interactor!.respondApproval(
                    approval.rpcId,
                    approval.sessionId,
                    approval.approvalId,
                    allow: false,
                  ),
                ),
                child: Text(tr.cordis.declineAction),
              ),
              FilledButton.tonal(
                key: ValueKey('attention-allow-${approval.approvalId}'),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => unawaited(
                  vm.interactor!.respondApproval(
                    approval.rpcId,
                    approval.sessionId,
                    approval.approvalId,
                    allow: true,
                  ),
                ),
                child: Text(tr.cordis.allowOnceAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
