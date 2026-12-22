// SettingsL10n — settings 命名空间文案契约。
//
// 成员按来源分组:设置中心(settings_screen)、连接配置(connect_config)、
// 模型选择器(model_picker)、设备名对话框(device_name_dialog)、主题行
// (theme_mode_row)、首用引导(onboarding_sheet)、关注聚合弹窗
// (session_attention_dialog)、任务面板(todo_panel)、统计条(stats_bar)、
// 目录浏览弹层(directory_browse_sheet)。通用短词(取消/重试等)在本
// 命名空间内就近出现,不强行归并 common。
abstract class SettingsL10n {
  const SettingsL10n();

  /// 设置中心「外观」分区的语言选择行标题(language_row.dart 依赖)。
  String get language;

  // ---- 设置中心页框与刷新(settings_screen) ----

  /// 入口行与 AppBar 标题「设置」。
  String get settingsTitle;

  /// AppBar 刷新按钮 busy 态 tooltip「正在刷新」。
  String get refreshing;

  /// AppBar 刷新按钮空闲态 tooltip「刷新」。
  String get refreshTooltip;

  /// 分区头「会话」。
  String get sectionSession;

  /// 分区头「连接」。
  String get sectionConnection;

  /// 分区头「外观」。
  String get sectionAppearance;

  /// 分区头「模型提供方」。
  String get sectionProviders;

  /// 分区头「通用」。
  String get sectionGeneral;

  /// 特权分区列表为空时的占位「无可用提供方」。
  String get noProviders;

  /// 特权分区加载失败前缀:`刷新失败: <detail>`。
  String reloadFailed(String detail);

  /// 写操作失败 SnackBar 前缀:`操作失败: <detail>`。
  String operationFailed(String detail);

  /// CAS 冲突固定提示「配置已在别处修改,已重新加载」。
  String get conflictReloaded;

  // ---- 会话分区:模型选择行 ----

  /// 行标题「模型选择」。
  String get pickModel;

  /// 行副标题「为当前会话选择模型与推理力度」。
  String get pickModelSubtitle;

  // ---- 连接分区:配对/主机簿 ----

  /// 配对入口行标题「发起配对」。
  String get startPairing;

  /// 配对入口行副标题「生成配对码,与运行 DSH 的电脑配对」。
  String get startPairingSubtitle;

  /// 多主机形态的添加行标题「添加主机(配对)」。
  String get addHost;

  /// 添加行副标题「生成配对码,与另一台运行 DSH 的电脑配对」。
  String get addHostSubtitle;

  /// 设备名行标题与编辑对话框标题「本机名称」。
  String get deviceNameTitle;

  /// 设备名行带当前值的标题:`本机名称 · <value>`。
  String deviceNameWithValue(String value);

  /// 设备名行副标题「配对时展示给电脑的设备名」。
  String get deviceNameSubtitle;

  /// 已连接且机器名缺省的状态行标题「已连接」。
  String get connected;

  /// 已连接带机器名的标题:`已连接 · <machine>`。
  String connectedWith(String machine);

  /// 活动主机行副标题「已连接 · 会话可用」。
  String get connectedSessionsAvailable;

  /// 未连接状态行标题「未连接」。
  String get disconnected;

  /// 未连接带机器名的标题:`<machine> · 未连接`。
  String disconnectedWith(String machine);

  /// 断线副标题「连接中断,自动重连中」。
  String get reconnectingLost;

  /// 在线副标题「DSH 服务在线,会话可用」。
  String get dshOnline;

  /// 非活动主机行副标题「点击切换到此主机」。
  String get tapToSwitchHost;

  /// 断线重连按钮 tooltip「重连」。
  String get reconnect;

  /// 删除主机行 tooltip 与确认弹窗标题「删除主机」。
  String get removeHost;

  /// 删除**活动**主机正文:`将移除「<name>」的配对凭证,…不可撤销。`。
  String removeHostActiveBody(String name);

  /// 删除非活动主机正文:`将移除「<name>」的配对凭证。此操作不可撤销。`。
  String removeHostInactiveBody(String name);

  /// 确认按钮「删除」。
  String get delete;

  /// 通用取消按钮「取消」。
  String get cancel;

  // ---- 提供方列表 ----

  /// 可路由徽标/副标题「可路由」。
  String get routableBadge;

  /// 无凭据引用时的副标题「未配置」。
  String get notConfigured;

  /// 自定义提供方徽标「自定义」。
  String get customBadge;

  // ---- 通用分区:权限预设 ----

  /// 权限预设行标题与底部选择器标题「默认权限预设」。
  String get defaultPermissionPreset;

  /// 预设更新成功提示:`默认权限已更新为 <preset>`(preset 为 Title Case)。
  String permissionUpdatedTo(String preset);

  /// 预设行未设置占位「未设置」。
  String get notSet;

  // ---- 风险确认(danger-full-access) ----

  /// 弹窗标题「风险确认:完全访问」。
  String get dangerConfirmTitle;

  /// 弹窗正文(风险说明,含协议常量 danger-full-access 原样保留)。
  String get dangerConfirmBody;

  /// 确认按钮「我了解风险,继续」。
  String get dangerConfirmAccept;

  // ---- 提供方编辑二级页 ----

  /// 密钥为空校验错误「请输入 API 密钥」。
  String get apiKeyRequired;

  /// 无凭据引用错误「该提供方没有关联凭据引用，无法写入密钥」。
  String get credentialRefMissing;

  /// 密钥保存成功「密钥已保存」。
  String get keySaved;

  /// baseURL 校验错误「请输入有效的 HTTP 或 HTTPS 地址」。
  String get invalidBaseUrl;

  /// Base URL 保存成功「Base URL 已保存」。
  String get baseUrlSaved;

  /// 模型列表应用成功「模型列表已更新」。
  String get modelsUpdated;

  /// 删除按钮/弹窗标题「删除提供方」。
  String get deleteProvider;

  /// 删除确认正文:`将删除「<name>」的配置[+凭据子句]。此操作不可撤销。`;
  /// [credentialRef] 非空时补「并清除其关联凭据」子句(zh 字节保持原拼接)。
  String deleteProviderBody(String name, String? credentialRef);

  /// 删除成功提示「已删除」。
  String get deleted;

  /// 字段标签「API 密钥」。
  String get apiKeyLabel;

  /// 已配置徽标「已配置」。
  String get configuredBadge;

  /// 密钥输入框 hint「输入密钥以覆盖(值只写,不清显)」。
  String get apiKeyHint;

  /// 密钥可见性切换 tooltip「显示密钥」。
  String get showKeyTooltip;

  /// 密钥可见性切换 tooltip「隐藏密钥」。
  String get hideKeyTooltip;

  /// 忙碌按钮标签「保存中…」。
  String get saving;

  /// 保存密钥按钮「保存密钥」。
  String get saveKey;

  /// 字段标签「Base URL」。
  String get baseUrlLabel;

  /// 保存 Base URL 按钮「保存 Base URL」。
  String get saveBaseUrl;

  /// 字段标签「模型」。
  String get modelsLabel;

  /// 模型列表为空占位「暂无模型」。
  String get noModels;

  /// 忙碌按钮标签「获取中…」。
  String get discovering;

  /// 发现模型按钮「获取可用模型」。
  String get discoverModelsAction;

  /// 发现失败:`获取失败: <detail>`。
  String discoverFailed(String detail);

  /// 发现结果为空「请求成功，但没有发现可用模型」。
  String get discoveredEmpty;

  /// 可发现模型段字段标签「可用模型(勾选后应用)」。
  String get availableModelsLabel;

  /// 忙碌按钮标签「应用中…」。
  String get applying;

  /// 应用所选模型按钮「应用所选模型」。
  String get applySelectedModels;

  /// 忙碌按钮标签「删除中…」。
  String get deleting;

  /// 状态行(绿):密钥已配置。
  String get providerKeyConfigured;

  /// 状态行(红)/状态点语义(红):凭据缺失。
  String get credentialsMissing;

  /// 状态行(灰):无凭据引用。
  String get credentialsNoRef;

  /// 状态点语义(绿):凭据已配置。
  String get semanticCredentialsConfigured;

  /// 状态点语义(灰):未配置凭据。
  String get semanticCredentialsNone;

  // ---- 页面杂项 ----

  /// 只读横幅「当前配置为只读；可以查看内容，但无法保存或删除。」。
  String get readOnlyNotice;

  /// 非特权形态占位说明「模型提供方与通用配置仅在桌面同机(loopback)或
  /// 已鉴权远程形态可用」。
  String get privilegeNote;

  /// 加载失败重试按钮「重试」。
  String get retry;

  // ---- 连接配置对话框(connect_config) ----

  /// 对话框标题「连接 DSH 主机」。
  String get connectHostTitle;

  /// LAN 直连帮助文字(dsh 启动参数样例原样保留)。
  String get connectLanHelper;

  /// 确认按钮「连接」。
  String get connectAction;

  /// 特权面隐藏占位「此功能仅在桌面同机(loopback)形态可用」。
  String get privilegeHiddenNote;

  // ---- 模型选择器(model_picker) ----

  /// 目录加载失败:`加载失败: <error>`。
  String loadFailed(String error);

  /// 当前 provider 不可路由警示(model-unavailable 协议词原样保留)。
  String get unroutableWarning;

  /// 推理力度下拉标签「推理力度」。
  String get reasoningEffortLabel;

  /// 选择器标题「选择模型」。
  String get selectModel;

  /// 确认按钮「应用」。
  String get apply;

  // ---- 设备名对话框(device_name_dialog) ----

  /// 名称校验失败内联错误「名称不能为空或「localhost」(1-32 字符)」。
  String get deviceNameInvalid;

  /// 输入框标签「设备名」。
  String get deviceNameFieldLabel;

  /// 输入框 hint「如 iPhone-书房 或 Android-Pixel8」。
  String get deviceNameHint;

  /// 保存按钮「保存」。
  String get save;

  // ---- 主题行(theme_mode_row) ----

  /// 主题持久化失败恢复提示「主题保存失败,已恢复之前的选择」。
  String get themeSaveFailedRestored;

  /// 浅色段「浅色」。
  String get themeLight;

  /// 深色段「深色」。
  String get themeDark;

  /// 跟随系统段「跟随系统」。
  String get themeSystem;

  /// 段落读屏语义:`<label>主题`(zh 语序;各语言自行组句)。
  String themeSegmentSemantics(String label);

  // ---- 首用引导(onboarding_sheet) ----

  /// 第 1 步眉题「你的 AI 工作台」。
  String get welcomeEyebrow;

  /// 第 1 步标题「欢迎使用 DshAPP」。
  String get welcomeTitle;

  /// 第 1 步正文(品牌名 DshAPP/dsh 原样保留)。
  String get welcomeBody;

  /// 第 1 步特性标签。
  List<String> get welcomeTags;

  /// 第 2 步眉题「连接，清晰可控」。
  String get connectStepEyebrow;

  /// 第 2 步标题「连接形态」。
  String get connectStepTitle;

  /// 第 2 步正文(LAN/loopback 能力差异说明)。
  String get connectStepBody;

  /// 第 2 步特性标签。
  List<String> get connectStepTags;

  /// 第 3 步眉题「准备就绪」。
  String get readyEyebrow;

  /// 第 3 步标题「开始使用」。
  String get readyTitle;

  /// 第 3 步正文。
  String get readyBody;

  /// 第 3 步特性标签。
  List<String> get readyTags;

  /// 上一步按钮「上一步」。
  String get onboardingBack;

  /// 下一步按钮「下一步」。
  String get onboardingNext;

  /// 末步完成按钮「完成」。
  String get onboardingFinish;

  // ---- 关注聚合弹窗(session_attention_dialog) ----

  /// 弹窗标题「需要你的关注」。
  String get attentionTitle;

  /// 空列表占位「暂无待处理事项」。
  String get attentionEmpty;

  /// 稍后处理按钮「稍后处理」。
  String get attendLater;

  /// 条目详情:既有待审批又有待问答「等待审批与回答」。
  String get awaitingApprovalAndAnswer;

  /// 条目详情:仅待审批「等待审批」。
  String get awaitingApproval;

  /// 条目详情:仅待问答「等待回答」。
  String get awaitingAnswer;

  // ---- 任务面板(todo_panel) ----

  /// 面板标题与读屏语义「任务」。
  String get todoPanelTitle;

  /// 进度摘要已完成段:`<n> 已完成`。
  String todoDone(int n);

  /// 进度摘要进行中段:`<n> 进行中`。
  String todoInProgress(int n);

  /// 进度摘要待处理段:`<n> 待处理`。
  String todoPending(int n);

  /// 进度摘要全零兜底「0 项」。
  String get todoSummaryEmpty;

  // ---- 统计条(stats_bar) ----

  /// 轮数步数组:`<turns> 轮 · <steps> 步`。
  String statsTurnsSteps(int turns, int steps);

  /// LLM 耗时段:`LLM <duration>`。
  String statsLlmDuration(String duration);

  /// 工具耗时段:`工具 <duration>`。
  String statsToolDuration(String duration);

  /// TTFT 均值段:`TTFT 均值 <duration>`。
  String statsTtftMean(String duration);

  /// 缓存命中率:`缓存命中 <percent>%`。
  String statsCacheHit(int percent);

  /// token 计数组:`输入 <input> · 输出 <output>`(值为预格式化容量)。
  String statsTokensIO(String input, String output);

  // ---- 目录浏览弹层(directory_browse_sheet) ----

  /// 标题「选择目录」。
  String get chooseDirectory;

  /// 关闭按钮 tooltip「关闭」。
  String get closeTooltip;

  /// 面包屑主页「主页」。
  String get homeCrumb;

  /// 隐藏条目开关「显示隐藏条目」。
  String get showHiddenEntries;

  /// 新建文件夹输入 hint「新建文件夹名称」。
  String get folderNameHint;

  /// 创建按钮「创建」。
  String get createFolder;

  /// 确认按钮「选择此目录」。
  String get chooseThisDirectory;

  /// 空目录占位「此目录为空」。
  String get directoryEmpty;

  // ---- 消息多选 ----

  /// 多选包含思考与工具内容(开关标题)。
  String get selectAuxiliaryTitle;

  /// 开关副标题:说明打开后可选中思考过程与工具调用文本。
  String get selectAuxiliarySubtitle;

  // ---- 工作步骤展示 ----

  /// 工作步骤展示(四选一行标题;web ui-chat settings.transcript.title)。
  String get transcriptViewTitle;

  /// 行副标题:说明选择希望看到多少工具调用细节。
  String get transcriptViewSubtitle;

  /// 档位:简洁(compact)。
  String get transcriptModeCompact;

  /// 档位:标准(standard)。
  String get transcriptModeStandard;

  /// 档位:详细(detailed)。
  String get transcriptModeDetailed;

  /// 档位:完全展开(verbose)。
  String get transcriptModeVerbose;
}
