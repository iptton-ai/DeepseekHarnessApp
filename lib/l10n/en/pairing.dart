import 'package:singleman/l10n/sections/pairing.dart';

// 抽取批次填充:pairing 命名空间 en 实现(术语对齐 dsh web 客户端词表)。
class PairingEn implements PairingL10n {
  const PairingEn();

  @override
  String get title => 'Pairing';

  @override
  String get heroSemantics =>
      'Illustration of a phone securely connecting to a computer';

  @override
  String get chooseMethodHint =>
      'Connect to a computer running DSH — pick either method';

  @override
  String get scanPairRecommended => 'Scan QR to pair (recommended)';

  @override
  String get pasteInviteRecommended => 'Paste invite to pair (recommended)';

  @override
  String get scanInviteHint =>
      'Scan the QR code in the Mac "Mobile Access" window — the gateway address '
      'comes with the code; the address entered below is not used';

  @override
  String get pasteInviteHint =>
      'Paste the invite link copied from the Mac "Mobile Access" window — the '
      'gateway address comes with the invite; the address entered below is not used';

  @override
  String get orManualPairing => 'Or pair manually';

  @override
  String detectedInviteHint(String target) => 'Invite detected · $target';

  @override
  String get detectedInviteAction => 'Connect';

  @override
  String get gatewayLabel => 'Gateway address (manual pairing)';

  @override
  String get gatewayHelper =>
      'Enter the gateway address → generate a pairing code → type it into the Mac '
      '"Mobile Access" window; a bare 10-digit code also pairs against this address';

  @override
  String deviceNameLabel(String name) => 'This device · $name';

  @override
  String get localDeviceName => 'This device';

  @override
  String get namePlaceholder => '…';

  @override
  String invalidInvite(String origin) =>
      '$origin does not contain a valid pairing invite'
      '(scan the QR code from dsh web "Mobile Access"; or scan with the system '
      'camera, tap "Copy" on the landing page, then paste here)';

  @override
  String get scanOrigin => 'Scanned content';

  @override
  String get clipboardOrigin => 'Clipboard content';

  @override
  String get directConnectTitle => "Direct";

  @override
  String directConnectHint(String label) =>
      'Direct to $label (same LAN / Tailscale, no relay gateway)';

  @override
  String get directConnectAction => "Direct connect";

  @override
  String directConnectFailed(String detail) => 'Direct connect failed: $detail';

  @override
  String get badAddressFormat =>
      'Invalid address format — only http:// or https:// is supported';

  @override
  String pairStartFailed(String detail) => 'Failed to start pairing: $detail';

  @override
  String pollFailed(String message) => 'Polling failed: $message';

  @override
  String get codeAlreadyUsed =>
      'This pairing code has already been used. Please start again';

  @override
  String tokenExpiredNotice(String date) =>
      'Your pairing token expired on $date. Please pair again by scanning the QR code';

  @override
  String get tokenRejectedNotice =>
      'This pairing is no longer valid (its token was rejected by the gateway). Please pair again';

  @override
  String get codeExpired => 'This pairing code has expired. Please start again';

  @override
  String confirmFailed(String detail) => 'Failed to confirm pairing: $detail';

  @override
  String selfCode(String code) => 'Your code $code';

  @override
  String get waitingNoInvite =>
      'Type this code into dsh web "Mobile Access" on your Mac (or terminal pair.sh):';

  @override
  String waitingWithInvite(String label, String authority) =>
      'Scan invite from $label is ready (gateway $authority); '
      'the Mac will accept automatically:';

  @override
  String get codeValidDuration => 'Valid for 10 minutes';

  @override
  String get waitingForHost => 'Waiting for the computer to accept…';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get pickMatchingHostCode =>
      'Pick the host code that matches the one shown in your Mac terminal';

  @override
  String anchoredHostCode(String formatted) =>
      'The Mac you are connecting to should show host code $formatted';

  @override
  String inviteOfferHint(String label) =>
      'From $label — the green card is the Mac you scanned';

  @override
  String get verifyMatchGuidance =>
      'Codes match what your target Mac displays → tap the ✓ icon on that card to confirm';

  @override
  String get verifyMismatchWarning =>
      'An unmatched code appeared → possibly a malicious connection: your gateway '
      'server may be compromised. Do not select it';

  @override
  String get scanMatchedBadge => 'Scan match';

  @override
  String offerSubtitle(String hostLabel, int port) =>
      '$hostLabel · Tunnel $port';

  @override
  String get defaultHostName => 'Mac';

  @override
  String get confirming => 'Confirming pairing…';

  @override
  String get switchPairedHost => 'Switch to a paired host';

  @override
  String get tapToSwitchHost => 'Tap to switch to this host';

  @override
  String get generatePairingCode => 'Generate pairing code';

  @override
  String get qrScanTitle => 'Scan to Pair';

  @override
  String get aimAtQrHint =>
      'Aim at the QR code in dsh web "Mobile Access" on your Mac';

  @override
  String get torchOffTooltip => 'Turn torch off';

  @override
  String get torchOnTooltip => 'Turn torch on';

  @override
  String get pasteFromClipboard => 'Paste from clipboard';

  @override
  String get cameraDeniedMessage =>
      'Camera permission was denied.\nAllow DshAPP camera access in system settings and retry, '
      'or scan with the system camera, tap "Copy" on the landing page, then paste here.';

  @override
  String cameraUnavailable(String code) =>
      'Camera unavailable ($code).\nYou can retry, or paste the invite from the clipboard.';

  @override
  String get retryAction => 'Retry';

  @override
  String get communityDisclaimer =>
      'This app is a community build with no direct affiliation to the official DeepSeek '
      'Harness project; it exists to make mobile access to DeepSeek Harness on hosts '
      'convenient from HarmonyOS devices.';

  @override
  List<String> get summaryPoints => const <String>[
    'A developer terminal-control tool for DeepSeek Harness (dsh), built for programmers',
    'Collects no data — no accounts, no ads, no analytics, no tracking',
    'Provides no backend or LLM services; services come from the host you connect to',
    'Network connections start only after you tap "Agree"; targets are fully configured by you',
  ];

  @override
  List<PolicySection> get policySections => const <PolicySection>[
    PolicySection('1. How we collect and use information', <String>[
      'DshAPP collects no personal information: no account system, no device identifiers, '
          'no analytics/ad/tracking SDKs, no crash reporting.',
      'Your session content travels only between your device and the host you configure '
          'yourself; we are not involved and cannot see it.',
    ]),
    PolicySection('2. How services are provided', <String>[
      'This app is a terminal-control tool for the programming tool DeepSeek Harness (dsh); '
          'it provides no backend or LLM services itself.',
      'All services come from the backend you (the developer) connect to and from DeepSeek Harness.',
    ]),
    PolicySection('3. Local data and storage', <String>[
      'The app stores only on this device: pairing credentials (device token), device name, '
          'and interface preferences; uninstalling removes everything.',
      'The device name is sent only to your own gateway during pairing/connection, for the '
          '"paired devices" list on the host side.',
    ]),
    PolicySection('4. System permissions', <String>[
      'Network permission: connects to the hosts and gateway you configure, carrying sessions '
          'and control commands.',
      'Camera permission (mobile Android/iOS/OHOS): only for scanning pairing QR codes; '
          'no photos, no video. Denying it does not affect other features — manual entry or '
          'clipboard pairing remain available. The desktop version never requests camera access.',
    ]),
    PolicySection('5. Your rights', <String>[
      'You may revoke permissions anytime in system settings; uninstalling deletes all local '
          'data; if you disagree with this policy, you may exit the app at any time.',
    ]),
    PolicySection('6. Policy updates and contacting us', <String>[
      'When this policy materially changes, we will ask for your consent again inside the app.',
      'For questions or to exercise your data rights, contact: iptton@gmail.com',
    ]),
  ];

  @override
  String get declinedDialogTitle => 'Decline and exit?';

  @override
  String get declinedDialogBody =>
      'DshAPP cannot be used without accepting the Privacy Policy. '
      'If you have concerns about specific terms, tap "Reconsider", or reach us by email.';

  @override
  String get declineReconsider => 'Reconsider';

  @override
  String get declineAndExit => 'Decline and exit';

  @override
  String fullPolicyLine(String url) => 'Full privacy policy: $url';

  @override
  String get declineAction => 'Decline';

  @override
  String get agreeAndContinue => 'Agree and continue';

  @override
  String get welcomeTitle => 'Welcome to DshAPP';

  @override
  String get welcomeSubtitle =>
      'Please read and accept the Privacy Policy before using the app';
}
