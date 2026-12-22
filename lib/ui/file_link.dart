// parseFileLink — 会话内「本地文件链接」识别(web ui-primitives
// file-link.ts 的 Dart 镜像):markdown 链接 destination 指向宿主工作区
// 文件(相对/绝对路径均可)时,点击进应用内文件查看器而不是外开。
//
// 语义(web 逐条对齐):
// - `#L<n>` / `#L<n>-L<m>` 片段 = GitHub 式行锚(n 起始行);
// - destination 含 `?`、空串、控制字符、`//` 前缀(协议相对)、
//   任何 `scheme:` 形态(Windows 盘符 `c:/` 除外)→ 不是文件链接;
// - 文件名里的字面 `?`/`#` 必须百分号编码(解码失败 = 畸形,拒绝);
// - URL(http/https/mailto…)天然被 scheme 规则排除,继续走外开白名单。
//
// 判定结果供 link_launcher 分流:文件链接 → FileViewerPage;其余 →
// 原有协议白名单外开。
/// 一个可打开的本地文件链接目标。
class FileLinkTarget {
  const FileLinkTarget({required this.path, this.line});
  /// 文件路径(相对会话工作区根,或绝对路径;解码后)。
  final String path;
  /// 行锚(`#L24` / `#L24-L30` 的起始行,1-based);无锚为 null。
  final int? line;
}

final RegExp _controlChars = RegExp(r'[\u0000-\u001f\u007f]');
final RegExp _protocolRelative = RegExp(r'^[\\/]{2}');
final RegExp _schemePrefix = RegExp(r'^[a-z][a-z\d+.-]*:', caseSensitive: false);
final RegExp _windowsDrive = RegExp(r'^[a-z]:[\\/]', caseSensitive: false);
final RegExp _lineFragment = RegExp(r'^L([1-9]\d*)(?:-L([1-9]\d*))?$');

/// 解码 markdown 链接 destination 为文件目标;非文件链接返回 null。
FileLinkTarget? parseFileLink(String value) {
  final hash = value.indexOf('#');
  final destination = hash < 0 ? value : value.substring(0, hash);
  if (destination.contains('?')) return null;
  String path;
  try {
    path = Uri.decodeComponent(destination);
  } on FormatException {
    // 畸形百分号转义无法无歧义地指认文件。
    return null;
  } on ArgumentError {
    // Dart 的 decodeComponent 对畸形转义抛 ArgumentError
    // (web decodeURIComponent 抛 URIError 的同语义位)。
    return null;
  }
  if (path.isEmpty ||
      _controlChars.hasMatch(path) ||
      _protocolRelative.hasMatch(path) ||
      (_schemePrefix.hasMatch(path) && !_windowsDrive.hasMatch(path))) {
    return null;
  }
  if (hash < 0) return FileLinkTarget(path: path);
  final fragment = value.substring(hash + 1);
  final match = _lineFragment.firstMatch(fragment);
  if (match == null) return null;
  final line = int.parse(match.group(1)!);
  final end = match.group(2) == null ? line : int.parse(match.group(2)!);
  if (end < line) return null;
  return FileLinkTarget(path: path, line: line);
}
