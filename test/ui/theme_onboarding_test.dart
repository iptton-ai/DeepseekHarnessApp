// W3-C 移动可用性验收(360dp):ThemeModeRow 三选一切换回调 + ≥48dp 触控区 +
// 流驱动选中态 + CAS 冲突 SnackBar。
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/theme_store.dart';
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

}
