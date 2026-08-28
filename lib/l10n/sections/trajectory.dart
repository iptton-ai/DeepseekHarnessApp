// TrajectoryL10n — trajectory 命名空间文案契约:轨迹页 + 会话事件人类文本
// (event_nodes 节点合成语)+ prompt 模式标签与错误映射。
abstract class TrajectoryL10n {
  const TrajectoryL10n();

  // ── 轨迹页(lib/ui/trajectory_page.dart)──

  /// 页面标题(zh:「轨迹」)。
  String get pageTitle;

  /// 顶部计数(zh:「$turns 轮 · $between 轮外」)。
  String turnsSummary(int turns, int between);

  /// 回到尾部 FAB tooltip。
  String get scrollToTail;

  /// 折叠全部轮次 tooltip。
  String get collapseAll;

  /// 展开全部轮次 tooltip。
  String get expandAll;

  /// 搜索框占位(按类型/摘要过滤)。
  String get searchHint;

  /// 清空搜索 tooltip。
  String get clearFilter;

  /// 空态(无事件)。
  String get emptyEvents;

  /// 空态(搜索无命中)。
  String get noMatchingEvents;

  /// 「加载更早」进行中的按钮文案。
  String get loadingOlder;

  /// 「加载更早」按钮文案。
  String get loadOlder;

  /// 轮次头标题(zh:「第 $turn 轮」)。
  String turnAt(int turn);

  /// 无编号轮次头标题与检查器「轮次」键名共用(zh:「轮次」)。
  String get turnFallback;

  /// 轮次状态 chip:进行中。
  String get statusInProgress;

  /// 轮次状态 chip:已结束。
  String get statusEnded;

  /// 轮次行数(zh:「$rows 行」)。
  String rowCount(int rows);

  /// 轮外区段头(zh:「轮外事件($count)」)。
  String betweenEvents(int count);

  /// 检查器 JSON 截断提示(zh 含「复制全部」按钮指称)。
  String jsonTruncated(int chars);

  /// 检查器键名:时间。
  String get timeLabel;

  /// 检查器键名:耗时。
  String get elapsedLabel;

  /// 检查器分区标题:摘要。
  String get summaryLabel;

  /// 原始 JSON 折叠区标题。
  String get rawJsonLabel;

  /// 复制完整 JSON 后的 SnackBar。
  String get copiedFullJson;

  /// 复制完整 JSON 按钮。
  String get copyAllLabel;

  // ── 行角色徽标 ──

  String get roleUser;
  String get roleAssistant;
  String get roleTool;
  String get roleCompaction;
  String get roleRetry;
  String get roleError;
  String get roleOther;

  // ── 会话事件节点合成语(lib/sessions/event_nodes.dart;客户端渲染层
  //    合成,不入会话日志、不上行)──

  /// workflow 成员缺 label 的兜底显示。
  String get workflowMemberFallback;

  /// turn/end aborted 提示标题。
  String get turnAbortedTitle;

  /// turn/end max-tokens 提示标题。
  String get maxTokensTitle;

  /// turn/end interrupted 提示标题。
  String get sessionInterruptedTitle;

  /// interrupted 提示详情(宿主异常退出)。
  String get hostCrashedDetail;

  /// aborted 详情:用户停止。
  String get abortedByUser;

  /// aborted 详情:父级会话停止。
  String get abortedByParent;

  /// aborted 详情:钩子停止(无原因)。
  String get hookStopped;

  /// aborted 详情:钩子停止(带钩子原因)。
  String hookStoppedReason(String reason);

  /// aborted 详情:会话已释放。
  String get sessionDisposedDetail;

  /// turn/error 兜底文本(reason.error 无法提供时)。
  String get turnFailedFallback;

  /// todo 项无标题兜底。
  String get untitledTodo;

  // ── PromptMode 动作按钮(lib/sessions/prompt_modes.dart)──

  /// queue 模式动作按钮(发送)。
  String get modeSendLabel;

  /// steer 模式动作按钮(插话)。
  String get modeSteerLabel;

  // ── 发送失败错误码映射(promptErrorMessage)──

  String get errSteerUnavailable;
  String get errAgentBusy;
  String get errUnknownCommand;
  String get errCommandError;
  String get errModelUnavailable;
  String get errSessionNotFound;
  String get errQueueItemNotFound;
  String get errCancelled;
  String get errInternal;

  /// 非业务异常(null code)的兜底文案。
  String get errSendFailedFallback;

  /// 未知错误码的兜底文案(zh:「发送失败($code)」)。
  String errSendFailedCode(String code);
}
