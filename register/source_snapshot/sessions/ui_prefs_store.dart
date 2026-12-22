// UiPrefsStore — 设备级界面偏好(不走宿主 settings 命名空间)。
//
// 为什么设备级:这些开关决定「本机界面怎么交互」,切主机不该回落
// (与 LocalePrefStore 同规;主题是宿主 ui-theme,语言是设备级)。
//
// 文件:~/.singleman/ui-prefs.json(JSON;缺键即默认,读/写失败静默回退,
// 绝不阻塞启动)。当前键:
// - selectAuxiliary(bool,默认 false):多选可选中思考/工具内容。
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// 全局单例(同 DraftStore 先例):设备级偏好被设置页开关与消息多选
/// 控制器共享 —— 两个实例会各写各的文件、开关即时生效也就无从谈起。
/// 挂顶层而非 per-代 store 树:切主机整代重装不该丢/重置设备偏好。
final UiPrefsStore uiPrefsStore = UiPrefsStore();

class UiPrefsStore extends ChangeNotifier {
  UiPrefsStore({String? overridePath}) : _overridePath = overridePath;

  /// overridePath 优先(测试);HOME/.singleman 其次;path_provider 兜底。
  final String? _overridePath;
  File? _resolved;

  bool _selectAuxiliary = false;

  /// 多选是否包含思考/工具内容(默认关)。
  bool get selectAuxiliary => _selectAuxiliary;

  Future<File> _file() async {
    final resolved = _resolved;
    if (resolved != null) return resolved;
    final overridePath = _overridePath;
    if (overridePath != null) return _resolved = File(overridePath);
    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      final directory = Directory('$home/.singleman');
      await directory.create(recursive: true);
      return _resolved = File('${directory.path}/ui-prefs.json');
    }
    File file;
    try {
      final support = await getApplicationSupportDirectory();
      await support.create(recursive: true);
      file = File('${support.path}/ui-prefs.json');
    } on Object {
      file = File('ui-prefs.json');
    }
    return _resolved = file;
  }

  /// 读已保存偏好;缺失/损坏/读失败 → 保持默认值。
  Future<void> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return;
      final raw = jsonDecode(await f.readAsString());
      if (raw is! Map) return;
      final v = raw['selectAuxiliary'];
      if (v is bool) _selectAuxiliary = v;
    } on Object {
      // 读失败静默:偏好是增强,不是正确性依赖。
    }
  }

  /// 写偏好;失败静默(本次会话已生效,下次启动回落旧值)。
  Future<void> setSelectAuxiliary(bool value) async {
    if (_selectAuxiliary == value) return;
    _selectAuxiliary = value;
    notifyListeners();
    try {
      final f = await _file();
      await f.writeAsString(
        jsonEncode(<String, dynamic>{'selectAuxiliary': value}),
      );
    } on Object {
      // 持久化失败不阻断本次切换。
    }
  }
}
