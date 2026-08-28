// PromptMode 域(W2-A):session.prompt 的 mode 枚举 + 插话判定 + 错误文案映射。
//
// 契约(DSH-PROTOCOL §5/§9 + 任务冻结结论):
// - mode 枚举 zod 实证为 'queue' | 'steer'(steer = 插话进运行中轮次);
//   生成代码里 mode 是 Object,调用方必须传字符串字面量 —— 本文件提供 wire 串
// - 域逻辑纯 Dart:不 import flutter / wire / connection,错误映射只吃裸 code
//   字符串;用户可见文案经全局 tr(l10n 注册表)取当前语言;
//   从异常提取 code 的胶水在 UI 层(composer_pro.dart 的 promptErrorCode)
// - canSteer:客户端侧预判 —— 会话 running 才可能插话;服务端仍是权威
//   (steer-unavailable / agent-busy 等错误码照样拒绝),UI 必须内联展示拒绝原因

import 'package:singleman/l10n/tr.dart';

/// 会话提示模式(映射 wire 的 'queue' | 'steer')。
///
/// - [PromptMode.queue]:排队发送(会话静止时;AgentLoop 空闲即认领)
/// - [PromptMode.steer]:插话(running 轮次中途插入;服务端可拒)
enum PromptMode {
  queue('queue'),
  steer('steer');

  const PromptMode(this.wire);

  /// wire 字符串字面量(传给 session.prompt 的 mode 字段)。
  final String wire;

  /// 动作按钮的用户可读文案(发送 / 插话;取当前界面语言)。
  String get label => switch (this) {
        PromptMode.queue => tr.trajectory.modeSendLabel,
        PromptMode.steer => tr.trajectory.modeSteerLabel,
      };

  /// wire 字符串 → 枚举;未知值按 queue 兜底(防御 wire 变化)。
  static PromptMode fromWire(Object? mode) =>
      mode is String && mode == 'steer' ? PromptMode.steer : PromptMode.queue;

  /// 当前运行态下的发送模式:running → steer,否则 queue。
  static PromptMode forRunning(bool running) =>
      running ? PromptMode.steer : PromptMode.queue;
}

/// 客户端侧插话预判:会话 running 才可能插话。
///
/// 这只是 UI 前置条件(running 时主按钮变「插话」);服务端仍可能因
/// steer-unavailable / agent-busy 等拒绝,失败文案见 [promptErrorMessage]。
bool canSteer(bool running) => running;

/// 业务错误码 → 用户可读文案。
///
/// [code] 为 null(非业务异常)或未知码时给出兜底;带 [serverMessage] 时拼在末尾
/// 一并展示(服务端 detail 常是最可读的一行)。所有文案含错误码,便于对照
/// DSH-PROTOCOL 的封闭错误码集合排查。
String promptErrorMessage(String? code, {String? serverMessage}) {
  final base = switch (code) {
    'steer-unavailable' => tr.trajectory.errSteerUnavailable,
    'agent-busy' => tr.trajectory.errAgentBusy,
    'unknown-command' => tr.trajectory.errUnknownCommand,
    'command-error' => tr.trajectory.errCommandError,
    'model-unavailable' => tr.trajectory.errModelUnavailable,
    'session-not-found' => tr.trajectory.errSessionNotFound,
    'queue-item-not-found' => tr.trajectory.errQueueItemNotFound,
    'cancelled' => tr.trajectory.errCancelled,
    'internal' => tr.trajectory.errInternal,
    null => tr.trajectory.errSendFailedFallback,
    _ => tr.trajectory.errSendFailedCode(code),
  };
  if (serverMessage == null || serverMessage.isEmpty) return base;
  return '$base\n$serverMessage';
}
