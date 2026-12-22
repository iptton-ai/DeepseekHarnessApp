// WelcomeOnboarding — W3-C 首用三步引导(底部 sheet 流)。
//
// 弹出策略(2026-09-10 按需求简化):设备本地标记,首次弹出一次、
// 此后永不再弹。此前挂在宿主 settings 命名空间 "ui-onboarding" 的
// welcomeNoticeVersion 上,每代连接(连上/重连/切主机)都重查宿主——
// 连接未就绪或读失败时降级为「默认弹出」、完成写失败只落会话内兜底、
// 切主机后宿主侧偏好回落,多条路径都会反复弹,故弃用宿主侧状态。
//
// 形态与移动硬性:
// - 底部 sheet(showModalBottomSheet);窄屏(<600dp)步骤内容全屏化
//   (高度 ≈92% 屏),宽屏限高 420 居中内容
// - 步骤间进度点;上一步/下一步(末步「完成」即关闭)——按钮路径零 await,
//   任意关闭路径(完成/背板/系统返回)都算「已弹过」,标记在 sheet
//   关闭后统一收口落盘
import 'dart:async' show unawaited;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'package:singleman/l10n/tr.dart';

/// 引导已弹出标记的设备本地存取薄接口(测试可注入)。
abstract class OnboardingShownStore {
  /// 是否已弹出过(读不到视为未弹过)。
  Future<bool> hasShown();

  /// 落「已弹出」标记(尽力而为;失败由控制器会话内兜底)。
  Future<void> markShown();
}

/// 文件实现:`~/.singleman/onboarding-shown.txt` 存在即已弹过
/// (HOME 优先、path_provider 兜底,同 DeviceNameStore 布局;测试用 overridePath)。
class LocalOnboardingShownStore implements OnboardingShownStore {
  LocalOnboardingShownStore({String? overridePath})
    : _overridePath = overridePath;

  final String? _overridePath;
  File? _resolved;

  Future<File> _file() async {
    final resolved = _resolved;
    if (resolved != null) return resolved;

    final overridePath = _overridePath;
    if (overridePath != null) {
      final file = File(overridePath);
      _resolved = file;
      return file;
    }

    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      final directory = Directory('$home/.singleman');
      await directory.create(recursive: true);
      final file = File('${directory.path}/onboarding-shown.txt');
      _resolved = file;
      return file;
    }

    File file;
    try {
      final support = await getApplicationSupportDirectory();
      await support.create(recursive: true);
      file = File('${support.path}/onboarding-shown.txt');
    } on Object {
      file = File('onboarding-shown.txt');
    }
    _resolved = file;
    return file;
  }

  @override
  Future<bool> hasShown() async {
    try {
      return await (await _file()).exists();
    } on Object {
      return false; // 读失败 → 视为未弹过(降级:多弹一次无害)。
    }
  }

  @override
  Future<void> markShown() async {
    try {
      await (await _file()).writeAsString('shown');
    } on Object {
      // 持久化失败不阻断;控制器会话内兜底。
    }
  }
}

/// 首用引导控制器:持有会话内「已弹过」标记 + 设备本地存取。
/// 集成方在 app 启动处构造一个,调 [maybeShowWelcomeOnboarding] 弹出。
class WelcomeOnboardingController {
  WelcomeOnboardingController(this.store);

  final OnboardingShownStore store;
  bool _localShown = false;

  /// 会话内已弹过(标记落盘失败兜底,本会话不再出现)。
  bool get isDismissed => _localShown;

  /// 是否应弹出:会话内已弹过 → false;本地标记已存在 → false。
  Future<bool> shouldShow() async {
    if (_localShown) return false;
    try {
      return !await store.hasShown();
    } on Object {
      return true; // 读失败 → 降级:视为未弹过。
    }
  }

  /// 落「已弹出」标记;写失败 → 本地标记兜底(本会话不重现)。
  Future<void> dismiss() async {
    _localShown = true;
    try {
      await store.markShown();
    } on Object {
      // 已会话内兜底。
    }
  }
}

/// 检查并弹出首用引导(底部 sheet);已弹过 → 不弹。
Future<void> maybeShowWelcomeOnboarding(
  BuildContext context, {
  required WelcomeOnboardingController controller,
}) async {
  final show = await controller.shouldShow();
  if (!show || !context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (context) => WelcomeOnboarding(controller: controller),
  );
  // 弹出过一次即落本地标记(完成/背板/系统返回都算),此后永不再弹。
  // 不在按钮点击路径里 await 文件写:关闭即时,落盘由这里统一收口。
  unawaited(controller.dismiss());
}

/// 三步引导 sheet 体:欢迎(双形态)→ 连接形态提示 → 完结。
class WelcomeOnboarding extends StatefulWidget {
  const WelcomeOnboarding({super.key, required this.controller});

  final WelcomeOnboardingController controller;

  @override
  State<WelcomeOnboarding> createState() => _WelcomeOnboardingState();
}

class _Step {
  const _Step(this.eyebrow, this.icon, this.title, this.body, this.tags);
  final String eyebrow;
  final IconData icon;
  final String title;
  final String body;
  final List<String> tags;
}

List<_Step> _steps() => <_Step>[
  _Step(
    tr.settings.welcomeEyebrow,
    Icons.auto_awesome,
    tr.settings.welcomeTitle,
    tr.settings.welcomeBody,
    tr.settings.welcomeTags,
  ),
  _Step(
    tr.settings.connectStepEyebrow,
    Icons.lan_outlined,
    tr.settings.connectStepTitle,
    tr.settings.connectStepBody,
    tr.settings.connectStepTags,
  ),
  _Step(
    tr.settings.readyEyebrow,
    Icons.flag_outlined,
    tr.settings.readyTitle,
    tr.settings.readyBody,
    tr.settings.readyTags,
  ),
];

class _WelcomeOnboardingState extends State<WelcomeOnboarding> {
  int _index = 0;

  bool get _isLast => _index == _steps().length - 1;

  void _next() {
    if (_isLast) {
      // 关闭即完成;本地标记由 maybeShow 在 sheet 关闭后统一收口
      // (点击路径零 await,落盘慢/挂起也不影响关闭)。
      Navigator.of(context).pop();
    } else {
      setState(() => _index += 1);
    }
  }

  void _back() {
    if (_index == 0) return;
    setState(() => _index -= 1);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final step = _steps()[_index];
    // 断点用 LayoutBuilder 的实际约束(不依赖 MediaQuery.size —— 本 SDK 的
    // setSurfaceSize 只改布局约束,MediaQuery 会报旧值;与 ChatScreen 同模式)。
    return PopScope(
      // 第 2/3 步按返回先回到上一步；首页返回则是「稍后再看」。
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index > 0) _back();
      },
      child: SafeArea(
        child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 600;
          final content = Container(
            key: const ValueKey('onboarding-sheet-content'),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.surface,
                  Color.alphaBlend(
                    scheme.primary.withValues(alpha: .045),
                    scheme.surface,
                  ),
                ],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
            child: _buildContent(context, scheme, step),
          );
          // 移动硬性:窄屏步骤内容全屏化(≈92% 可用高,内容区滚动);
          // 宽屏限高居中内容。
          return isNarrow
              ? SizedBox(
                  key: const ValueKey('onboarding-sheet'),
                  height: constraints.maxHeight * 0.92,
                  child: content,
                )
              : ConstrainedBox(
                  key: const ValueKey('onboarding-sheet'),
                  constraints: const BoxConstraints(maxHeight: 520),
                  child: content,
                );
        },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ColorScheme scheme, _Step step) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 拖拽条(触屏语义)。
        Align(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: scheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/singleman_icon_master.png',
                width: 30,
                height: 30,
                filterQuality: FilterQuality.high,
              ),
            ),
            const SizedBox(width: 9),
            Text(
              'DshAPP',
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: -.2,
              ),
            ),
            const Spacer(),
            Text(
              '${(_index + 1).toString().padLeft(2, '0')} / ${_steps().length.toString().padLeft(2, '0')}',
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildVisual(scheme, step),
                const SizedBox(height: 20),
                Text(
                  step.eyebrow.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: scheme.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.7,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  step.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 27,
                    height: 1.1,
                    letterSpacing: -.8,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  step.body,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.55,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final tag in step.tags) _buildTag(scheme, tag),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // 进度点。
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [for (var i = 0; i < _steps().length; i++) _dot(scheme, i)],
        ),
        const SizedBox(height: 14),
        // 按钮行:上一步 / 下一步(末步「完成」)。单一 CTA ——
        // sheet 本就只弹一次(设备本地标记),「不再提示」与「完成」语义重复,已删。
        Row(
          children: [
            if (_index > 0)
              TextButton(
                key: const ValueKey('onboarding-back'),
                onPressed: _back,
                child: Text(tr.settings.onboardingBack),
              )
            else
              const SizedBox(width: 64),
            const Spacer(),
            FilledButton(
              key: const ValueKey('onboarding-next'),
              onPressed: _next,
              child: Text(
                _isLast ? tr.settings.onboardingFinish : tr.settings.onboardingNext,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVisual(ColorScheme scheme, _Step step) {
    final accent = _index == 1 ? scheme.tertiary : scheme.primary;
    return SizedBox(
      height: 154,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: accent.withValues(alpha: .18)),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    accent.withValues(alpha: .16),
                    scheme.primary.withValues(alpha: .04),
                  ],
                ),
              ),
            ),
          ),
          Positioned(top: -36, right: -18, child: _glowCircle(accent, 110)),
          Positioned(
            bottom: -46,
            left: -28,
            child: _glowCircle(scheme.primary, 118),
          ),
          Center(
            child: Container(
              width: 94,
              height: 94,
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: accent.withValues(alpha: .4)),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: .24),
                    blurRadius: 26,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(21),
                child: Image.asset(
                  'assets/singleman_icon_master.png',
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 15,
            child: Text(
              'DSHAPP / CORE',
              style: TextStyle(
                color: scheme.onSurfaceVariant.withValues(alpha: .82),
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Positioned(
            right: 15,
            bottom: 14,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .16),
                shape: BoxShape.circle,
                border: Border.all(color: accent.withValues(alpha: .28)),
              ),
              child: Icon(step.icon, size: 19, color: accent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glowCircle(Color color, double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [color.withValues(alpha: .19), color.withValues(alpha: 0)],
      ),
    ),
  );

  Widget _buildTag(ColorScheme scheme, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: scheme.surfaceContainerHighest.withValues(alpha: .58),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: scheme.outlineVariant.withValues(alpha: .48)),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: scheme.onSurfaceVariant,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _dot(ColorScheme scheme, int i) {
    final active = i == _index;
    return AnimatedContainer(
      key: ValueKey('onboarding-dot-$i'),
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: active ? 18 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? scheme.primary : scheme.outlineVariant,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
