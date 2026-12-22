import 'package:singleman/l10n/sections/pairing.dart';

// 抽取批次填充:pairing 命名空间 zh 实现(中文原文逐字搬移)。
class PairingZh implements PairingL10n {
  const PairingZh();

  @override
  String get title => '配对连接';

  @override
  String get heroSemantics => '手机与电脑安全连接示意图';

  @override
  String get chooseMethodHint => '与运行 DSH 的电脑连接,任选一种方式';

  @override
  String get scanPairRecommended => '扫码配对(推荐)';

  @override
  String get pasteInviteRecommended => '粘贴邀请配对(推荐)';

  @override
  String get scanInviteHint => '扫 Mac「移动接入」窗口的二维码 —— 网关地址由二维码自带,不会用到下方手填的地址';

  @override
  String get pasteInviteHint =>
      '粘贴 Mac「移动接入」窗口复制的邀请链接 —— 网关地址由邀请自带,不会用到下方手填的地址';

  @override
  String get orManualPairing => '或 手动配对';

  @override
  String detectedInviteHint(String target) => '检测到邀请 · $target';

  @override
  String get detectedInviteAction => '一键连接';

  @override
  String get gatewayLabel => '网关地址(手动配对用)';

  @override
  String get gatewayHelper => '填网关地址 → 生成配对码 → 输入 Mac「移动接入」窗口;粘贴裸 10 位码也按此地址发起';

  @override
  String deviceNameLabel(String name) => '本机名称 · $name';

  @override
  String get localDeviceName => '本机';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin内容不是有效的配对邀请'
      '(应扫 dsh web「移动接入」的二维码;或系统相机扫码后在落地页点「复制」再粘贴)';

  @override
  String get scanOrigin => '扫码';

  @override
  String get clipboardOrigin => '剪贴板';

  @override
  String get directConnectTitle => '直连';

  @override
  String directConnectHint(String label) =>
      '直连到 $label(同一局域网 / Tailscale,不经中转网关)';

  @override
  String get directConnectAction => '直连连接';

  @override
  String directConnectFailed(String detail) => '直连失败: $detail';

  @override
  String get badAddressFormat => '地址格式不对,仅支持 http:// 或 https://';

  @override
  String pairStartFailed(String detail) => '发起配对失败: $detail';

  @override
  String pollFailed(String message) => '轮询失败: $message';

  @override
  String get codeAlreadyUsed => '该配对码已被使用,请重新发起';

  @override
  String tokenExpiredNotice(String date) => '配对令牌已于 $date 过期,请重新扫码配对';

  @override
  String get tokenRejectedNotice => '配对已失效(令牌被网关拒绝),请重新扫码配对';

  @override
  String get codeExpired => '配对码已过期,请重新发起';

  @override
  String confirmFailed(String detail) => '确认配对失败: $detail';

  @override
  String selfCode(String code) => '本机码 $code';

  @override
  String get waitingNoInvite => '把这个码输入 Mac 的 dsh web「移动接入」页(或终端 pair.sh):';

  @override
  String waitingWithInvite(String label, String authority) =>
      '来自 $label 的扫码邀请已就绪(网关 $authority);Mac 侧会自动应约:';

  @override
  String get codeValidDuration => '10 分钟内有效';

  @override
  String get waitingForHost => '等待电脑应约…';

  @override
  String get cancelAction => '取消';

  @override
  String get pickMatchingHostCode => '选择与 Mac 终端显示一致的主机码';

  @override
  String anchoredHostCode(String formatted) => '你要连接的 Mac 应显示主机码 $formatted';

  @override
  String inviteOfferHint(String label) => '来自 $label —— 绿色卡片即为扫码的那台 Mac';

  @override
  String get verifyMatchGuidance => '显示的码与你要连接的 Mac 屏幕一致 → 点击卡片右侧的 ✓ 图标确认';

  @override
  String get verifyMismatchWarning =>
      '出现了不匹配的码 → 可能是恶意连接:你的网关(gateway)服务器可能已被攻破,请勿点选';

  @override
  String get scanMatchedBadge => '扫码匹配';

  @override
  String offerSubtitle(String hostLabel, int port) => '$hostLabel · 隧道 $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => '正在确认配对…';

  @override
  String get switchPairedHost => '切换到已配对的主机';

  @override
  String get tapToSwitchHost => '点击切换到此主机';

  @override
  String get generatePairingCode => '生成配对码';

  @override
  String get qrScanTitle => '扫码配对';

  @override
  String get aimAtQrHint => '对准 Mac 上 dsh web「移动接入」的二维码';

  @override
  String get torchOffTooltip => '关闭手电';

  @override
  String get torchOnTooltip => '打开手电';

  @override
  String get pasteFromClipboard => '从剪贴板粘贴';

  @override
  String get cameraDeniedMessage =>
      '相机权限被拒绝。\n到系统设置放开 DshAPP 的相机权限后重试,'
      '或用系统相机扫码后在落地页点「复制」,回到这里粘贴。';

  @override
  String cameraUnavailable(String code) => '相机不可用($code)。\n可重试,或改用剪贴板粘贴邀请。';

  @override
  String get retryAction => '重试';

  @override
  String get communityDisclaimer =>
      '本 APP 为社区版本,与 DeepSeek Harness 官方无任何直接联系,'
      '只为方便鸿蒙设备上移动连接使用主机上的 DeepSeek Harness。';

  @override
  List<String> get summaryPoints => const <String>[
    'DeepSeek Harness(dsh)的开发者终端控制工具,面向程序员',
    '不收集任何数据 —— 无账号、无广告、无统计、无追踪',
    '不提供后台服务与 LLM 服务,服务由你自己连接的宿主提供',
    '点「同意」后才会发起网络连接,连接目标完全由你配置',
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection('一、我们如何收集和使用信息', <String>[
      'DshAPP 不收集任何个人信息:无账号系统、无设备标识采集、无统计/广告/追踪 SDK、无崩溃上报。',
      '你与宿主的会话内容仅在你的设备与你自行配置的宿主之间传输,我们不参与、不可见。',
    ]),
    PolicySection('二、服务提供方式', <String>[
      '本应用是编程工具 DeepSeek Harness(dsh)的终端控制工具,自身不提供任何后台服务与 LLM 服务。',
      '所有服务由你(开发者)连接的后台与 DeepSeek Harness 提供。',
    ]),
    PolicySection('三、本地数据与存储', <String>[
      '应用仅在本机保存:配对凭证(设备令牌)、设备名与界面偏好;卸载即全部清除。',
      '设备名仅在配对/连接时发送给你自己的网关,用于宿主端「已配对设备」展示。',
    ]),
    PolicySection('四、系统权限说明', <String>[
      '网络权限:连接你配置的宿主与网关,传输会话与控制指令。',
      '相机权限(移动版 Android/iOS/OHOS):仅用于扫描配对二维码完成配对,不拍照、不录像;'
          '拒绝授权不影响其他功能,可改用手动输入或剪贴板配对。桌面版不申请相机权限。',
    ]),
    PolicySection('五、你的权利', <String>[
      '你可随时在系统设置中撤销权限;卸载应用即可删除全部本地数据;不同意本政策可随时退出应用。',
    ]),
    PolicySection('六、政策更新与联系我们', <String>[
      '政策实质变更时,将在应用内重新征得你的同意。',
      '如有疑问或需行使数据权利,请联系:iptton@gmail.com',
    ]),
  ];

  @override
  String get declinedDialogTitle => '不同意并退出?';

  @override
  String get declinedDialogBody =>
      '不同意《隐私政策》将无法使用 DshAPP。'
      '若仅对部分条款有疑问,可选择「再想想」,或通过邮件联系我们。';

  @override
  String get declineReconsider => '再想想';

  @override
  String get declineAndExit => '不同意并退出';

  @override
  String fullPolicyLine(String url) => '完整隐私政策:$url';

  @override
  String get declineAction => '不同意';

  @override
  String get agreeAndContinue => '同意并继续';

  @override
  String get welcomeTitle => '欢迎使用 DshAPP';

  @override
  String get welcomeSubtitle => '使用前,请阅读并同意《隐私政策》';
}
