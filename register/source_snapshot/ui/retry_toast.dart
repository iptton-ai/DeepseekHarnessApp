// 一次性操作失败的 SnackBar 反馈(带「重试」动作)。
//
// 网络纪律:写操作(prompt/create/rename/…)不自动重发 —— 请求可能已在
// 宿主侧生效、只是响应回不来,自动重试会重复;失败必须**可见**并给用户
// 手动重试入口,重试再失败会再次提示,由用户判断是否继续(列表刷新即可
// 看到首次操作是否已生效)。
//
// 使用方:main.boot 的会话动作回调、侧栏归档、轨道新建工作区、
// workspace_browser 的拖拽排序落盘。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:singleman/l10n/tr.dart';

void showActionErrorSnackBar(
  BuildContext context,
  Object error, {
  Future<void> Function()? onRetry,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  void show(Object e) {
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 3500),
        content: Text(tr.chat.actionFailed(e)),
        action: onRetry == null
            ? null
            : SnackBarAction(
                label: tr.chat.retryAction,
                onPressed: () =>
                    unawaited(onRetry().catchError(show)),
              ),
      ),
    );
  }

  show(error);
}
