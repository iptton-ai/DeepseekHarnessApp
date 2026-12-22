// PairingL10n — pairing 命名空间文案契约(配对页/扫码页/隐私门/登录壳)。
//
// zh 为产品发源语言(逐字保留原文);en 对齐 dsh web 客户端词表
// (配对/pairing、移动接入/Mobile Access)。

/// 一条隐私政策分节(标题 + 若干段落),隐私门正文结构单元。
class PolicySection {
  const PolicySection(this.heading, this.paragraphs);

  /// 分节标题(如「一、我们如何收集和使用信息」)。
  final String heading;

  /// 本节段落逐条陈列(Semantics header 标记标题,段落小字正文)。
  final List<String> paragraphs;
}

abstract class PairingL10n {
  const PairingL10n();

  // ── 配对页(pairing_page.dart) ────────────────────────────────────────

  /// AppBar 标题。
  String get title;

  /// 首屏示意图的语义标签。
  String get heroSemantics;

  /// 方式选择提示行。
  String get chooseMethodHint;

  /// 推荐入口按钮:有扫码包支持时的文案。
  String get scanPairRecommended;

  /// 推荐入口按钮:桌面剪贴板兜底形态的文案。
  String get pasteInviteRecommended;

  /// 扫码入口下方的解释行(网关地址由二维码自带)。
  String get scanInviteHint;

  /// 粘贴入口下方的解释行(网关地址由邀请自带)。
  String get pasteInviteHint;

  /// 「手动配对」分隔标题。
  String get orManualPairing;

  /// 剪贴板检测到可用邀请时的提示行:`检测到邀请 · {target}`。
  String detectedInviteHint(String target);

  /// 剪贴板检测到可用邀请时的一键连接按钮。
  String get detectedInviteAction;

  /// 网关地址输入框 label。
  String get gatewayLabel;

  /// 网关地址输入框 helper(流程说明)。
  String get gatewayHelper;

  /// 设备名行:`本机名称 · {name}`。
  String deviceNameLabel(String name);

  /// 设备名缺省时的本机占位名(也用于改名弹窗预填兜底)。
  String get localDeviceName;

  /// 设备名装载前的省略号占位。
  String get namePlaceholder;

  /// 无效邀请错误:`{origin}内容不是有效的配对邀请(…)`。
  ///
  /// [origin] 来源词,见 [scanOrigin]/[clipboardOrigin]。
  String invalidInvite(String origin);

  /// 邀请来源词:扫二维码进入。
  String get scanOrigin;

  /// 邀请来源词:剪贴板粘贴进入。
  String get clipboardOrigin;

  /// 直连卡标题(dshapp-direct 邀请;不经中转网关)。
  String get directConnectTitle;

  /// 直连卡说明:`直连到 {label},不经中转网关`。
  String directConnectHint(String label);

  /// 直连卡连接按钮。
  String get directConnectAction;

  /// 直连连接失败:`直连失败: {detail}`。
  String directConnectFailed(String detail);

  /// 网关地址格式错误(手输发起与邀请配对共用)。
  String get badAddressFormat;

  /// 发起配对异常:`发起配对失败: {detail}`。
  ///
  /// [detail] 为底层错误的字符串化文本,不参与翻译。
  String pairStartFailed(String detail);

  /// 轮询持续失败:`轮询失败: {message}`。
  String pollFailed(String message);

  /// 配对码已被使用(confirmed 状态残留)提示重试。
  String get codeAlreadyUsed;

  /// 配对令牌过期(网关令牌 TTL 到期)被挡回配对页的提示:`配对令牌已于 {date} 过期,请重新扫码配对`。
  /// [date] 为 yyyy-MM-dd(本地时区),数字字形跨语言通用。
  String tokenExpiredNotice(String date);

  /// 配对令牌被网关拒绝(吊销/未绑定宿主;本地无法判定具体原因)的提示。
  String get tokenRejectedNotice;

  /// 配对码已过期提示重新发起。
  String get codeExpired;

  /// 确认配对异常:`确认配对失败: {detail}`。
  String confirmFailed(String detail);

  /// offers 页顶部本机码展示:`本机码 {code}`。
  String selfCode(String code);

  /// 等待应约说明:无邀请标签的手输流程。
  String get waitingNoInvite;

  /// 等待应约说明:扫码邀请流程。[label] 邀出机器名;[authority] 网关。
  String waitingWithInvite(String label, String authority);

  /// 配对码有效期说明。
  String get codeValidDuration;

  /// 等待电脑应约状态行。
  String get waitingForHost;

  /// 取消配对按钮。
  String get cancelAction;

  /// offers 选择指引:非锚定(手输)流程。
  String get pickMatchingHostCode;

  /// offers 选择指引:扫码锚定流程;[formatted] 为主机码分段展示文本。
  String anchoredHostCode(String formatted);

  /// 扫码锚定附加说明行:[label] 为邀出机器名。
  String inviteOfferHint(String label);

  /// 双向核对指引:一致才确认。
  String get verifyMatchGuidance;

  /// 双向核对指引:陌生主机码警告。
  String get verifyMismatchWarning;

  /// 锚定匹配徽标文字。
  String get scanMatchedBadge;

  /// offer 卡副标题:`{hostLabel} · 隧道 {port}`。
  String offerSubtitle(String hostLabel, int port);

  /// offer 宿主名缺省占位(Mac)。
  String get defaultHostName;

  /// 确认进行中的状态行。
  String get confirming;

  /// 已配对主机切换区标题。
  String get switchPairedHost;

  /// 主机条目副标题(hostLabel 为空时)。
  String get tapToSwitchHost;

  /// 生成配对码提交按钮。
  String get generatePairingCode;

  // ── 扫码页(qr_scan_page.dart) ─────────────────────────────────────────

  /// 扫码页 AppBar 标题。
  String get qrScanTitle;

  /// 取景框上方指引。
  String get aimAtQrHint;

  /// 手电筒已开启时的 tooltip(点击关闭)。
  String get torchOffTooltip;

  /// 手电筒已关闭时的 tooltip(点击打开)。
  String get torchOnTooltip;

  /// 剪贴板兜底按钮(取景层与错误面共用)。
  String get pasteFromClipboard;

  /// 相机权限被拒的错误面文案。
  String get cameraDeniedMessage;

  /// 相机不可用的错误面文案;[code] 为底层 errorCode 名,不翻译。
  String cameraUnavailable(String code);

  /// 相机错误面重试按钮。
  String get retryAction;

  // ── 隐私门(privacy_gate.dart) ─────────────────────────────────────────

  /// 社区版声明(合规话术,勿软化)。
  String get communityDisclaimer;

  /// 门页摘要卡要点(顺序即渲染顺序)。
  List<String> get summaryPoints;

  /// 全量政策正文分节(顺序即渲染顺序)。
  List<PolicySection> get policySections;

  /// 拒绝确认弹窗标题。
  String get declinedDialogTitle;

  /// 拒绝确认弹窗正文。
  String get declinedDialogBody;

  /// 弹窗留在应用按钮。
  String get declineReconsider;

  /// 弹窗确认退出按钮。
  String get declineAndExit;

  /// 政策全文链接行;[url] 由 --dart-define 注入,字面不进本命名空间。
  String fullPolicyLine(String url);

  /// 门页「不同意」按钮。
  String get declineAction;

  /// 门页「同意并继续」按钮。
  String get agreeAndContinue;

  /// 门页欢迎标题。
  String get welcomeTitle;

  /// 门页欢迎副标题(须阅读并同意政策)。
  String get welcomeSubtitle;
}
