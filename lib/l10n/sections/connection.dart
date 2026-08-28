// ConnectionL10n — connection 命名空间文案契约:连接层用户可见消息
// (cordis 插件域回执与状态、agentPreset 错误映射、目录浏览错误码、
// 子代理错误映射、登录/配对失败文案、斜杠命令拒绝、反馈 CAS 异常、
// 图片附件本地预拒)。
abstract class ConnectionL10n {
  const ConnectionL10n();

  // ── Cordis 插件面板状态标签(lib/sessions/cordis_store.dart)──

  /// 有 client 半的激活请求等待用户决定。
  String get cordisAwaitingApproval;

  /// Host 半启动中。
  String get cordisStarting;

  /// 运行中。
  String get cordisRunning;

  /// Host 半已启动,client 半等任一网页挂载。
  String get cordisClientPending;

  /// 无活动 run。
  String get cordisStopped;

  /// 最近一次激活失败。
  String get cordisFailed;

  // ── Cordis 动作回执(面板行内联展示)──

  /// 批准时审批请求已不在待处理列表。
  String get approvalNotPending;

  /// 拒绝时该审批请求已被别处先答。
  String get approvalAlreadyResolved;

  /// 目标插件不在清单中(可能已被删除);run/stop/remove 共用。
  String get pluginMissingFromInventory;

  /// 目标包缺失,无可运行版本。
  String get pluginNoRunnableVersion;

  /// 动作响应不是合法 receipt 对象。
  String get malformedActionResponse;

  /// not-running 按已停止论的成功提示。
  String get noRunningInstance;

  /// 动作失败且宿主给了 reason(zh:「失败($reason)」)。
  String actionFailedReason(String reason);

  /// 动作失败的兜底文案。
  String get actionFailedFallback;

  /// 动作请求超时。
  String get actionTimedOut;

  /// inventory 拉取超时(degraded 错误位)。
  String get fetchTimedOut;

  /// 载波错误的统一前缀行(zh:「传输失败: $detail」);cordis/子代理/命令共用。
  String transportFailed(String detail);

  // ── 内置工作模式显示文案(builtinPresetCopy)──

  String get presetStandardName;
  String get presetStandardDescription;
  String get presetCodeName;
  String get presetCodeDescription;
  String get presetMinimalName;
  String get presetMinimalDescription;
  String get presetCordisName;
  String get presetCordisDescription;

  // ── 工作模式切换业务错误码映射(agentPresetErrorMessage)──

  String get presetErrInvalid;
  String get presetErrLocked;
  String get presetErrNotFound;
  String get presetErrConflict;
  String get presetErrReadOnly;
  String get presetErrBusy;
  String get presetErrSessionNotFound;

  /// 非业务异常(null code)兜底。
  String get presetSwitchFailedFallback;

  /// 未知错误码兜底(zh:「切换失败($code)」)。
  String presetSwitchFailedCode(String code);

  /// agent-preset-invalid 且根因为 "is already registered" 的追加提示
  /// (常设挂载新旧代冲突)。拼在 base 之后,调用点自带换行。
  String get presetStaleMountHint;

  // ── 目录浏览(lib/sessions/directory_store.dart)──

  /// 载波不可达(zh:「无法连接主机: $reason」)。
  String hostUnreachable(String reason);

  /// 目录装载超时。
  String get dirListTimeout;

  /// 目录装载失败兜底。
  String get dirListFailedFallback;

  /// 目录域 unreadable 的兜底语义。
  String get dirUnreadableFallback;

  /// 宿主为原生选择器模式,无法远程浏览目录。
  String get pickerModeBrowse;

  /// 路径无效(bad-request 兜底)。
  String get pathInvalidFallback;

  /// 带路径的装载失败(zh:「无法读取「$path」: $base」)。
  String dirListFailedAt(String path, String base);

  /// 创建冲突(directory-exists 兜底)。
  String get dirExistsFallback;

  /// 创建失败兜底(list/create 两处共用)。
  String get dirCreateFailedFallback;

  /// 宿主为原生选择器模式,无法远程操作目录。
  String get pickerModeOperate;

  /// 文件夹名称无效(bad-request 兜底)。
  String get folderNameInvalidFallback;

  // ── 子代理(lib/sessions/subagent_store.dart)──

  /// 目录 diagnostic 行标题(zh:「诊断($reason)」)。
  String subagentDiagnosticTitle(String reason);

  String get subagentNotFound;
  String get subagentParentUnavailable;
  String get subagentNotResumable;
  String get subagentUnauthorized;
  String get subagentDeliveryUnavailable;
  String get subagentCatalogDiagnostic;

  /// 未知 RpcError 变体(zh:「操作失败($type)」,值为 runtimeType 名)。
  String opFailedTyped(String type);

  /// 请求超时带明细(zh:「请求超时: $detail」)。
  String requestTimeoutDetail(String detail);

  /// 未归类失败带明细(zh:「操作失败: $detail」)。
  String opFailedDetail(String detail);

  // ── 登录与配对(remote_auth.dart + pairing.dart)──

  /// 连接建立失败(zh:「无法连接 $authority: $detail」)。
  String unreachable(String authority, String detail);

  /// 连接中断(zh:「连接中断: $detail」)。
  String connectionInterrupted(String detail);

  /// TLS 握手失败(zh:「TLS 握手失败: $detail」)。
  String tlsHandshakeFailed(String detail);

  /// 网关响应不是 JSON。
  String get gatewayResponseNotJson;

  /// 网关响应缺少令牌。
  String get gatewayMissingToken;

  /// 密码登录被拒(401)。
  String get wrongPassword;

  /// 网关未开启密码登录(403)。
  String get passwordLoginDisabled;

  /// 登录限速(409)。
  String get tooManyAttempts;

  /// 其他 HTTP 状态(zh:「网关错误 (HTTP $status)」)。
  String gatewayHttpError(int status);

  /// 配对端点响应不是 JSON 对象。
  String get gatewayNotJsonObject;

  /// 配对码生成冲突(3 次重试后仍失败)。
  String get pairCodeConflictRetry;

  // ── 斜杠命令(command_store.dart 本地拒绝与执行失败)──

  /// 本地预校验:未知命令(zh:「未知命令 /$name」)。
  String unknownCommandName(String name);

  /// 目录未就绪的本地拒绝(zh:「命令目录未就绪,拒绝执行 /$name」)。
  String commandDirectoryNotReady(String name);

  /// 远程执行失败带 detail(zh:「命令执行失败: $detail」)。
  String commandExecuteFailed(String detail);

  /// 远程执行超时。
  String get commandExecuteTimeout;

  // ── 消息反馈(feedback_store.dart 异常 message;UI 直接展示)──

  /// CAS 冲突(自动重读后抛出)。
  String get ratingStale;

  /// 备注超长(zh:「备注过长(上限 $maxBytes 字符)」)。
  String noteTooLarge(int maxBytes);

  /// 反馈读取超时。
  String get feedbackReadTimeout;

  /// 评分提交超时。
  String get ratingSubmitTimeout;

  /// 评分撤回超时。
  String get ratingWithdrawTimeout;

  // ── 图片附件本地预拒(attachments.dart validateImages)──

  /// 张数超限(zh:「图片数量超限($count > $max)」)。
  String imageCountExceeded(int count, int max);

  /// 媒体类型不在闭合枚举内(zh:「不支持的媒体类型: $mediaType」)。
  String mediaTypeUnsupported(String mediaType);

  /// 单张字节超限(zh:「单张图片超限($bytes > $max 字节)」)。
  String imageTooLarge(int bytes, int max);

  /// 像素超限(zh:「像素超限($pixels > $max)」)。
  String pixelsExceeded(int pixels, int max);

  /// 每条消息总字节超限(zh:「消息图片总字节超限($total > $max)」)。
  String messageImageBytesExceeded(int total, int max);
}
