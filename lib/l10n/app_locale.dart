// AppLocale — 支持的界面语言注册表(对齐 dsh web 客户端 14 语言:
// zh en de fr es it pt nl pl ru uk sv da el;pt = 欧洲葡语)。
//
// 语义约定(与 packages/client/locale 一致):
// - 枚举顺序 = 语言选择器展示顺序(zh 在前是产品发源语言);
// - 自称名(selfName)永远用该语言自身书写,不做翻译;
// - 解析规则:用户显式选择 > 系统语言(精确匹配,再前缀回退)> zh。
//   zh 兜底与历史一致 —— 全部界面文案原本就是中文写就,测试断言
//   也依赖默认呈现中文。
import 'dart:ui';

/// 界面语言(注册表顺序即选择器顺序;与 web 端 LOCALE_IDS 对齐)。
enum AppLocale {
  zh('中文'),
  en('English'),
  de('Deutsch'),
  fr('Français'),
  es('Español'),
  it('Italiano'),
  pt('Português'),
  nl('Nederlands'),
  pl('Polski'),
  ru('Русский'),
  uk('Українська'),
  sv('Svenska'),
  da('Dansk'),
  el('Ελληνικά');

  const AppLocale(this.selfName);

  /// 选择器里显示的语言自称名(永不翻译)。
  final String selfName;

  /// BCP-47 主子标签(settings 持久化 / 日志用的小写码)。
  String get tag => name;

  /// Flutter 平台 Locale(传给 MaterialApp.locale/supportLocales)。
  Locale toLocale() => Locale(name);

  /// 从持久化 tag 解析;未知值返回 null(调用方走系统解析/兜底)。
  static AppLocale? tryParse(String? value) {
    if (value == null || value.isEmpty) return null;
    for (final l in AppLocale.values) {
      if (l.name == value.toLowerCase()) return l;
    }
    return null;
  }

  /// 解析规则:显式选择优先,其次系统语言精确/前缀匹配,最后 zh。
  ///
  /// [saved] 是持久化的用户选择(null = 从未选过);[system] 是平台上报的
  /// 首选系统语言(null = 测试环境/取不到)。pt-* 一律落欧洲葡语,
  /// zh-* 方言一律落简体中文(繁体未收录,不静默给错语言)。
  static AppLocale resolve({String? saved, Locale? system}) {
    final explicit = tryParse(saved);
    if (explicit != null) return explicit;
    final sysTag = system?.languageCode.toLowerCase();
    if (sysTag != null && sysTag.isNotEmpty) {
      for (final l in AppLocale.values) {
        if (l.name == sysTag) return l;
      }
    }
    return AppLocale.zh;
  }
}
