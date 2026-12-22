// 客户端真实时区检测(纯 Dart,无 Flutter 依赖)。
//
// 优先级:
// 1. 环境变量 TZ(若为合法非空 IANA 名)
// 2. DateTime.now().timeZoneName(若已含 '/' 视为 IANA 名)
// 3. 按当前偏移量映射常用 IANA 时区(覆盖主要开发时区)
// 4. 兜底为标准 Etc/GMT±H(整小时偏移)或 'UTC'
//    注:IANA Etc/GMT 符号与 UTC 偏移相反,UTC+8 写作 Etc/GMT-8。
import 'dart:io';

/// 常用整小时偏移 → 代表性 IANA 时区名。
const Map<int, String> _kOffsetToIana = <int, String>{
  0: 'UTC',
  1: 'Europe/Berlin',
  2: 'Europe/Athens',
  3: 'Europe/Moscow',
  4: 'Asia/Dubai',
  5: 'Asia/Karachi',
  7: 'Asia/Bangkok',
  8: 'Asia/Shanghai',
  9: 'Asia/Tokyo',
  10: 'Australia/Sydney',
  12: 'Pacific/Auckland',
  -3: 'America/Sao_Paulo',
  -4: 'America/Halifax',
  -5: 'America/New_York',
  -6: 'America/Chicago',
  -7: 'America/Denver',
  -8: 'America/Los_Angeles',
  -9: 'America/Anchorage',
  -10: 'Pacific/Honolulu',
};

/// 常见缩写时区名 → IANA 时区名。
const Map<String, String> _kAbbrevToIana = <String, String>{
  'CST': 'Asia/Shanghai',
  'JST': 'Asia/Tokyo',
  'KST': 'Asia/Seoul',
  'IST': 'Asia/Kolkata',
  'UTC': 'UTC',
  'GMT': 'UTC',
  'EST': 'America/New_York',
  'EDT': 'America/New_York',
  'PST': 'America/Los_Angeles',
  'PDT': 'America/Los_Angeles',
  'CET': 'Europe/Berlin',
  'CEST': 'Europe/Berlin',
  'BST': 'Europe/London',
};

/// 检测当前设备 IANA 时区(可注入测试参数)。
String detectClientTimeZone({
  String? envTz,
  String? timeZoneName,
  Duration? offset,
}) {
  final tz = (envTz ?? Platform.environment['TZ'] ?? '').trim();
  if (tz.isNotEmpty &&
      tz.contains('/') &&
      RegExp(r'^[A-Za-z0-9_+\-/]+$').hasMatch(tz)) {
    return tz;
  }

  final name = (timeZoneName ?? DateTime.now().timeZoneName).trim();
  if (name.contains('/') && RegExp(r'^[A-Za-z0-9_+\-/]+$').hasMatch(name)) {
    return name;
  }

  final dur = offset ?? DateTime.now().timeZoneOffset;
  if (dur.inMinutes == 330) return 'Asia/Kolkata'; // +05:30

  // CST 在北美与东亚歧义,仅在偏移量与 +08:00 吻合时才映射到 Asia/Shanghai。
  if (name == 'CST' && dur.inHours == 8) return 'Asia/Shanghai';
  final byAbbrev = _kAbbrevToIana[name];
  if (byAbbrev != null && name != 'CST') {
    return byAbbrev;
  }

  final hours = dur.inMinutes ~/ 60;
  final mapped = _kOffsetToIana[hours];
  if (mapped != null) return mapped;

  if (dur.inMinutes % 60 == 0 && hours >= -12 && hours <= 14) {
    // IANA Etc/GMT 符号与 UTC 偏移相反。
    final sign = hours > 0 ? '-' : '+';
    return 'Etc/GMT$sign${hours.abs()}';
  }
  return 'UTC';
}
