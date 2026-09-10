// W3-C 移动可用性验收(360dp):ThemeModeRow 三选一切换回调 + ≥48dp 触控区 +
// 流驱动选中态 + CAS 冲突 SnackBar;WelcomeOnboarding 三步推进/任意关闭即落
// 本地标记(弹出一次、此后永不再弹)/移动全屏化/shouldShow 逻辑 +
// LocalOnboardingShownStore 文件机制(假 store,不 import 共享 helper)。
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/theme_store.dart';
import 'package:singleman/ui/onboarding_sheet.dart';
import 'package:singleman/ui/theme_mode_row.dart';

// ---------------------------------------------------------------------------
// 假 ThemeStoreView(窄接口)。
// ---------------------------------------------------------------------------
class _FakeThemeStore implements ThemeStoreView {
  _FakeThemeStore(this._current);
  ThemePreference _current;
  final _ctrl = StreamController<ThemePreference>.broadcast();
  final writes = <ThemePreference>[];
  Object? nextError;

  @override
  Stream<ThemePreference> get preferences => _ctrl.stream;
  @override
  ThemePreference get current => _current;

  @override
  Future<void> setMode(ThemePreference mode) async {
    if (nextError != null) {
      final e = nextError!;
      nextError = null;
      throw e;
    }
    writes.add(mode);
    _current = mode;
    _ctrl.add(mode);
  }

  void emit(ThemePreference p) {
    _current = p;
    _ctrl.add(p);
  }

  Future<void> dispose() => _ctrl.close();
}

// ---------------------------------------------------------------------------
// 假 OnboardingShownStore。
// ---------------------------------------------------------------------------
class _FakeOnboardingStore implements OnboardingShownStore {
  bool shown = false;
  bool markFails = false;
  int markCalls = 0;

  @override
  Future<bool> hasShown() async => shown;

  @override
  Future<void> markShown() async {
    markCalls += 1;
    if (markFails) throw Exception('write failed');
    shown = true;
  }
}

/// markShown 永不完成的 store(回归:关闭不得等待文件写)。
class _HangingMarkStore implements OnboardingShownStore {
  int markCalls = 0;

  @override
  Future<bool> hasShown() async => false;

  @override
  Future<void> markShown() {
    markCalls += 1;
    return Completer<void>().future; // 永不完成。
  }
}

/// 打开引导 sheet 的宿主(触发按钮)。
Widget _host(void Function(BuildContext) onOpen) => MaterialApp(
  home: Scaffold(
    body: Builder(
      builder: (ctx) => Center(
        child: ElevatedButton(
          onPressed: () => onOpen(ctx),
          child: const Text('open'),
        ),
      ),
    ),
  ),
);

void main() {
  group('ThemeModeRow(360dp)', () {
    testWidgets('三选一:点选即时回调 + 持久化 + ≥48dp 触控区', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = _FakeThemeStore(ThemePreference.system);
      ThemePreference? fired;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ThemeModeRow(store: store, onChanged: (p) => fired = p),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('theme-segment-light')), findsOneWidget);
      expect(find.byKey(const ValueKey('theme-segment-dark')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('theme-segment-system')),
        findsOneWidget,
      );

      // 触控区 ≥48dp。
      final size = tester.getSize(
        find.byKey(const ValueKey('theme-segment-dark')),
      );
      expect(size.height, greaterThanOrEqualTo(48));

      await tester.tap(find.byKey(const ValueKey('theme-segment-dark')));
      await tester.pump();
      expect(fired, ThemePreference.dark); // 即时回调上抛。
      await tester.pump();
      expect(store.writes, <ThemePreference>[ThemePreference.dark]); // 持久化。
    });

    testWidgets('preferences 流驱动选中态(失效重读回写)', (tester) async {
      final store = _FakeThemeStore(ThemePreference.system);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ThemeModeRow(store: store)),
        ),
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('theme-segment-system')),
          matching: find.byIcon(Icons.check),
        ),
        findsOneWidget,
      );
      store.emit(ThemePreference.light);
      await tester.pump();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('theme-segment-light')),
          matching: find.byIcon(Icons.check),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('theme-segment-system')),
          matching: find.byIcon(Icons.check),
        ),
        findsNothing,
      );
    });

    testWidgets('CAS 冲突 → SnackBar 提示(配置已在别处修改)', (tester) async {
      final store = _FakeThemeStore(ThemePreference.system)
        ..nextError = ThemeSettingsConflictError(
          'ui-theme',
          expectedRevision: 1.0,
          latestRevision: 5.0,
        );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ThemeModeRow(store: store)),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('theme-segment-dark')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('配置已在别处修改,已重新加载'), findsOneWidget);
    });
  });

  group('WelcomeOnboarding(360dp)', () {
    testWidgets('三步推进:欢迎 → 连接形态 → 完结;完成即落本地标记', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = _FakeOnboardingStore(); // 未弹过 → 显示。
      final controller = WelcomeOnboardingController(store);
      await tester.pumpWidget(
        _host((ctx) => maybeShowWelcomeOnboarding(ctx, controller: controller)),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('欢迎使用 DshAPP'), findsOneWidget);
      // 进度点 3 个。
      expect(find.byKey(const ValueKey('onboarding-dot-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('onboarding-dot-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('onboarding-dot-2')), findsOneWidget);

      // 步骤二:连接形态。
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await tester.pumpAndSettle();
      expect(find.text('连接形态'), findsOneWidget);
      expect(find.textContaining('loopback'), findsWidgets);
      expect(find.textContaining('LAN'), findsWidgets);

      // 上一步回退。
      await tester.tap(find.byKey(const ValueKey('onboarding-back')));
      await tester.pumpAndSettle();
      expect(find.text('欢迎使用 DshAPP'), findsOneWidget);

      // 直达完结并完成。
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('onboarding-next')));
      await tester.pumpAndSettle();
      expect(find.text('开始使用'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('onboarding-next'))); // 完成。
      await tester.pumpAndSettle();
      expect(find.text('欢迎使用 DshAPP'), findsNothing); // sheet 已关。
      expect(store.markCalls, 1);
      expect(store.shown, isTrue);
      // 同一控制器再查:不再弹(模拟本会话内重复触发)。
      expect(await controller.shouldShow(), isFalse);
    });

    testWidgets('点背板关闭也算已弹过,此后永不再弹', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = _FakeOnboardingStore();
      final controller = WelcomeOnboardingController(store);
      await tester.pumpWidget(
        _host((ctx) => maybeShowWelcomeOnboarding(ctx, controller: controller)),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('欢迎使用 DshAPP'), findsOneWidget);
      // 点 sheet 之外(屏顶)关背板。
      await tester.tapAt(const Offset(180, 20));
      await tester.pumpAndSettle();
      expect(find.text('欢迎使用 DshAPP'), findsNothing);
      // 任意关闭路径都落标记(弹出一次、以后永不弹)。
      expect(store.markCalls, 1);
      expect(store.shown, isTrue);
      expect(controller.isDismissed, isTrue);
      expect(await controller.shouldShow(), isFalse);
    });

    testWidgets('「完成」不等文件写:写挂起时 sheet 也即刻关闭(回归)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = _HangingMarkStore();
      final controller = WelcomeOnboardingController(store);
      await tester.pumpWidget(
        _host((ctx) => maybeShowWelcomeOnboarding(ctx, controller: controller)),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const ValueKey('onboarding-next')));
        await tester.pumpAndSettle();
      }
      // 第三次点的是「完成」:标记写仍在飞,sheet 已关。
      expect(find.text('欢迎使用 DshAPP'), findsNothing);
      expect(store.markCalls, 1);
    });

    testWidgets('360dp 引导内容全屏化:sheet 高度 ≥ 屏高 80%', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = _FakeOnboardingStore();
      final controller = WelcomeOnboardingController(store);
      await tester.pumpWidget(
        _host((ctx) => maybeShowWelcomeOnboarding(ctx, controller: controller)),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final size = tester.getSize(
        find.byKey(const ValueKey('onboarding-sheet')),
      );
      expect(size.height, greaterThanOrEqualTo(800 * 0.8));
    });

    testWidgets('已弹过(本地标记存在)→ maybeShow 不弹', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = _FakeOnboardingStore()..shown = true;
      final controller = WelcomeOnboardingController(store);
      await tester.pumpWidget(
        _host((ctx) => maybeShowWelcomeOnboarding(ctx, controller: controller)),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('欢迎使用 DshAPP'), findsNothing);
      expect(store.markCalls, 0); // 没弹出,不写标记。
    });
  });

  group('WelcomeOnboardingController.shouldShow 逻辑', () {
    test('未弹过 → true', () async {
      final c = WelcomeOnboardingController(_FakeOnboardingStore());
      expect(await c.shouldShow(), isTrue);
    });

    test('本地标记已存在 → false', () async {
      final store = _FakeOnboardingStore()..shown = true;
      final c = WelcomeOnboardingController(store);
      expect(await c.shouldShow(), isFalse);
    });

    test('dismiss 落标记 → false', () async {
      final store = _FakeOnboardingStore();
      final c = WelcomeOnboardingController(store);
      await c.dismiss();
      expect(store.shown, isTrue);
      expect(await c.shouldShow(), isFalse);
    });

    test('标记写失败 → 会话内兜底,本会话不再出现', () async {
      final store = _FakeOnboardingStore()..markFails = true;
      final c = WelcomeOnboardingController(store);
      await c.dismiss();
      expect(store.shown, isFalse); // 落盘失败。
      expect(c.isDismissed, isTrue); // 会话内兜底。
      expect(await c.shouldShow(), isFalse);
    });

    test('读失败(降级)→ 视为未弹过 true,不抛', () async {
      final store = _ThrowingHasShownStore();
      final c = WelcomeOnboardingController(store);
      expect(await c.shouldShow(), isTrue);
    });
  });

  group('LocalOnboardingShownStore 文件机制', () {
    late Directory tmp;

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('onboarding-test');
    });

    tearDown(() async {
      await tmp.delete(recursive: true);
    });

    test('标记文件不存在 → 未弹过;markShown 后存在;跨实例持久', () async {
      final path = '${tmp.path}/onboarding-shown.txt';
      final store = LocalOnboardingShownStore(overridePath: path);
      expect(await store.hasShown(), isFalse);

      await store.markShown();
      expect(await store.hasShown(), isTrue);
      expect(await File(path).exists(), isTrue);

      // 新实例(模拟下次启动/换代重构造)读同一文件 → 已弹过。
      expect(
        await LocalOnboardingShownStore(overridePath: path).hasShown(),
        isTrue,
      );
    });
  });
}

/// hasShown 永远抛错的 store(降级路径)。
class _ThrowingHasShownStore implements OnboardingShownStore {
  @override
  Future<bool> hasShown() async => throw Exception('read failed');

  @override
  Future<void> markShown() async {}
}
