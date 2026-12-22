// UiPrefsStore — 设备级界面偏好(不走宿主 settings 命名空间)。
//
// 为什么设备级:这些开关决定「本机界面怎么交互」,切主机不该回落
// (与 LocalePrefStore 同规;主题是宿主 ui-theme,语言是设备级)。
//
// 文件:~/.singleman/ui-prefs.json(JSON;缺键即默认,读/写失败静默回退,
// 绝不阻塞启动)。当前键:
// - selectAuxiliary(bool,默认 false):多选可选中思考/工具内容。
// - transcriptView(string,默认 detailed):工作步骤展示模式
//   (compact/standard/detailed/verbose;对齐 web ui-chat.transcriptView)。
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'transcript_view.dart';

/// 全局单例(同 DraftStore 先例):设备级偏好被设置页开关与消息多选
/// 控制器共享 —— 两个实例会各写各的文件、开关即时生效也就无从谈起。
/// 挂顶层而非 per-代 store 树:切主机整代重装不该丢/重置设备偏好。
final UiPrefsStore uiPrefsStore = UiPrefsStore();

class UiPrefsStore extends ChangeNotifier implements TranscriptViewPrefs {
  UiPrefsStore({String? overridePath}) : _overridePath = overridePath;

  /// overridePath 优先(测试);HOME/.singleman 其次;path_provider 兜底。
  final String? _overridePath;
  File? _resolved;

  bool _selectAuxiliary = false;

  /// 多选是否包含思考/工具内容(默认关)。
  bool get selectAuxiliary => _selectAuxiliary;

  TranscriptViewMode _transcriptView = TranscriptViewMode.detailed;

  /// 工作步骤展示模式(默认 detailed = web 非桌面默认)。
  TranscriptViewMode get transcriptView => _transcriptView;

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
      final t = raw['transcriptView'];
      if (t is String) _transcriptView = transcriptViewModeOfName(t);
    } on Object {
      // 读失败静默:偏好是增强,不是正确性依赖。
    }
  }

  /// 写偏好;失败静默(本次会话已生效,下次启动回落旧值)。
  Future<void> setSelectAuxiliary(bool value) async {
    if (_selectAuxiliary == value) return;
    _selectAuxiliary = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setTranscriptView(TranscriptViewMode value) async {
    if (_transcriptView == value) return;
    _transcriptView = value;
    notifyListeners();
    await _persist();
  }

  /// 整体写当前全部键(键增多后单键覆盖写会互删,必须读改写收敛为整体写)。
  Future<void> _persist() async {
    try {
      final f = await _file();
      await f.writeAsString(
        jsonEncode(<String, dynamic>{
          'selectAuxiliary': _selectAuxiliary,
          'transcriptView': _transcriptView.name,
        }),
      );
    } on Object {
      // 持久化失败不阻断本次切换。
    }
  }
}
