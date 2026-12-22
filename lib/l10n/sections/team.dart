// TeamL10n — team 命名空间文案契约(Agent Teams 面板;web
// client-ui-agent-team locales 的移动端对齐,zh 词源逐字保留)。
abstract class TeamL10n {
  const TeamL10n();

  /// 入口按钮 tooltip 与面板标题(web 0.3.0 command.title:智能体团队协作)。
  String get teamTitle;

  /// 刷新按钮 tooltip。
  String get refreshTooltip;

  /// 加载失败占位(error 为空时)。
  String get errorFallback;

  /// 重试按钮。
  String get retryAction;

  // ── 成员(roster) ────────────────────────────────────────────────────

  /// 分组标题:成员。
  String get sectionMembers;

  /// Lead 角色徽标:主控。
  String get roleLead;

  /// 成员运行态 chip(running/idle/inactive/provisioning/failed;
  /// 未知值回退原样展示)。
  String memberStatus(String status);

  /// 打开 teammate 会话(transcript)的 tooltip。
  String get openTranscriptTooltip;

  /// 成员行模型说明:`模型 {model}`。
  String modelLine(String model);

  // ── 任务板 ────────────────────────────────────────────────────────────

  /// 分组标题:任务板。
  String get sectionTasks;

  /// 任务板为空态文案。
  String get tasksEmpty;

  /// 无负责人占位。
  String get unowned;

  /// 负责人行:`负责人 {name}`。
  String taskOwnerLine(String name);

  /// 阻塞行:`被 {count} 个任务阻塞`。
  String taskBlockedLine(int count);

  /// 依赖未满足(不可领取)短提示。
  String get taskBlockedShort;

  /// 任务状态 chip(pending/in_progress/completed;deleted 不在板上,
  /// 兜底映射 completed;未知值回退原样展示)。
  String taskStatus(String status);

  /// 新建任务按钮/标题。
  String get newTaskAction;

  /// 表单:标题。
  String get subjectLabel;

  /// 表单校验:请填写标题。
  String get subjectRequired;

  /// 表单:描述。
  String get descriptionLabel;

  /// 表单:依赖任务 id(逗号分隔)。
  String get blockersLabel;

  /// 表单:写入范围(逗号分隔)。
  String get scopesLabel;

  /// 创建按钮。
  String get createAction;

  /// 取消按钮。
  String get cancelAction;

  // ── 任务动作 ──────────────────────────────────────────────────────────

  /// 领取(pending → in_progress,owner=调用者)。
  String get claimAction;

  /// 释放(in_progress → pending)。
  String get releaseAction;

  /// 完成(in_progress → completed)。
  String get completeAction;

  /// 重开(completed → pending)。
  String get reopenAction;

  /// 编辑(subject/description/writeScopes)。
  String get editAction;

  /// 删除(墓碑化;需确认)。
  String get deleteAction;

  /// 改派(Lead 权威;owner 换人/清空)。
  String get reassignAction;

  /// 改派对话框标题:改派给。
  String get reassignTitle;

  /// 改派对话框的「取消负责人」选项。
  String get unassignAction;

  /// 编辑任务对话框标题。
  String get editTaskTitle;

  /// 保存按钮。
  String get saveAction;

  /// 删除任务确认框标题。
  String get deleteTaskTitle;

  /// 删除任务确认正文:`确认删除「{subject}」?`
  String deleteTaskBody(String subject);

  // ── 模式开关(dsh 0.3.0:agentTeams/setEnabled;web TeamModeToggle)────

  /// 开关行标题:开启智能体团队协作(web mode.label)。
  String get modeLabel;

  /// 开关行说明(共享任务板/复杂任务/token 开销;web mode.description)。
  String get modeDescription;

  /// 开启态短文案(web mode.on;标题计数旁的状态)。
  String get modeOn;

  /// 关闭态短文案(web mode.off)。
  String get modeOff;

  /// 关闭确认框标题(web disable.title)。
  String get disableTitle;

  /// 关闭确认框正文一(停止共享任务工具与协调指令)。
  String get disableDescription;

  /// 关闭确认框正文二(缓存复用/token 开销/协作效果)。
  String get disableWarning;

  /// 关闭确认框的确认按钮(web disable.confirm)。
  String get disableConfirm;

  /// 团队协作已关闭时任务板区的占位说明。
  String get disabledHint;

  /// 设置保存失败(web mode.failed):无法确认…已保存,请重试:{message}。
  String modeSaveFailed(String message);

  /// 任务记录无效(投影 failure;web failure):{message}。
  String failureLine(String message);
  // ── 回执 ──────────────────────────────────────────────────────────────

  /// CAS 冲突提示(权威状态已自动重拉)。
  String get conflictToast;

  /// 业务拒绝兜底(服务端未给 message 时)。
  String get rejectedFallback;
}
