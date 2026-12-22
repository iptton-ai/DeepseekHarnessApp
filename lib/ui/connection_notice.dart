// 对话区连接提示条(chat_screen composer dock 用)。输入始终可编辑,
// 状态条只解释为何暂时不能发送,避免移动端必须先打开抽屉才能发现断线。
//
// connecting 宽限期:大多数重连(回前台/网关打嗝)在 ~2s 内完成,横幅
// 闪一下只会放大「不稳定」观感 —— connecting 态挂起 _grace 后才显示;
// down(真断线)仍然立即可见。宽限期内组件占位零渲染(父级条件
// phase != ready 已保证 ready 后立即卸载,无需额外处理)。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:singleman/connection/connection_controller.dart';
import 'package:singleman/connection/connection_diagnostic.dart';
import 'package:singleman/l10n/tr.dart';

class ConnectionNoticeBar extends StatefulWidget {
  const ConnectionNoticeBar({
    super.key,
    required this.phase,
    this.diagnostic,
    this.onReconnect,
  });

  final ConnectionPhase phase;
  final ConnectionDiagnostic? diagnostic;
  final VoidCallback? onReconnect;

  @override
  State<ConnectionNoticeBar> createState() => _ConnectionNoticeBarState();
}

class _ConnectionNoticeBarState extends State<ConnectionNoticeBar> {
  static const Duration _connectingGrace = Duration(milliseconds: 1500);

  Timer? _grace;
  bool _visible = false;

  bool get _shouldShowImmediately =>
      widget.phase == ConnectionPhase.down ||
      widget.diagnostic?.kind == ConnectionDiagnosticKind.hostOffline ||
      widget.diagnostic?.kind == ConnectionDiagnosticKind.localPluginMissing;

  @override
  void initState() {
    super.initState();
    if (_shouldShowImmediately) {
      _visible = true;
    } else {
      _grace = Timer(_connectingGrace, () {
        if (mounted) setState(() => _visible = true);
      });
    }
  }

  @override
  void didUpdateWidget(covariant ConnectionNoticeBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // down / hostOffline / localPluginMissing 立即可见;connecting(含代际翻转重建)
    // 维持既有可见性 —— 长断线后重连不该「先消失再等 1.5s 重新出现」。
    if (!_visible && _shouldShowImmediately) {
      _grace?.cancel();
      _visible = true;
    }
  }

  @override
  void dispose() {
    _grace?.cancel();
    super.dispose();
  }

  String _messageFor(ConnectionDiagnosticKind? kind, bool down) {
    switch (kind) {
      case ConnectionDiagnosticKind.hostOffline:
        return tr.chat.connectionHostOfflineNotice;
      case ConnectionDiagnosticKind.networkUnreachable:
        return tr.chat.connectionNetworkUnreachableNotice;
      case ConnectionDiagnosticKind.directUnreachable:
        return tr.chat.connectionDirectUnreachableNotice;
      case ConnectionDiagnosticKind.localPluginMissing:
        return tr.chat.connectionLocalPluginMissingNotice;
      case ConnectionDiagnosticKind.connecting:
        return tr.chat.connectionConnectingNotice;
      case ConnectionDiagnosticKind.disconnected:
        return tr.chat.connectionDownNotice;
      case null:
        return down
            ? tr.chat.connectionDownNotice
            : tr.chat.connectionConnectingNotice;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final kind = widget.diagnostic?.kind;
    final down = widget.phase == ConnectionPhase.down;
    final isErrorTone = down ||
        kind == ConnectionDiagnosticKind.hostOffline ||
        kind == ConnectionDiagnosticKind.localPluginMissing;
    final foreground = isErrorTone
        ? colors.onErrorContainer
        : colors.onSecondaryContainer;
    final background =
        isErrorTone ? colors.errorContainer : colors.secondaryContainer;
    final message = _messageFor(kind, down);
    return Semantics(
      liveRegion: true,
      label: message,
      child: Container(
        key: const ValueKey('conversation-connection-notice'),
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 6),
        padding: const EdgeInsets.fromLTRB(12, 7, 8, 7),
        decoration: BoxDecoration(
          color: background.withValues(alpha: .8),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            if (isErrorTone)
              Icon(
                kind == ConnectionDiagnosticKind.localPluginMissing
                    ? Icons.extension_off_outlined
                    : Icons.cloud_off_rounded,
                size: 18,
                color: foreground,
              )
            else
              SizedBox.square(
                dimension: 17,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (kind == ConnectionDiagnosticKind.localPluginMissing)
              TextButton(
                onPressed: () => unawaited(
                  Clipboard.setData(
                    const ClipboardData(
                      text: ConnectionDiagnostic.localPluginInstallCommand,
                    ),
                  ),
                ),
                style: TextButton.styleFrom(foregroundColor: foreground),
                child: Text(tr.chat.copyCommandAction),
              )
            else if (down && widget.onReconnect != null)
              TextButton(
                onPressed: widget.onReconnect,
                style: TextButton.styleFrom(foregroundColor: foreground),
                child: Text(tr.chat.reconnectNow),
              ),
          ],
        ),
      ),
    );
  }
}
