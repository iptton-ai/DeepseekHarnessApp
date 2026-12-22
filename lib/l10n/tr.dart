// tr — 界面文案注册表与全局取值入口(DshAPP 多语言)。
//
// 结构(零依赖手写注册表,设计对齐 dsh web packages/client/locale):
// - 文案按 10 个命名空间分区(sections/*.dart 的抽象接口);
// - 每语言每命名空间一个实现文件(l10n/<lang>/<ns>.dart),由对应语言的
//   门面类(l10n/<lang>/strings.dart)组装成 [AppStrings];
// - **编译期强制全语言完整**:某语言缺命名空间实现 → 门面编译失败;
//   命名空间缺成员 → 实现类编译失败。与 web 端同款「不许 partial+en
//   回退」的防欠账决策。
//
// 取值方式:全局 getter [tr](当前语言的 [AppStrings])。不走 InheritedWidget
// —— 大量文案在非 widget 层(store/event 组装)成形,取不到 BuildContext;
// 全局单例让所有调用点统一写 `tr.settings.title`。
//
// 语言切换的重建语义:**整树重挂**。根壳监听 [LocaleController],用
// generation 作键整体替换 MaterialApp(navigator 随之重建,回到首页)。
// 语言切换是低频操作,整树重挂换取「任何时刻任何一个角落的文案都用
// 当前语言」的确定性;这与本工程既有的「切主机整代重装」哲学一致。
import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:singleman/l10n/app_locale.dart';
import 'package:singleman/l10n/locale_pref.dart';
import 'package:singleman/l10n/zh/strings.dart';
import 'package:singleman/l10n/en/strings.dart';
import 'package:singleman/l10n/de/strings.dart';
import 'package:singleman/l10n/fr/strings.dart';
import 'package:singleman/l10n/es/strings.dart';
import 'package:singleman/l10n/it/strings.dart';
import 'package:singleman/l10n/pt/strings.dart';
import 'package:singleman/l10n/nl/strings.dart';
import 'package:singleman/l10n/pl/strings.dart';
import 'package:singleman/l10n/ru/strings.dart';
import 'package:singleman/l10n/uk/strings.dart';
import 'package:singleman/l10n/sv/strings.dart';
import 'package:singleman/l10n/da/strings.dart';
import 'package:singleman/l10n/el/strings.dart';
import 'package:singleman/l10n/sections/chat.dart';
import 'package:singleman/l10n/sections/common.dart';
import 'package:singleman/l10n/sections/connection.dart';
import 'package:singleman/l10n/sections/cordis.dart';
import 'package:singleman/l10n/sections/pairing.dart';
import 'package:singleman/l10n/sections/settings.dart';
import 'package:singleman/l10n/sections/team.dart';
import 'package:singleman/l10n/sections/worktree.dart';
import 'package:singleman/l10n/sections/trajectory.dart';
import 'package:singleman/l10n/sections/workspace.dart';

/// 全部界面文案的门面:10 个命名空间各一节。
abstract class AppStrings {
  const AppStrings();

  /// 跨命名空间通用短文案(确定/取消/复制/重试等)。
  CommonL10n get common;

  /// 聊天流:消息节点渲染、composer、反馈/goal 卡、附件视图、状态点。
  ChatL10n get chat;

  /// 设置中心全树(连接分区共用文案见 connection/pairing)。
  SettingsL10n get settings;

  /// 配对页、扫码、隐私门、登录壳。
  PairingL10n get pairing;

  /// 侧栏:工作区浏览、会话行、目录浏览弹层、任务队列面板。
  WorkspaceL10n get workspace;

  /// Cordis 插件域:插件面板、子代理目录、命令/技能菜单、交互卡。
  CordisL10n get cordis;

  /// Agent Teams 域:团队面板(roster/任务板/teammate 导航)。
  TeamL10n get team;

  /// Git 工作树域:检出状态(当前检出/已创建工作树)。
  WorktreeL10n get worktree;

  /// 过程轨迹页与会话事件的人类可读文本。
  TrajectoryL10n get trajectory;

  /// 连接层用户可见消息:配对流程错误、远端鉴权、令牌失效提示。
  ConnectionL10n get connection;
}

/// 按语言取门面。**穷尽 switch(无通配分支)**:新增 [AppLocale] 而未
/// 实现其门面时这里直接编译失败 —— 与 web 端「不许 partial+en 回退」
/// 同款防欠账设计。
AppStrings stringsFor(AppLocale locale) => switch (locale) {
  AppLocale.zh => const StringsZh(),
  AppLocale.en => const StringsEn(),
  AppLocale.de => const StringsDe(),
  AppLocale.fr => const StringsFr(),
  AppLocale.es => const StringsEs(),
  AppLocale.it => const StringsIt(),
  AppLocale.pt => const StringsPt(),
  AppLocale.nl => const StringsNl(),
  AppLocale.pl => const StringsPl(),
  AppLocale.ru => const StringsRu(),
  AppLocale.uk => const StringsUk(),
  AppLocale.sv => const StringsSv(),
  AppLocale.da => const StringsDa(),
  AppLocale.el => const StringsEl(),
};

/// 当前语言下的全部文案(调用点统一 `tr.<ns>.<key>`)。
AppStrings get tr => stringsFor(LocaleController.instance.locale);

/// 当前界面语言(简写,避免调用点拼 LocaleController.instance.locale)。
AppLocale get uiLocale => LocaleController.instance.locale;

/// 语言重建根壳:监听 [LocaleController],以 generation 为键在切换时
/// **整树重挂**(MaterialApp/navigator 全部重建,回首页),保证任何
/// 已打开页面的文案都换到新语言 —— 与切主机「整代重装」同款哲学。
/// 同时向内层 [builder] 提供当前语言(materialApp.locale 用)。
///
/// 只放在根(MaterialApp 外层一处/每壳一处);页面内部不重复包。
class LocaleShell extends StatelessWidget {
  const LocaleShell({super.key, required this.builder});

  final Widget Function(BuildContext context, AppLocale locale) builder;

  @override
  Widget build(BuildContext context) {
    final controller = LocaleController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => KeyedSubtree(
        key: ValueKey('l10n-${controller.generation}'),
        child: builder(context, controller.locale),
      ),
    );
  }
}

/// 界面语言控制器:装载持久化选择、切换并通知根壳重挂。
///
/// 生产代码经 [instance] 使用;测试可另建独立实例注入假 [LocalePrefStore]。
final class LocaleController extends ChangeNotifier {
  LocaleController();

  static final LocaleController instance = LocaleController();

  AppLocale _locale = AppLocale.zh;

  /// 当前生效语言(初始 zh;[load] 后为持久化/系统解析结果)。
  AppLocale get locale => _locale;

  /// 每次切换自增;根壳以此为整树重挂的键成分。
  int generation = 0;

  LocalePrefStore? _store;

  /// 启动装载(main 里 runApp 前调用一次):读持久化选择,叠加系统
  /// 语言解析出起始语言。读失败静默落 zh(与设备名存储同款兜底)。
  Future<void> load({LocalePrefStore? store}) async {
    _store = store ?? LocalePrefStore();
    final saved = await _store!.read();
    _apply(AppLocale.resolve(saved: saved));
  }

  /// 切换界面语言:立即通知根壳重挂;持久化失败不影响本次生效
  /// (下次启动回落旧选择,与主题偏好同款恢复语义)。
  Future<void> select(AppLocale next) async {
    if (next == _locale) return;
    unawaited(_store?.write(next.tag));
    _apply(next);
  }

  void _apply(AppLocale resolved) {
    if (resolved == _locale && generation > 0) return;
    if (resolved != _locale) generation++;
    _locale = resolved;
    notifyListeners();
  }
}
