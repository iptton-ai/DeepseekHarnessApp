// OHOS 首启隐私政策门(华为应用市场合规):用户点「同意并继续」前,
// 应用不初始化任何网络连接 —— main() 在 boot()(连接启动)之前先过本门。
// 形态:全屏页 + 不可返回(PopScope 拦截);「不同意」走二次确认 → 退出。
// 页面只响应「同意/不同意」两个按钮:非按钮区域零手势;确认弹窗不可
// barrier 关、不可返回关;按钮在挂载初期短窗内不响应(见 privacyGateArmDelay)。
// 政策文本与线上政策页同源(真实地址经 --dart-define 注入,见 privacy_consent.dart);
// 实质变更时升 kPrivacyPolicyVersion(已同意旧版用户重新过门)。
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:singleman/connection/privacy_consent.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/ui/app_theme.dart';

/// 拉起隐私门壳(独立 MaterialApp),返回用户决定:true=已同意并持久化,
/// false=拒绝(main 负责退出进程)。
Future<bool> runPrivacyConsentGate({required PrivacyConsentStore store}) {
  final decided = Completer<bool>();
  void settle(bool value) {
    if (!decided.isCompleted) decided.complete(value);
  }

  runApp(
    _PrivacyGateApp(
      onAgree: () async {
        await store.agree();
        settle(true);
      },
      onExit: () => settle(false),
    ),
  );
  return decided.future;
}

class _PrivacyGateApp extends StatelessWidget {
  const _PrivacyGateApp({required this.onAgree, required this.onExit});

  final Future<void> Function() onAgree;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    // 跟随系统亮/暗(与主 app 同一套主题定义,见 app_theme.dart)。
    return MaterialApp(
      title: 'DshAPP',
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: PrivacyConsentPage(onAgree: onAgree, onExit: onExit),
    );
  }
}

/// 隐私同意页:摘要卡 + 全量政策正文 + 同意/不同意。
class PrivacyConsentPage extends StatefulWidget {
  const PrivacyConsentPage({super.key, required this.onAgree, this.onExit});

  final Future<void> Function() onAgree;
  final VoidCallback? onExit;

  @override
  State<PrivacyConsentPage> createState() => _PrivacyConsentPageState();
}

/// 按钮武装延迟:门挂载后该窗口内两个按钮不响应任何按压。
/// OHOS 真机实锤(2026-08-19):启动期(引擎暖机白屏 → 门首帧)的触碰
/// 可能被引擎在页面挂载后补投/错位投递 —— 用户「没点同意、点了别的
/// 位置」却直接进了配置页。人不可能在 500ms 内读完政策并做出决定,
/// 启动期误触一律吞掉;滚动阅读不受影响(只闸按钮动作,不闸手势)。
@visibleForTesting
const Duration privacyGateArmDelay = Duration(milliseconds: 500);

class _PrivacyConsentPageState extends State<PrivacyConsentPage> {
  bool _armed = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(privacyGateArmDelay, () {
      if (mounted) setState(() => _armed = true);
    });
  }

  Future<void> _agree() async {
    if (!_armed) return;
    await widget.onAgree();
  }

  Future<void> _confirmDecline() async {
    if (!_armed) return;
    final go = await showDialog<bool>(
      context: context,
      // 合规弹窗只认「再想想/不同意并退出」两个按钮:barrier 点击与
      // 系统返回都不得关闭(真机上 barrier 点击正是误触来源)。
      // PopScope 只拦 maybePop(系统返回);两个按钮走显式 pop,
      // 不经 popDisposition,不受影响。
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(tr.pairing.declinedDialogTitle),
          content: Text(tr.pairing.declinedDialogBody),
          actions: <Widget>[
            TextButton(
              key: const ValueKey('privacy-exit-cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(tr.pairing.declineReconsider),
            ),
            FilledButton(
              key: const ValueKey('privacy-exit-confirm'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(tr.pairing.declineAndExit),
            ),
          ],
        ),
      ),
    );
    if (go == true) widget.onExit?.call();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      // 合规门不允许系统返回绕过。
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final body = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _buildHeader(scheme),
                          const SizedBox(height: 20),
                          _buildSummaryCard(scheme),
                          const SizedBox(height: 12),
                          _buildCommunityNotice(scheme),
                          const SizedBox(height: 20),
                          for (final section in tr.pairing.policySections) ...<Widget>[
                            Semantics(
                              header: true,
                              child: Text(
                                section.heading,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (final p in section.paragraphs) ...<Widget>[
                              Text(
                                p,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.55,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 6),
                            ],
                            const SizedBox(height: 10),
                          ],
                          const SizedBox(height: 4),
                          Text(
                            tr.pairing.fullPolicyLine(kPrivacyPolicyUrl),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 18),
                    // OverflowBarAlignment 只有 start/end/center(无 stretch),
                    // 这里手动复刻「放得下就左右分布、放不下竖排拉满宽」:
                    // 阈值随系统字号缩放,大字号下提前切竖排避免 Row 溢出。
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final double minRowWidth =
                            280 * MediaQuery.textScalerOf(context).scale(14) / 14;
                        final List<Widget> buttons = <Widget>[
                          TextButton(
                            key: const ValueKey('privacy-decline'),
                            onPressed: _confirmDecline,
                            child: Text(tr.pairing.declineAction),
                          ),
                          FilledButton(
                            key: const ValueKey('privacy-agree'),
                            onPressed: _agree,
                            child: Text(tr.pairing.agreeAndContinue),
                          ),
                        ];
                        if (constraints.maxWidth < minRowWidth) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              buttons[0],
                              const SizedBox(height: 8),
                              buttons[1],
                            ],
                          );
                        }
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: buttons,
                        );
                      },
                    ),
                  ),
                ],
              );
              // 宽屏(平板横放/桌面)限宽居中,保持可读行宽。
              return constraints.maxWidth > 640
                  ? Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: body,
                      ),
                    )
                  : body;
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCommunityNotice(ColorScheme scheme) {
    return Container(
      key: const ValueKey('privacy-community-notice'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          scheme.onSurfaceVariant.withValues(alpha: .05),
          scheme.surface,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.onSurfaceVariant.withValues(alpha: .22),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 1.5),
            child: Icon(
              Icons.info_outline,
              size: 15,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tr.pairing.communityDisclaimer,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/singleman_icon_master.png',
                width: 44,
                height: 44,
                filterQuality: FilterQuality.high,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    tr.pairing.welcomeTitle,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.4,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr.pairing.welcomeSubtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(ColorScheme scheme) {
    return Container(
      key: const ValueKey('privacy-summary'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          scheme.primary.withValues(alpha: .06),
          scheme.surface,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.primary.withValues(alpha: .25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < tr.pairing.summaryPoints.length; i++) ...<Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 4.5),
                  child: Icon(
                    Icons.check_circle,
                    size: 16,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr.pairing.summaryPoints[i],
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            if (i < tr.pairing.summaryPoints.length - 1)
              const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// 供 main 在用户拒绝时调用:优雅退场,失败兜底杀进程。
Future<void> exitAfterPrivacyDecline() async {
  try {
    await SystemNavigator.pop();
  } on Object {
    // 平台通道不可用时直接退出。
  }
  exit(0);
}
