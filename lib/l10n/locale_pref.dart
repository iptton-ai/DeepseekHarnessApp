// 界面语言偏好持久化(~/.singleman/locale.txt)。
//
// 语言是**设备级**偏好,不走 settings 命名空间(那是宿主侧存储,
// 切主机回落默认 —— 对主题合理,对语言不合理:用户不该因换主机
// 被切回中文)。布局同 DeviceNameStore:HOME 优先,path_provider
// 兜底,测试用 overridePath;读/写失败静默回退,绝不阻塞启动。
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class LocalePrefStore {
  LocalePrefStore({String? overridePath}) : _overridePath = overridePath;

  /// overridePath 优先(测试);HOME/.singleman 其次;path_provider 兜底。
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
      return _resolved = File('${directory.path}/locale.txt');
    }

    File file;
    try {
      final support = await getApplicationSupportDirectory();
      await support.create(recursive: true);
      file = File('${support.path}/locale.txt');
    } on Object {
      file = File('locale.txt');
    }
    return _resolved = file;
  }

  /// 读已保存的语言 tag(如 'de');未保存/读失败 → null(走系统解析)。
  Future<String?> read() async {
    try {
      final f = await _file();
      if (!await f.exists()) return null;
      final tag = (await f.readAsString()).trim().toLowerCase();
      return tag.isEmpty ? null : tag;
    } on Object {
      return null;
    }
  }

  /// 写语言 tag;失败静默(本次会话已生效,下次启动回落旧值)。
  Future<void> write(String tag) async {
    try {
      final f = await _file();
      await f.writeAsString(tag);
    } on Object {
      // 持久化失败不阻断切换。
    }
  }
}
