import 'package:singleman/l10n/sections/settings.dart';

// settings 命名空间 zh 实现(中文原文逐字保留,标点/省略号样式不动)。
class SettingsZh implements SettingsL10n {
  const SettingsZh();

  @override
  String get language => '语言';

  @override
  String get settingsTitle => '设置';

  @override
  String get refreshing => '正在刷新';

  @override
  String get refreshTooltip => '刷新';

  @override
  String get sectionSession => '会话';

  @override
  String get sectionConnection => '连接';

  @override
  String get sectionAppearance => '外观';

  @override
  String get sectionProviders => '模型提供方';

  @override
  String get sectionGeneral => '通用';

  @override
  String get noProviders => '无可用提供方';

  @override
  String reloadFailed(String detail) => '刷新失败: $detail';

  @override
  String operationFailed(String detail) => '操作失败: $detail';

  @override
  String get conflictReloaded => '配置已在别处修改,已重新加载';

  @override
  String get pickModel => '模型选择';

  @override
  String get pickModelSubtitle => '为当前会话选择模型与推理力度';

  @override
  String get startPairing => '发起配对';

  @override
  String get startPairingSubtitle => '生成配对码,与运行 DSH 的电脑配对';

  @override
  String get addHost => '添加主机(配对)';

  @override
  String get addHostSubtitle => '生成配对码,与另一台运行 DSH 的电脑配对';

  @override
  String get deviceNameTitle => '本机名称';

  @override
  String deviceNameWithValue(String value) => '本机名称 · $value';

  @override
  String get deviceNameSubtitle => '配对时展示给电脑的设备名';

  @override
  String get connected => '已连接';

  @override
  String connectedWith(String machine) => '已连接 · $machine';

  @override
  String get connectedSessionsAvailable => '已连接 · 会话可用';

  @override
  String get disconnected => '未连接';

  @override
  String disconnectedWith(String machine) => '$machine · 未连接';

  @override
  String get reconnectingLost => '连接中断,自动重连中';

  @override
  String get dshOnline => 'DSH 服务在线,会话可用';

  @override
  String get tapToSwitchHost => '点击切换到此主机';

  @override
  String get reconnect => '重连';

  @override
  String get removeHost => '删除主机';

  @override
  String removeHostActiveBody(String name) =>
      '将移除「$name」的配对凭证,当前连接会切换到其他已配对主机。此操作不可撤销。';

  @override
  String removeHostInactiveBody(String name) => '将移除「$name」的配对凭证。此操作不可撤销。';

  @override
  String get delete => '删除';

  @override
  String get cancel => '取消';

  @override
  String get routableBadge => '可路由';

  @override
  String get notConfigured => '未配置';

  @override
  String get customBadge => '自定义';

  @override
  String get defaultPermissionPreset => '默认权限预设';

  @override
  String permissionUpdatedTo(String preset) => '默认权限已更新为 $preset';

  @override
  String get notSet => '未设置';

  @override
  String get dangerConfirmTitle => '风险确认:完全访问';

  @override
  String get dangerConfirmBody =>
      '「完全访问」(danger-full-access)将授予工具不受限的文件系统与命令执行权限,'
      '影响之后创建的所有会话。请确认你理解并接受此风险。';

  @override
  String get dangerConfirmAccept => '我了解风险,继续';

  @override
  String get apiKeyRequired => '请输入 API 密钥';

  @override
  String get credentialRefMissing => '该提供方没有关联凭据引用，无法写入密钥';

  @override
  String get keySaved => '密钥已保存';

  @override
  String get invalidBaseUrl => '请输入有效的 HTTP 或 HTTPS 地址';

  @override
  String get baseUrlSaved => 'Base URL 已保存';

  @override
  String get modelsUpdated => '模型列表已更新';

  @override
  String get deleteProvider => '删除提供方';

  @override
  String deleteProviderBody(String name, String? credentialRef) {
    final refNote = credentialRef != null ? ',并清除其关联凭据 $credentialRef' : '';
    return '将删除「$name」的配置$refNote。此操作不可撤销。';
  }

  @override
  String get deleted => '已删除';

  @override
  String get apiKeyLabel => 'API 密钥';

  @override
  String get configuredBadge => '已配置';

  @override
  String get apiKeyHint => '输入密钥以覆盖(值只写,不清显)';

  @override
  String get showKeyTooltip => '显示密钥';

  @override
  String get hideKeyTooltip => '隐藏密钥';

  @override
  String get saving => '保存中…';

  @override
  String get saveKey => '保存密钥';

  @override
  String get baseUrlLabel => 'Base URL';

  @override
  String get saveBaseUrl => '保存 Base URL';

  @override
  String get modelsLabel => '模型';

  @override
  String get noModels => '暂无模型';

  @override
  String get discovering => '获取中…';

  @override
  String get discoverModelsAction => '获取可用模型';

  @override
  String discoverFailed(String detail) => '获取失败: $detail';

  @override
  String get discoveredEmpty => '请求成功，但没有发现可用模型';

  @override
  String get availableModelsLabel => '可用模型(勾选后应用)';

  @override
  String get applying => '应用中…';

  @override
  String get applySelectedModels => '应用所选模型';

  @override
  String get deleting => '删除中…';

  @override
  String get providerKeyConfigured => '密钥已配置';

  @override
  String get credentialsMissing => '凭据缺失';

  @override
  String get credentialsNoRef => '无凭据引用';

  @override
  String get semanticCredentialsConfigured => '凭据已配置';

  @override
  String get semanticCredentialsNone => '未配置凭据';

  @override
  String get readOnlyNotice => '当前配置为只读；可以查看内容，但无法保存或删除。';

  @override
  String get privilegeNote => '模型提供方与通用配置仅在桌面同机(loopback)或已鉴权远程形态可用';

  @override
  String get retry => '重试';

  @override
  String get connectHostTitle => '连接 DSH 主机';

  @override
  String get connectLanHelper =>
      'LAN 主机需 dsh web --host <IP> --trusted-host <authority>';

  @override
  String get connectAction => '连接';

  @override
  String get privilegeHiddenNote => '此功能仅在桌面同机(loopback)形态可用';

  @override
  String loadFailed(String error) => '加载失败: $error';

  @override
  String get unroutableWarning => '当前 provider 不可路由:发送前将得到 model-unavailable';

  @override
  String get reasoningEffortLabel => '推理力度';

  @override
  String get selectModel => '选择模型';

  @override
  String get apply => '应用';

  @override
  String get deviceNameInvalid => '名称不能为空或「localhost」(1-32 字符)';

  @override
  String get deviceNameFieldLabel => '设备名';

  @override
  String get deviceNameHint => '如 iPhone-书房 或 Android-Pixel8';

  @override
  String get save => '保存';

  @override
  String get themeSaveFailedRestored => '主题保存失败,已恢复之前的选择';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get themeSystem => '跟随系统';

  @override
  String themeSegmentSemantics(String label) => '$label主题';

  @override
  String get welcomeEyebrow => '你的 AI 工作台';

  @override
  String get welcomeTitle => '欢迎使用 DshAPP';

  @override
  String get welcomeBody =>
      'DshAPP 是 dsh 桌面 GUI 的 Flutter 客户端,支持桌面与移动双形态。'
      '桌面端提供完整工作区与设置能力;移动端为触控优化,常用操作一触即达,'
      '两个形态共用同一份会话与配置。';

  @override
  List<String> get welcomeTags => ['桌面 + 移动', '会话同步', '触控优化'];

  @override
  String get connectStepEyebrow => '连接，清晰可控';

  @override
  String get connectStepTitle => '连接形态';

  @override
  String get connectStepBody =>
      '本机连接(loopback)或已鉴权的远程连接可使用完整设置、凭据与模型配置。'
      '未经鉴权的局域网(LAN)连接保留核心聊天、审批与队列能力，'
      '特权面板会自动隐藏；连接前请确认主机可信。';

  @override
  List<String> get connectStepTags => ['本机 · 全功能', '鉴权远程 · 全功能', 'LAN · 核心能力'];

  @override
  String get readyEyebrow => '准备就绪';

  @override
  String get readyTitle => '开始使用';

  @override
  String get readyBody =>
      '创建或选择一个会话即可开始对话;侧栏可切换工作区,'
      '侧栏底部可随时进入设置，调整外观、连接与模型。祝使用愉快!';

  @override
  List<String> get readyTags => ['选择会话', '切换工作区', '随时调整'];

  @override
  String get onboardingBack => '上一步';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingFinish => '完成';

  @override
  String get attentionTitle => '需要你的关注';

  @override
  String get attentionEmpty => '暂无待处理事项';

  @override
  String get attendLater => '稍后处理';

  @override
  String get awaitingApprovalAndAnswer => '等待审批与回答';

  @override
  String get awaitingApproval => '等待审批';

  @override
  String get awaitingAnswer => '等待回答';

  @override
  String get todoPanelTitle => '任务';

  @override
  String todoDone(int n) => '$n 已完成';

  @override
  String todoInProgress(int n) => '$n 进行中';

  @override
  String todoPending(int n) => '$n 待处理';

  @override
  String get todoSummaryEmpty => '0 项';

  @override
  String statsTurnsSteps(int turns, int steps) => '$turns 轮 · $steps 步';

  @override
  String statsLlmDuration(String duration) => 'LLM $duration';

  @override
  String statsToolDuration(String duration) => '工具 $duration';

  @override
  String statsTtftMean(String duration) => 'TTFT 均值 $duration';

  @override
  String statsCacheHit(int percent) => '缓存命中 $percent%';

  @override
  String statsTokensIO(String input, String output) => '输入 $input · 输出 $output';

  @override
  String get chooseDirectory => '选择目录';

  @override
  String get closeTooltip => '关闭';

  @override
  String get homeCrumb => '主页';

  @override
  String get showHiddenEntries => '显示隐藏条目';

  @override
  String get folderNameHint => '新建文件夹名称';

  @override
  String get createFolder => '创建';

  @override
  String get chooseThisDirectory => '选择此目录';

  @override
  String get directoryEmpty => '此目录为空';

  // ---- 消息多选 ----
  @override
  String get selectAuxiliaryTitle => '多选包含思考与工具';
  @override
  String get selectAuxiliarySubtitle => '打开后，多选模式可选中思考过程与工具调用的文本';

  // ---- 工作步骤展示 ----
  @override
  String get transcriptViewTitle => '工作步骤展示';

  @override
  String get transcriptViewSubtitle => '选择希望看到多少工具调用细节';

  @override
  String get transcriptModeCompact => '简洁';

  @override
  String get transcriptModeStandard => '标准';

  @override
  String get transcriptModeDetailed => '详细';

  @override
  String get transcriptModeVerbose => '完全展开';
}
