import 'package:singleman/l10n/sections/connection.dart';

// connection 命名空间 zh 实现(原文自各抽取源逐字搬移)。
class ConnectionZh implements ConnectionL10n {
  const ConnectionZh();

  @override
  String get cordisAwaitingApproval => '待审批';

  @override
  String get cordisStarting => '启动中';

  @override
  String get cordisRunning => '运行中';

  @override
  String get cordisClientPending => '网页待挂';

  @override
  String get cordisStopped => '已停止';

  @override
  String get cordisFailed => '失败';

  @override
  String get approvalNotPending => '该审批请求已不在待处理列表';

  @override
  String get approvalAlreadyResolved => '该审批请求已被处理';

  @override
  String get pluginMissingFromInventory => '插件不在清单中(可能已被删除)';

  @override
  String get pluginNoRunnableVersion => '该插件没有可运行的版本';

  @override
  String get malformedActionResponse => '响应格式异常';

  @override
  String get noRunningInstance => '没有正在运行的实例';

  @override
  String actionFailedReason(String reason) => '失败($reason)';

  @override
  String get actionFailedFallback => '操作失败';

  @override
  String get actionTimedOut => '操作超时';

  @override
  String get fetchTimedOut => '拉取超时';

  @override
  String transportFailed(String detail) => '传输失败: $detail';

  @override
  String get presetStandardName => '标准模式';

  @override
  String get presetStandardDescription =>
      '功能完整的编码 Agent,支持文件编辑、Shell、文件与网页检索、Skills、计划、目标、子代理和工作流。';

  @override
  String get presetCodeName => 'PTC 模式';

  @override
  String get presetCodeDescription =>
      '具备标准模式的全部能力,并通过 Code Mode SDK 呈现工具,让模型用一个 TypeScript 程序组合多步操作。';

  @override
  String get presetMinimalName => '极简模式';

  @override
  String get presetMinimalDescription =>
      '仅提供持久 bash 与 str_replace_editor 的双工具编码 Agent。';

  @override
  String get presetCordisName => '创造模式';

  @override
  String get presetCordisDescription =>
      '用于创建自定义 Agent preset:具备标准模式的全部能力,并提供运行时检查、插件实验和 preset 创作指导。';

  @override
  String get presetErrInvalid => '该模式在主机上加载失败(agent-preset-invalid)';

  @override
  String get presetErrLocked => '会话已开始,工作模式已固定(agent-preset-locked)';

  @override
  String get presetErrNotFound => '该模式不存在,目录可能已更新(agent-preset-not-found)';

  @override
  String get presetErrConflict => '会话已绑定其他工作模式(agent-preset-conflict)';

  @override
  String get presetErrReadOnly => '该模式不支持此项操作(agent-preset-read-only)';

  @override
  String get presetErrBusy => '会话正忙,请稍后再试(agent-busy)';

  @override
  String get presetErrSessionNotFound => '会话不存在或已删除(session-not-found)';

  @override
  String get presetSwitchFailedFallback => '切换失败';

  @override
  String presetSwitchFailedCode(String code) => '切换失败($code)';

  @override
  String get presetStaleMountHint =>
      '该模式的组合文件在主机运行期间变更过(常见于 dsh 升级后未重启),新旧版本冲突且重试无效;重启 dsh 主机后即可恢复';

  @override
  String hostUnreachable(String reason) => '无法连接主机: $reason';

  @override
  String get dirListTimeout => '加载目录超时';

  @override
  String get dirListFailedFallback => '加载目录失败';

  @override
  String get dirUnreadableFallback => '该目录不可读(无权限或不是文件夹)';

  @override
  String get pickerModeBrowse => '宿主为原生选择器模式,无法远程浏览目录';

  @override
  String get pathInvalidFallback => '路径无效';

  @override
  String dirListFailedAt(String path, String base) => '无法读取「$path」: $base';

  @override
  String get dirExistsFallback => '已存在同名文件夹';

  @override
  String get dirCreateFailedFallback => '创建文件夹失败';

  @override
  String get pickerModeOperate => '宿主为原生选择器模式,无法远程操作目录';

  @override
  String get folderNameInvalidFallback => '文件夹名称无效';

  @override
  String subagentDiagnosticTitle(String reason) => '诊断($reason)';

  @override
  String get subagentNotFound => '子代理不存在或已失效';

  @override
  String get subagentParentUnavailable => '父会话不可用,无法操作该子代理';

  @override
  String get subagentNotResumable => '该子代理不可续聊(一次性执行或已结束)';

  @override
  String get subagentUnauthorized => '无权访问该子代理';

  @override
  String get subagentDeliveryUnavailable => '子代理消息投递暂不可用,请稍后重试';

  @override
  String get subagentCatalogDiagnostic => '子代理目录存在诊断异常,部分行不可用';

  @override
  String opFailedTyped(String type) => '操作失败($type)';

  @override
  String requestTimeoutDetail(String detail) => '请求超时: $detail';

  @override
  String opFailedDetail(String detail) => '操作失败: $detail';

  @override
  String unreachable(String authority, String detail) =>
      '无法连接 $authority: $detail';

  @override
  String connectionInterrupted(String detail) => '连接中断: $detail';

  @override
  String tlsHandshakeFailed(String detail) => 'TLS 握手失败: $detail';

  @override
  String get gatewayResponseNotJson => '网关响应不是 JSON';

  @override
  String get gatewayMissingToken => '网关响应缺少令牌';

  @override
  String get wrongPassword => '密码不正确';

  @override
  String get passwordLoginDisabled => '该网关未开启密码登录,请使用配对';

  @override
  String get tooManyAttempts => '尝试过于频繁,请稍后再试';

  @override
  String gatewayHttpError(int status) => '网关错误 (HTTP $status)';

  @override
  String get gatewayNotJsonObject => '网关响应不是 JSON 对象';

  @override
  String get pairCodeConflictRetry => '配对码生成冲突,请重试';

  @override
  String unknownCommandName(String name) => '未知命令 /$name';

  @override
  String commandDirectoryNotReady(String name) => '命令目录未就绪,拒绝执行 /$name';

  @override
  String commandExecuteFailed(String detail) => '命令执行失败: $detail';

  @override
  String get commandExecuteTimeout => '命令执行超时';

  @override
  String get ratingStale => '评分已过期,请重试';

  @override
  String noteTooLarge(int maxBytes) => '备注过长(上限 $maxBytes 字符)';

  @override
  String get feedbackReadTimeout => '反馈读取超时';

  @override
  String get ratingSubmitTimeout => '评分请求超时';

  @override
  String get ratingWithdrawTimeout => '评分撤回超时';

  @override
  String imageCountExceeded(int count, int max) => '图片数量超限($count > $max)';

  @override
  String mediaTypeUnsupported(String mediaType) => '不支持的媒体类型: $mediaType';

  @override
  String imageTooLarge(int bytes, int max) => '单张图片超限($bytes > $max 字节)';

  @override
  String pixelsExceeded(int pixels, int max) => '像素超限($pixels > $max)';

  @override
  String messageImageBytesExceeded(int total, int max) =>
      '消息图片总字节超限($total > $max)';
}
