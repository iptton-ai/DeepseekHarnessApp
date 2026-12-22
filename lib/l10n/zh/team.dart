import 'package:singleman/l10n/sections/team.dart';

// team 命名空间 zh 实现(词源;web client-ui-agent-team locales 对齐)。
class TeamZh implements TeamL10n {
  const TeamZh();

  @override
  String get teamTitle => '智能体团队协作';

  @override
  String get refreshTooltip => '刷新团队';

  @override
  String get errorFallback => '加载失败';

  @override
  String get retryAction => '重试';

  @override
  String get sectionMembers => '成员';

  @override
  String get roleLead => '主控';

  @override
  String memberStatus(String status) => switch (status) {
    'running' => '运行中',
    'idle' => '空闲',
    'inactive' => '未运行',
    'provisioning' => '准备中',
    'failed' => '失败',
    _ => status,
  };

  @override
  String get openTranscriptTooltip => '打开 teammate 会话';

  @override
  String modelLine(String model) => '模型 $model';

  @override
  String get sectionTasks => '任务板';

  @override
  String get tasksEmpty => '还没有共享任务';

  @override
  String get unowned => '未分配';

  @override
  String taskOwnerLine(String name) => '负责人 $name';

  @override
  String taskBlockedLine(int count) => '被 $count 个任务阻塞';

  @override
  String get taskBlockedShort => '依赖未满足';

  @override
  String taskStatus(String status) => switch (status) {
    'pending' => '待处理',
    'in_progress' => '进行中',
    'completed' => '已完成',
    _ => '已完成',
  };

  @override
  String get newTaskAction => '新建任务';

  @override
  String get subjectLabel => '任务标题';

  @override
  String get subjectRequired => '请填写标题';

  @override
  String get descriptionLabel => '任务描述';

  @override
  String get blockersLabel => '依赖任务 id(逗号分隔)';

  @override
  String get scopesLabel => '写入范围(逗号分隔)';

  @override
  String get createAction => '创建';

  @override
  String get cancelAction => '取消';

  @override
  String get claimAction => '领取';

  @override
  String get releaseAction => '释放';

  @override
  String get completeAction => '完成';

  @override
  String get reopenAction => '重开';

  @override
  String get editAction => '编辑';

  @override
  String get deleteAction => '删除';

  @override
  String get reassignAction => '改派';

  @override
  String get reassignTitle => '改派给';

  @override
  String get unassignAction => '取消负责人';

  @override
  String get editTaskTitle => '编辑任务';

  @override
  String get saveAction => '保存';

  @override
  String get deleteTaskTitle => '删除任务';

  @override
  String deleteTaskBody(String subject) => '确认删除「$subject」?';

  @override
  String get conflictToast => '任务已被他人更新,已重新加载';

  @override
  String get rejectedFallback => '操作被拒绝';

  // ── 模式开关(dsh 0.3.0;web client-ui-agent-team 0.3.0 词条对齐)──

  @override
  String get modeLabel => '开启智能体团队协作';

  @override
  String get modeDescription => '通过共享任务板协调多个智能体的分工与进度，复杂任务表现更佳，token 开销也相应更高。';

  @override
  String get modeOn => '开启';

  @override
  String get modeOff => '关闭';

  @override
  String get disableTitle => '关闭智能体团队协作？';

  @override
  String get disableDescription => '对话过程中关闭智能体团队协作，将停止共享任务工具和团队协调指令。';

  @override
  String get disableWarning => '关闭后可能影响缓存复用、增加后续 token 用量与开销，并影响当前任务的协作效果。';

  @override
  String get disableConfirm => '确认关闭';

  @override
  String get disabledHint => '团队协作已关闭。开启后，智能体会通过共享任务板协调多个智能体的分工与进度。';

  @override
  String modeSaveFailed(String message) => '无法确认智能体团队协作设置已保存，请重试：$message';

  @override
  String failureLine(String message) => '任务记录无效：$message';
}
