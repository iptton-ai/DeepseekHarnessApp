import 'package:singleman/l10n/sections/trajectory.dart';

// trajectory 命名空间 zh 实现(原文自各抽取源逐字搬移)。
class TrajectoryZh implements TrajectoryL10n {
  const TrajectoryZh();

  @override
  String get pageTitle => '轨迹';

  @override
  String turnsSummary(int turns, int between) => '$turns 轮 · $between 轮外';

  @override
  String get scrollToTail => '回到尾部';

  @override
  String get collapseAll => '全部折叠';

  @override
  String get expandAll => '全部展开';

  @override
  String get searchHint => '搜索(类型/摘要)';

  @override
  String get clearFilter => '清空';

  @override
  String get emptyEvents => '暂无轨迹事件';

  @override
  String get noMatchingEvents => '无匹配轨迹';

  @override
  String get loadingOlder => '加载中…';

  @override
  String get loadOlder => '加载更早';

  @override
  String turnAt(int turn) => '第 $turn 轮';

  @override
  String get turnFallback => '轮次';

  @override
  String get statusInProgress => '进行中';

  @override
  String get statusEnded => '已结束';

  @override
  String rowCount(int rows) => '$rows 行';

  @override
  String betweenEvents(int count) => '轮外事件($count)';

  @override
  String jsonTruncated(int chars) =>
      '…(共 $chars 字符,已截断 —— 「复制全部」取完整 JSON)';

  @override
  String get timeLabel => '时间';

  @override
  String get elapsedLabel => '耗时';

  @override
  String get summaryLabel => '摘要';

  @override
  String get rawJsonLabel => '原始 JSON';

  @override
  String get copiedFullJson => '已复制完整 JSON';

  @override
  String get copyAllLabel => '复制全部';

  @override
  String get roleUser => '用户';

  @override
  String get roleAssistant => '助手';

  @override
  String get roleTool => '工具';

  @override
  String get roleCompaction => '压缩';

  @override
  String get roleRetry => '重试';

  @override
  String get roleError => '错误';

  @override
  String get roleOther => '其他';

  @override
  String get workflowMemberFallback => '成员';

  @override
  String get turnAbortedTitle => '本轮已停止';

  @override
  String get maxTokensTitle => '输出已达长度上限';

  @override
  String get sessionInterruptedTitle => '会话异常中断';

  @override
  String get hostCrashedDetail => '主机异常退出,本轮未正常结束';

  @override
  String get abortedByUser => '用户停止';

  @override
  String get abortedByParent => '父级会话停止';

  @override
  String get hookStopped => '钩子停止';

  @override
  String hookStoppedReason(String reason) => '钩子停止: $reason';

  @override
  String get sessionDisposedDetail => '会话已释放';

  @override
  String get turnFailedFallback => '轮次失败';

  @override
  String get untitledTodo => '(无标题)';

  @override
  String get modeSendLabel => '发送';

  @override
  String get modeSteerLabel => '插话';

  @override
  String get errSteerUnavailable =>
      '无法插话:当前轮次已结束或会话不接受插话(steer-unavailable)';

  @override
  String get errAgentBusy => '会话正忙,请稍后再试(agent-busy)';

  @override
  String get errUnknownCommand => '未知命令:仅支持目录内命令(unknown-command)';

  @override
  String get errCommandError => '命令执行失败(command-error)';

  @override
  String get errModelUnavailable => '当前模型不可路由,无法发送(model-unavailable)';

  @override
  String get errSessionNotFound => '会话不存在或已删除(session-not-found)';

  @override
  String get errQueueItemNotFound => '队列项不存在,可能已被处理(queue-item-not-found)';

  @override
  String get errCancelled => '操作已取消(cancelled)';

  @override
  String get errInternal => '内部错误,请稍后重试(internal)';

  @override
  String get errSendFailedFallback => '发送失败';

  @override
  String errSendFailedCode(String code) => '发送失败($code)';
}
