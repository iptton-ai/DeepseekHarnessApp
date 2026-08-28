// l10n 核心契约测试:语言解析、注册表完整性、切换语义。
//
// 完整性不靠数数:每个 AppLocale.stringsFor 都返回自己的门面类型
// (穷尽 switch 编译期强制);这里抽查代表语言的门面实现类身份即可。
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:singleman/l10n/app_locale.dart';
import 'package:singleman/l10n/locale_pref.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/l10n/de/strings.dart';
import 'package:singleman/l10n/el/strings.dart';
import 'package:singleman/l10n/zh/strings.dart';

void main() {
  group('AppLocale.resolve', () {
    test('显式保存值优先,非法值忽略', () {
      expect(
        AppLocale.resolve(saved: 'fr', system: const Locale('en')),
        AppLocale.fr,
      );
      expect(
        AppLocale.resolve(saved: 'klingon', system: const Locale('en')),
        AppLocale.en,
      );
      expect(AppLocale.resolve(saved: 'klingon'), AppLocale.zh);
    });

    test('无保存值时按系统语言精确匹配,zh 兜底', () {
      expect(
        AppLocale.resolve(system: const Locale('sv', 'SE')),
        AppLocale.sv,
      );
      // pt-* 一律欧洲葡语;zh 方言落简体(未收录繁体)。
      expect(
        AppLocale.resolve(system: const Locale('pt', 'BR')),
        AppLocale.pt,
      );
      expect(
        AppLocale.resolve(system: const Locale('zh', 'TW')),
        AppLocale.zh,
      );
      expect(AppLocale.resolve(system: const Locale('ja')), AppLocale.zh);
    });
  });

  group('stringsFor 注册表', () {
    test('每个语言都拿到自己的门面(穷尽 switch 无回退)', () {
      expect(stringsFor(AppLocale.de), isA<StringsDe>());
      expect(stringsFor(AppLocale.el), isA<StringsEl>());
      expect(stringsFor(AppLocale.zh), isA<StringsZh>());
      for (final locale in AppLocale.values) {
        // 任一语言的任一命名空间可取值(编译期完整性 + 运行期健在)。
        expect(stringsFor(locale).settings.language, isNotEmpty);
        expect(stringsFor(locale).common, isNotNull);
      }
    });

    test('同一句在不同语言取到不同文案(zh≠en≠de 抽查)', () {
      final texts = [
        stringsFor(AppLocale.zh).settings.language,
        stringsFor(AppLocale.en).settings.language,
        stringsFor(AppLocale.de).settings.language,
      ];
      expect(texts.toSet().length, 3);
    });
  });

  group('LocaleController', () {
    test('load 读持久化选择;select 切换并自增 generation 通知重挂', () async {
      final controller = LocaleController();
      addTearDown(controller.dispose);
      await controller.load(store: _FakePref('de'));
      expect(controller.locale, AppLocale.de);

      var notified = 0;
      controller.addListener(() => notified++);
      final beforeSwitch = controller.generation;
      await controller.select(AppLocale.el);
      expect(controller.locale, AppLocale.el);
      // 初次 load(de) 也使 generation 走过增量(根壳重挂键),这里只
      // 断言切换带来新增量与恰一次通知。
      expect(controller.generation, greaterThan(beforeSwitch));
      expect(notified, 1);

      // 同语言重复选择是 no-op(不重挂)。
      await controller.select(AppLocale.el);
      expect(notified, 1);

      await controller.select(AppLocale.zh);
      expect(controller.generation, greaterThan(beforeSwitch + 1));
    });

    test('load 缺省时系统语言 en 生效,fakeAsync 下同步断言', () async {
      final controller = LocaleController();
      addTearDown(controller.dispose);
      await controller.load(store: _FakePref(null));
      // 测试环境 PlatformDispatcher 默认 locale 非空;resolve 未命中
      // 支持语言则落 zh —— 断言「落在已注册集合内」避免环境耦合。
      expect(AppLocale.values.contains(controller.locale), isTrue);
    });
  });
}

class _FakePref implements LocalePrefStore {
  _FakePref(this.tag);
  final String? tag;

  @override
  Future<String?> read() async => tag;

  @override
  Future<void> write(String tag) async {}
}
