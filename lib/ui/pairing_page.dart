// 配对页(M6.1 主鉴权入口 + M6.2 扫码邀请):亮码等待 → offers 列表 →
// 人工比对主机码点选。扫码模式下主机码已被二维码锚定,匹配项自动高亮,
// 不匹配项需长按(防误触);被攻击者塞入假 offer 时肉眼可辨。
//
// 360dp 友好:大字亮码、卡片式 offer(≥56dp 触控区)、错误内联。
// 纪律:poll 用 Timer.periodic(2s),dispose 必须取消;409 由客户端自动换码。
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:singleman/connection/credentials.dart';
import 'package:singleman/connection/device_identity.dart';
import 'package:singleman/connection/pairing.dart';
import 'package:singleman/connection/remote_auth.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/ui/device_name_dialog.dart';
import 'package:singleman/ui/qr_scan_page.dart';

typedef PairingDone = Future<void> Function(RemoteLoginSuccess success);

class PairingPage extends StatefulWidget {
  const PairingPage({
    super.key,
    required this.pairing,
    required this.onDone,
    this.initialUrl = kDefaultGatewayBase,
    this.popOnDone = true,
    this.otherHosts = const [],
    this.onSwitchHost,
    this.deviceName,
    this.onSetDeviceName,
    this.auth,
  });

  final RemotePairing pairing;

  /// 密码登录器(可选;注入即渲染「密码登录」区 —— 复用 RemoteAuthClient
  /// 的双角色)。未注入的旧形态不渲染,配对仍是唯一通道。

  final PairingDone onDone;
  final String initialUrl;

  /// 作为路由页时 true(pop 返回);作为门卫壳(MateriialApp.home)时 false。
  final bool popOnDone;

  /// 已配对的其他主机(令牌失效被门卫挡住时,可一键切换而不必重配)。
  final List<StoredCredentials> otherHosts;
  final Future<void> Function(String hostId)? onSwitchHost;

  /// 本机设备名(上报给网关的 `device`;首屏可改名)。
  /// null = 未注入(旧测试形态),回退 `dshapp-{platform}` 字面量。
  final ValueListenable<String?>? deviceName;
  final Future<bool> Function(String)? onSetDeviceName;

  /// 密码登录器;null = 不渲染密码区(见上)。
  final RemoteAuthenticator? auth;

  @override
  State<PairingPage> createState() => _PairingPageState();
}

enum _Stage { url, waiting, offers, confirming, done }

class _PairingPageState extends State<PairingPage> {
  late final TextEditingController _url;
  late final TextEditingController _password;
  _Stage _stage = _Stage.url;
  bool _busy = false;

  /// 当前忙碌动作('pair'=生成配对码 / 'login'=密码登录 / null)——
  /// 两个提交按钮各自只在自己忙碌时显示 spinner。
  String? _busyWhere;
  String? _error;
  PairingSession? _session;
  List<PairOfferView> _offers = const [];
  Timer? _pollTimer;

  /// 每次建立/取消/失效配对会话都会推进。异步回包只有 epoch 与 session
  /// 身份都仍匹配时才可落 UI，避免旧请求复活已取消的页面。
  int _sessionEpoch = 0;

  /// 同一会话只允许一个 poll 在途；旧会话的请求可以与新会话并存，
  /// 但会被 [_sessionEpoch] 丢弃，不会阻塞新会话首轮查询。
  final Set<int> _pollEpochsInFlight = <int>{};
  int _consecutivePollFailures = 0;
  bool _pollErrorVisible = false;

  /// 扫码邀请锚定的主机码(offers 里匹配项高亮;非匹配项需长按)。
  String? _anchoredHostCode;
  String _inviteLabel = '';

  /// 当前配对邀请携带的端到端加密 PSK(扫码才有;裸码/手输为空)。
  String? _invitePsk;

  @override
  void initState() {
    super.initState();
    _url = TextEditingController(text: widget.initialUrl);
    _password = TextEditingController();
  }

  @override
  void dispose() {
    _sessionEpoch += 1;
    _pollTimer?.cancel();
    _url.dispose();
    _password.dispose();
    super.dispose();
  }

  /// 判定是否有可用的扫码包支持。
  /// Android/iOS 使用 pub.dev 版本；OHOS 使用 CPF-Flutter fork (见 pubspec.yaml override)。
  /// 桌面端无相机硬件，走剪贴板兜底。
  static bool _hasQrScannerSupport() =>
      Platform.isAndroid ||
      Platform.isIOS ||
      Platform.operatingSystem == 'ohos';

  static bool _isSupportedGatewayUri(Uri? uri) {
    if (uri == null || uri.host.isEmpty) return false;
    final scheme = uri.scheme.toLowerCase();
    return scheme == 'http' || scheme == 'https';
  }

  /// 二维码按钮:Android/iOS 呼起相机扫 dsh web 的二维码;
  /// OHOS/桌面形态退回剪贴板粘贴(落地页「复制」产物或裸码)。
  Future<void> _scanOrPaste() async {
    if (_hasQrScannerSupport()) {
      final raw = await Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          fullscreenDialog: true,
          builder: (_) => const QrScanPage(),
        ),
      );
      if (raw == null || raw.isEmpty) return;
      await _applyInviteText(raw, origin: tr.pairing.scanOrigin);
    } else {
      final data = await Clipboard.getData('text/plain');
      await _applyInviteText(data?.text ?? '');
    }
  }

  /// 应用邀请文本(扫码结果或剪贴板):合法邀请直接以邀请码发起。
  Future<void> _applyInviteText(String text, {String? origin}) async {
    final invite = parsePairInvite(text, fallbackBase: _fallbackBase());
    if (invite == null) {
      setState(() {
        _busyWhere = null;
        _pollErrorVisible = false;
        _error = tr.pairing.invalidInvite(
          origin ?? tr.pairing.clipboardOrigin,
        );
      });
      return;
    }
    _url.text = invite.baseUri.toString();
    await _start(
      code: invite.code,
      anchor: invite.hostCode,
      label: invite.label,
      psk: invite.psk,
    );
  }

  Uri? _fallbackBase() {
    final parsed = Uri.tryParse(_url.text.trim());
    return _isSupportedGatewayUri(parsed) ? parsed : null;
  }

  /// 上报给网关的设备名:注入的 store 优先(未装载/空回退旧字面量)。
  String _deviceLabel() => deviceLabelOr(
    widget.deviceName,
    'dshapp-${Theme.of(context).platform.name}',
  );

  Future<void> _start({String? code, String? anchor, String? label, String? psk}) async {
    if (_busy) return;
    final parsed = Uri.tryParse(_url.text.trim());
    if (!_isSupportedGatewayUri(parsed)) {
      setState(() {
        _busyWhere = null;
        _pollErrorVisible = false;
        _error = tr.pairing.badAddressFormat;
      });
      return;
    }
    setState(() {
      _busy = true;
      _busyWhere = 'pair';
      _error = null;
      _anchoredHostCode = anchor;
    });
    try {
      final session = await widget.pairing.pairStart(
        parsed!,
        device: _deviceLabel(),
        code: code,
      );
      if (!mounted) return;
      _sessionEpoch += 1;
      setState(() {
        _session = session;
        _stage = _Stage.waiting;
        _busy = false;
        _busyWhere = null;
        _offers = const [];
        _consecutivePollFailures = 0;
        _pollErrorVisible = false;
        _inviteLabel = label != null && label.isNotEmpty ? label : '';
        _invitePsk = psk;
      });
      _startPolling();
    } on PairingFailure catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyWhere = null;
          _pollErrorVisible = false;
          _error = e.message;
        });
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyWhere = null;
          _pollErrorVisible = false;
          _error = tr.pairing.pairStartFailed('$e');
        });
      }
    }
  }

  /// 密码登录(兜底通道):复用手填网关地址,成功即与配对同路 onDone。
  /// 403(网关未开启)在 RemoteAuthClient 已折叠为友好文案,直接内联展示。
  Future<void> _login() async {
    final auth = widget.auth;
    if (auth == null || _busy) return;
    final parsed = Uri.tryParse(_url.text.trim());
    if (!_isSupportedGatewayUri(parsed)) {
      setState(() {
        _busyWhere = null;
        _pollErrorVisible = false;
        _error = tr.pairing.badAddressFormat;
      });
      return;
    }
    if (_password.text.isEmpty) {
      setState(() => _error = tr.pairing.enterPassword);
      return;
    }
    setState(() {
      _busy = true;
      _busyWhere = 'login';
      _error = null;
    });
    try {
      final success = await auth.login(
        parsed!,
        _password.text,
        device: _deviceLabel(),
      );
      await widget.onDone(success);
      if (mounted) {
        setState(() {
          _stage = _Stage.done;
          _busy = false;
          _busyWhere = null;
        });
        if (widget.popOnDone) Navigator.of(context).pop(true);
      }
    } on RemoteLoginFailure catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyWhere = null;
          _error = e.message;
        });
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyWhere = null;
          _error = tr.pairing.loginFailed('$e');
        });
      }
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) => _poll());
    _poll();
  }

  bool _isCurrentSession(PairingSession session, int epoch) =>
      mounted && epoch == _sessionEpoch && identical(session, _session);

  bool _canApplyPoll(PairingSession session, int epoch) =>
      _isCurrentSession(session, epoch) &&
      (_stage == _Stage.waiting || _stage == _Stage.offers);

  void _invalidateSession() {
    _sessionEpoch += 1;
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  void _resetPollFailures() {
    _consecutivePollFailures = 0;
    if (_pollErrorVisible) {
      _error = null;
      _pollErrorVisible = false;
    }
  }

  void _recordPollFailure(PairingSession session, int epoch, String message) {
    if (!_canApplyPoll(session, epoch)) return;
    _consecutivePollFailures += 1;
    if (_consecutivePollFailures > 3) {
      setState(() {
        _pollErrorVisible = true;
        _error = tr.pairing.pollFailed(message);
      });
    }
  }

  Future<void> _poll() async {
    final session = _session;
    final epoch = _sessionEpoch;
    if (session == null || !_canApplyPoll(session, epoch)) {
      return;
    }
    if (!_pollEpochsInFlight.add(epoch)) return;
    try {
      final result = await widget.pairing.pairPoll(session);
      if (!_canApplyPoll(session, epoch)) return;
      switch (result.status) {
        case PairPollStatus.waiting:
          setState(() {
            _resetPollFailures();
            _stage = _Stage.waiting;
            _offers = const [];
          });
        case PairPollStatus.offers:
          setState(() {
            _resetPollFailures();
            _stage = _Stage.offers;
            // 数量相同也可能是 offer 被另一台主机替换，必须刷新内容。
            _offers = result.offers;
          });
        case PairPollStatus.confirmed:
          // 令牌只经 confirm 发放;这里的 confirmed 是状态残留,提示重试。
          _invalidateSession();
          setState(() {
            _resetPollFailures();
            _stage = _Stage.url;
            _session = null;
            _offers = const [];
            _busy = false;
            _busyWhere = null;
            _anchoredHostCode = null;
            _inviteLabel = '';
            _error = tr.pairing.codeAlreadyUsed;
          });
        case PairPollStatus.expired:
          _invalidateSession();
          setState(() {
            _resetPollFailures();
            _stage = _Stage.url;
            _session = null;
            _offers = const [];
            _busy = false;
            _busyWhere = null;
            _anchoredHostCode = null;
            _inviteLabel = '';
            _error = tr.pairing.codeExpired;
          });
      }
    } on PairingFailure catch (e) {
      // 单次轮询失败不打断流程(网络抖动);只在持续失败时报错。
      _recordPollFailure(session, epoch, e.message);
    } on Object catch (e) {
      // 非协议错误(SocketException 等)同样只计数提示,不让轮询死掉。
      _recordPollFailure(session, epoch, '$e');
    } finally {
      _pollEpochsInFlight.remove(epoch);
    }
  }

  Future<void> _confirm(PairOfferView offer) async {
    final session = _session;
    final epoch = _sessionEpoch;
    if (session == null || _stage != _Stage.offers) return;
    setState(() {
      _stage = _Stage.confirming;
      _consecutivePollFailures = 0;
      _pollErrorVisible = false;
      _error = null;
    });
    try {
      final success = await widget.pairing.pairConfirm(session, offer);
      if (!_isCurrentSession(session, epoch) || _stage != _Stage.confirming) {
        return;
      }
      _pollTimer?.cancel();
      _pollTimer = null;
      // 扫码邀请携带的 PSK 随成功入簿(端到端加密能力凭证,带外所得)。
      await widget.onDone(_invitePsk == null ? success : success.withPsk(_invitePsk));
      if (!mounted) return;
      if (_isCurrentSession(session, epoch) && _stage == _Stage.confirming) {
        setState(() => _stage = _Stage.done);
        if (widget.popOnDone) Navigator.of(context).pop(true);
      }
    } on PairingFailure catch (e) {
      if (_isCurrentSession(session, epoch) && _stage == _Stage.confirming) {
        setState(() {
          _stage = _Stage.offers;
          _error = e.message;
        });
        if (_pollTimer == null || !_pollTimer!.isActive) _startPolling();
      }
    } on Object catch (e) {
      if (_isCurrentSession(session, epoch) && _stage == _Stage.confirming) {
        setState(() {
          _stage = _Stage.offers;
          _error = tr.pairing.confirmFailed('$e');
        });
        if (_pollTimer == null || !_pollTimer!.isActive) _startPolling();
      }
    }
  }

  void _cancelPairing() {
    _invalidateSession();
    setState(() {
      _stage = _Stage.url;
      _session = null;
      _offers = const [];
      _busy = false;
      _busyWhere = null;
      _error = null;
      _consecutivePollFailures = 0;
      _pollErrorVisible = false;
      _anchoredHostCode = null;
      _inviteLabel = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr.pairing.title)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: switch (_stage) {
                _Stage.url => _buildUrlStep(scheme),
                _Stage.waiting => _buildWaitingStep(scheme),
                _Stage.offers => _buildOffersStep(scheme),
                _Stage.confirming => _buildConfirming(scheme),
                _Stage.done => const Center(child: CircularProgressIndicator()),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUrlStep(ColorScheme scheme) {
    final hasScanner = _hasQrScannerSupport();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: tr.pairing.heroSemantics,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 148,
              child: Image.asset(
                'assets/pairing_connection_hero.png',
                width: double.infinity,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (context, error, stackTrace) => ColoredBox(
                  color: scheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.phonelink_ring_outlined,
                    size: 52,
                    color: scheme.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          tr.pairing.chooseMethodHint,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 20),
        // 方式一(推荐):扫码/粘贴邀请。二维码/邀请自带网关地址,发起时
        // 会覆盖手填地址(防「手机等 A 网关、Mac 去 B 网关应约」的错位),
        // 故与手动输入分区展示,避免「扫了码却以为在用手填地址」的误解。
        OutlinedButton.icon(
          onPressed: _busy ? null : _scanOrPaste,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          icon: Icon(hasScanner ? Icons.qr_code_scanner : Icons.content_paste),
          label: Text(
            hasScanner
                ? tr.pairing.scanPairRecommended
                : tr.pairing.pasteInviteRecommended,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            hasScanner
                ? tr.pairing.scanInviteHint
                : tr.pairing.pasteInviteHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 20),
        Text(tr.pairing.orManualPairing, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        TextField(
          controller: _url,
          enabled: !_busy,
          autocorrect: false,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: tr.pairing.gatewayLabel,
            hintText: 'https://dsh.example.com',
            helperText: tr.pairing.gatewayHelper,
            helperMaxLines: 2,
          ),
        ),
        const SizedBox(height: 18),
        // 本机名称:配对成功后会出现在宿主「已配对设备」表里;首次配对前
        // 就能改(store 未注入的旧形态不渲染)。
        if (widget.deviceName != null && widget.onSetDeviceName != null)
          ValueListenableBuilder<String?>(
            valueListenable: widget.deviceName!,
            builder: (context, name, _) => Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _busy
                    ? null
                    : () => showDeviceNameDialog(
                        context,
                        current: displayDeviceName(
                          name,
                          tr.pairing.localDeviceName,
                        ),
                        onSet: widget.onSetDeviceName!,
                      ),
                icon: const Icon(Icons.smartphone, size: 16),
                label: Text(
                  tr.pairing.deviceNameLabel(
                    displayDeviceName(name, tr.pairing.namePlaceholder),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _error!,
              style: TextStyle(color: scheme.error, fontSize: 13),
            ),
          ),
        FilledButton(
          onPressed: _busy ? null : _start,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: _busyWhere == 'pair'
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(tr.pairing.generatePairingCode),
        ),
        // 密码登录区(兜底通道):注入 auth 才渲染;与手填网关地址共用一个
        // 输入框 —— 地址在上,密码在下,提交走 /auth/login。
        if (widget.auth != null) ...[
          const SizedBox(height: 24),
          Text(tr.pairing.orPasswordLogin, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          TextField(
            controller: _password,
            enabled: !_busy,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            onSubmitted: _busy ? null : (_) => _login(),
            decoration: InputDecoration(
              labelText: tr.pairing.passwordLabel,
              helperText: tr.pairing.passwordHelper,
              helperMaxLines: 2,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _busy ? null : _login,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: _busyWhere == 'login'
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(tr.pairing.passwordLoginFallback),
          ),
        ],
        if (widget.otherHosts.isNotEmpty && widget.onSwitchHost != null) ...[
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              tr.pairing.switchPairedHost,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          for (final h in widget.otherHosts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lan_outlined, size: 20),
              title: Text(
                h.hostLabel.isEmpty ? h.baseUri.authority : h.hostLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                h.hostLabel.isEmpty ? tr.pairing.tapToSwitchHost : h.baseUri.authority,
                style: const TextStyle(fontSize: 11),
              ),
              trailing: const Icon(Icons.swap_horiz, size: 18),
              onTap: () => widget.onSwitchHost!(h.id),
            ),
        ],
      ],
    );
  }

  Widget _buildWaitingStep(ColorScheme scheme) {
    final session = _session!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _inviteLabel.isEmpty
              ? tr.pairing.waitingNoInvite
              : tr.pairing.waitingWithInvite(
                  _inviteLabel,
                  session.baseUri.authority,
                ),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                session.displayCode,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 6),
              Text(tr.pairing.codeValidDuration, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text(tr.pairing.waitingForHost, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.error, fontSize: 13),
            ),
          ),
        const SizedBox(height: 14),
        TextButton(
          onPressed: _cancelPairing,
          child: Text(tr.pairing.cancelAction, style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildOffersStep(ColorScheme scheme) {
    final session = _session!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr.pairing.selfCode(session.displayCode),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Text(
          _anchoredHostCode == null
              ? tr.pairing.pickMatchingHostCode
              : tr.pairing.anchoredHostCode(_fmtHost(_anchoredHostCode!)),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        if (_inviteLabel.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            tr.pairing.inviteOfferHint(_inviteLabel),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 10),
        _buildVerifyGuidance(scheme),
        const SizedBox(height: 12),
        for (final offer in _offers) _buildOfferCard(scheme, offer),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _error!,
              style: TextStyle(color: scheme.error, fontSize: 13),
            ),
          ),
      ],
    );
  }

  /// 双向亮码核对指引(ADR-0007 防抢注):明确告知「一致才确认」,
  /// 以及出现陌生主机码意味着什么 —— 网关被攻破时攻击者可塞入假 offer。
  Widget _buildVerifyGuidance(ColorScheme scheme) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle, size: 16, color: scheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  tr.pairing.verifyMatchGuidance,
                  style: style,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber_rounded, size: 16, color: scheme.error),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  tr.pairing.verifyMismatchWarning,
                  style: style?.copyWith(color: scheme.error),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _fmtHost(String code) =>
      code.length == 6 ? '${code.substring(0, 3)}-${code.substring(3)}' : code;

  /// 锚定模式:匹配 offer 绿框高亮、点按即选;不匹配项降灰、须长按。
  /// 非锚定模式(手输流程):全部常规点选,肉眼比对。
  Widget _buildOfferCard(ColorScheme scheme, PairOfferView offer) {
    final anchored = _anchoredHostCode != null;
    final matched = anchored && offer.hostCode == _anchoredHostCode;
    final disabled = anchored && !matched;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: matched ? scheme.primaryContainer : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: disabled ? null : () => _confirm(offer),
        onLongPress: disabled ? () => _confirm(offer) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          offer.displayHostCode,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                            color: disabled ? scheme.outline : null,
                          ),
                        ),
                        if (matched) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              tr.pairing.scanMatchedBadge,
                              style: TextStyle(
                                fontSize: 11,
                                color: scheme.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tr.pairing.offerSubtitle(
                        offer.hostLabel.isEmpty
                            ? tr.pairing.defaultHostName
                            : offer.hostLabel,
                        offer.upstreamPort,
                      ),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: disabled ? scheme.outline : null,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                matched ? Icons.verified : Icons.check_circle_outline,
                color: disabled ? scheme.outlineVariant : scheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfirming(ColorScheme scheme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(tr.pairing.confirming, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
