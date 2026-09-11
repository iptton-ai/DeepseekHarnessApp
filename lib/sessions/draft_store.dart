// 会话草稿存取(web conversation 草稿对齐):
// - web 按 sessionId 存 localStorage(key `dsh.conversation.chat.<sid>`),
//   只存文本;每次输入即写;挂载时 seed 恢复;发送成功 commit 后清空。
// - App 侧:内存 Map(sessionId→草稿文本)+ 防抖整体落盘
//   `~/.singleman/drafts.json`(形状 {"version":2,"drafts":{sid:text},
//   "imageDrafts":{sid:[{file,mediaType,width,height,name?}]}};v1 无
//   imageDrafts 键照常读)。
// - 草稿图(2026-09-11 修复「带图草稿恢复失败」):composer 草稿图原本
//   纯内存(切会话重挂载即丢/重启全丢),现随文本一并持久化 —— 图片字节
//   落盘 `<drafts 同目录>/draft-images/<sidKey>/<i>.<ext>`(sidKey = 净化
//   前缀 + FNV 指纹,照抄 snapshot_cache),manifest 只存元数据随防抖
//   落盘;文件写先行(串行 IO 队列),manifest flush 前排空该队列,杜绝
//   「manifest 引用未落盘文件」。恢复 = readImages 按 manifest 读文件重组
//   PendingImage,单文件缺失/损坏静默剔除(尽力而为语义)。
// - 条目上限语义:文本∪图片任一存在即算一条,按统一 last-write 序淘汰
//   最旧(图片-only 草稿同样占位、同样可被淘汰)。
//
// 会话删除功能落地时需调用 remove(sessionId) 清理对应草稿
// (对齐 web pruneStoreScope —— 会话删除时清 localStorage 的草稿 key)。
//
// 持久化布局照抄 DeviceNameStore:overridePath 优先(测试)→ HOME/.singleman
// → path_provider 兜底;读写失败静默(不阻断会话)。图片目录可用
// overrideDirectory 注入(测试),缺省取 drafts.json 同目录。
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:singleman/sessions/attachments.dart';

/// 条目上限:超限按最后写入时间淘汰最旧。
const int kDraftMaxEntries = 500;

/// 防抖窗口:输入停顿后整体写盘一次。
const Duration kDraftFlushDebounce = Duration(milliseconds: 600);

/// drafts.json 当前形状版本(v1 = 纯文本,v2 = +imageDrafts)。
const int _kDraftsFileVersion = 2;

/// 图片草稿的 manifest 条目(元数据;字节在 [file] 里)。
@visibleForTesting
class DraftImageRef {
  const DraftImageRef({
    required this.file,
    required this.mediaType,
    required this.width,
    required this.height,
    this.name,
  });

  /// 相对图片目录(该会话 sidKey 子目录)的文件名。
  final String file;
  final String mediaType;
  final int width;
  final int height;
  final String? name;

  static DraftImageRef? fromJson(Object? json) {
    if (json is! Map) return null;
    final file = json['file'];
    final mediaType = json['mediaType'];
    final width = json['width'];
    final height = json['height'];
    if (file is! String ||
        file.isEmpty ||
        file.contains('/') ||
        file.contains('\\') ||
        mediaType is! String ||
        width is! int ||
        height is! int) {
      return null;
    }
    final name = json['name'];
    return DraftImageRef(
      file: file,
      mediaType: mediaType,
      width: width,
      height: height,
      name: name is String && name.isNotEmpty ? name : null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'file': file,
        'mediaType': mediaType,
        'width': width,
        'height': height,
        if (name != null) 'name': name,
      };
}

String _extOfMediaType(String mediaType) {
  switch (mediaType) {
    case 'image/png':
      return 'png';
    case 'image/jpeg':
      return 'jpg';
    case 'image/webp':
      return 'webp';
    case 'image/gif':
      return 'gif';
    default:
      return 'bin';
  }
}

class DraftStore {
  DraftStore({
    String? overridePath,
    this.overrideDirectory,
    this.maxEntries = kDraftMaxEntries,
    this.debounce = kDraftFlushDebounce,
  }) : _overridePath = overridePath;

  final String? _overridePath;

  /// 图片目录注入(测试);null = drafts.json 所在目录下的 draft-images/。
  final String? overrideDirectory;
  final int maxEntries;

  /// 防抖窗口(测试可注入短窗)。
  final Duration debounce;

  /// 插入序即最后写入序(重写 = 删除再插入);迭代首个 = 最旧。
  final Map<String, String> _drafts = <String, String>{};

  /// 图片草稿 manifest(sid → 元数据列表;空列表不驻留)。
  final Map<String, List<DraftImageRef>> _imageDrafts =
      <String, List<DraftImageRef>>{};

  /// 统一 last-write 序(sid → 递增 seq):文本与图片写路径都 touch,
  /// 裁剪按此序淘汰最旧(图片-only 草稿同样占位)。
  final Map<String, int> _order = <String, int>{};
  int _seq = 0;

  /// 图片文件 IO 串行队列(写/删严格按提交序;每个 job 内部吞异常)。
  Future<void> _imageIo = Future<void>.value();

  Timer? _flushTimer;
  Future<void>? _lastPersist;

  /// 测试钩子:等图片 IO 队列排空(写盘完成/静默失败)。
  @visibleForTesting
  Future<void> get imageIoIdleForTest => _imageIo;

  Future<File> _file() async {
    final overridePath = _overridePath;
    if (overridePath != null) return File(overridePath);
    final base = await _baseDirectory();
    return File('${base.path}/drafts.json');
  }

  /// drafts.json 与 draft-images/ 的共同父目录(不创建;创建延迟到写)。
  Future<Directory> _baseDirectory() async {
    final overrideDirectory = this.overrideDirectory;
    if (overrideDirectory != null) return Directory(overrideDirectory);
    final overridePath = _overridePath;
    if (overridePath != null) {
      return File(overridePath).parent;
    }
    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      return Directory('$home/.singleman');
    }
    try {
      final support = await getApplicationSupportDirectory();
      return support;
    } on Object {
      return Directory('.');
    }
  }

  /// 该会话的图片目录(sidKey 净化:前缀可读 + FNV 指纹防碰撞)。
  Future<Directory> _imageDirFor(String sessionId, {required bool create}) async {
    final base = await _baseDirectory();
    final dir = Directory('${base.path}/draft-images/${_fsKey(sessionId)}');
    if (create) {
      try {
        await dir.create(recursive: true);
      } on Object {
        // 创建失败:写文件时自然再炸、由调用点吞。
      }
    }
    return dir;
  }

  String _fsKey(String sessionId) {
    final sanitized = sessionId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final prefix =
        sanitized.length > 24 ? sanitized.substring(0, 24) : sanitized;
    final hash = _fnv1a32(sessionId).toRadixString(16).padLeft(8, '0');
    return '$prefix-$hash';
  }

  static int _fnv1a32(String s) {
    var h = 0x811c9dc5;
    for (final byte in utf8.encode(s)) {
      h ^= byte;
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h;
  }

  void _enqueueImageIo(Future<void> Function() job) {
    _imageIo = _imageIo.then((_) async {
      try {
        await job();
      } on Object {
        // 尽力而为:单次文件操作失败静默(缺失文件在 readImages 剔除)。
      }
    });
  }

  /// 装载:读失败/损坏静默重置为空(草稿是尽力而为的便利功能)。
  Future<void> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return;
      final decoded = jsonDecode(await f.readAsString());
      if (decoded is! Map) return;
      final drafts = decoded['drafts'];
      final imageDrafts = decoded['imageDrafts'];
      if (drafts is! Map && imageDrafts is! Map) return;
      _drafts.clear();
      _imageDrafts.clear();
      _order.clear();
      if (drafts is Map) {
        drafts.forEach((key, value) {
          if (key is String && value is String && value.trim().isNotEmpty) {
            _drafts[key] = value;
            _touch(key);
          }
        });
      }
      if (imageDrafts is Map) {
        imageDrafts.forEach((key, value) {
          if (key is! String || value is! List) return;
          final refs = <DraftImageRef>[
            for (final entry in value)
              if (DraftImageRef.fromJson(entry) case final ref?) ref,
          ];
          if (refs.isEmpty) return;
          _imageDrafts[key] = refs;
          _touch(key);
        });
      }
      _prune();
      _sweepOrphanImageDirs();
    } on Object {
      // 读失败/损坏 → 静默重置为空。
      _drafts.clear();
      _imageDrafts.clear();
      _order.clear();
    }
  }

  /// 读草稿;空/白串规范为 null(未存过同款)。
  String? read(String sessionId) {
    final v = _drafts[sessionId];
    if (v == null || v.trim().isEmpty) return null;
    return v;
  }

  bool contains(String sessionId) =>
      read(sessionId) != null || _hasImages(sessionId);

  bool _hasImages(String sessionId) =>
      _imageDrafts[sessionId]?.isNotEmpty ?? false;

  /// 读图片草稿:按 manifest 从盘重组 PendingImage;单文件缺失/损坏
  /// 静默剔除(尽力而为)。无图草稿返回空列表。
  Future<List<PendingImage>> readImages(String sessionId) async {
    final refs = _imageDrafts[sessionId];
    if (refs == null || refs.isEmpty) return const <PendingImage>[];
    final dir = await _imageDirFor(sessionId, create: false);
    final out = <PendingImage>[];
    for (final ref in refs) {
      try {
        final bytes = await File('${dir.path}/${ref.file}').readAsBytes();
        out.add(PendingImage(
          bytes: bytes,
          mediaType: ref.mediaType,
          width: ref.width,
          height: ref.height,
          name: ref.name,
        ));
      } on Object {
        // 单文件丢失/读失败:剔除该张,不炸整批。
      }
    }
    return out;
  }

  /// 写草稿:trim 后为空 → 移除该 key 的文本(图片草稿不受影响);值未变化
  /// no-op;变更后重置防抖计时器,到点整体写盘。发送清空/命令菜单回填都走
  /// controller 变更 → 单一写路径(空串规范为移除 = 发送成功即清文本草稿)。
  void write(String sessionId, String text) {
    if (text.trim().isEmpty) {
      if (_drafts.remove(sessionId) != null) {
        if (!_hasImages(sessionId)) _order.remove(sessionId);
        _scheduleFlush();
      }
      return;
    }
    if (_drafts[sessionId] == text) return;
    _drafts.remove(sessionId);
    _drafts[sessionId] = text;
    _touch(sessionId);
    _prune();
    _scheduleFlush();
  }

  /// 写图片草稿:空列表 = 清除(文本草稿不受影响);字节立即落盘(串行
  /// IO 队列),manifest 变更随防抖整体写盘(flush 前排空文件队列)。
  /// 变更低频(拾取/移除/发送清空),全量重写该会话目录可接受。
  void writeImages(String sessionId, List<PendingImage> images) {
    if (images.isEmpty) {
      final had = _imageDrafts.remove(sessionId);
      if (had == null) return;
      if (!_drafts.containsKey(sessionId)) _order.remove(sessionId);
      _enqueueImageIo(() => _deleteImageDir(sessionId));
      _scheduleFlush();
      return;
    }
    final refs = <DraftImageRef>[
      for (var i = 0; i < images.length; i++)
        DraftImageRef(
          file: '$i.${_extOfMediaType(images[i].mediaType)}',
          mediaType: images[i].mediaType,
          width: images[i].width,
          height: images[i].height,
          name: images[i].name,
        ),
    ];
    _imageDrafts[sessionId] = refs;
    _touch(sessionId);
    _prune();
    final bytes = List<Uint8List>.of(images.map((img) => img.bytes));
    _enqueueImageIo(() => _writeImageFiles(sessionId, refs, bytes));
    _scheduleFlush();
  }

  Future<void> _writeImageFiles(
    String sessionId,
    List<DraftImageRef> refs,
    List<Uint8List> bytes,
  ) async {
    final dir = await _imageDirFor(sessionId, create: true);
    final keep = <String>{};
    for (var i = 0; i < refs.length; i++) {
      keep.add(refs[i].file);
      await File('${dir.path}/${refs[i].file}')
          .writeAsBytes(bytes[i], flush: true);
    }
    // 重写后数量变少:清掉目录里不再被 manifest 引用的残留文件。
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (!keep.contains(name)) {
        try {
          await entity.delete();
        } on Object {
          // 已被并发清理/不存在:忽略。
        }
      }
    }
  }

  Future<void> _deleteImageDir(String sessionId) async {
    final dir = await _imageDirFor(sessionId, create: false);
    try {
      await dir.delete(recursive: true);
    } on PathNotFoundException {
      // 已不存在:即为目标状态。
    }
  }

  /// 装载后的孤儿清扫:删除 manifest 未引用的会话目录与会话目录内未引用
  /// 文件(崩溃窗口可能留下)。fire-and-forget,失败静默。
  void _sweepOrphanImageDirs() {
    _enqueueImageIo(() async {
      final base = await _baseDirectory();
      final root = Directory('${base.path}/draft-images');
      if (!await root.exists()) return;
      await for (final entry in root.list()) {
        if (entry is! Directory) continue;
        final key = entry.uri.pathSegments.where((s) => s.isNotEmpty).last;
        final referenced = _imageDrafts.keys.map(_fsKey).toSet();
        if (!referenced.contains(key)) {
          try {
            await entry.delete(recursive: true);
          } on Object {
            // 忽略:下次装载再清。
          }
          continue;
        }
        final keep = _imageDrafts.entries
            .where((e) => _fsKey(e.key) == key)
            .expand((e) => e.value.map((r) => r.file))
            .toSet();
        await for (final entity in entry.list()) {
          if (entity is! File) continue;
          final name = entity.uri.pathSegments.where((s) => s.isNotEmpty).last;
          if (!keep.contains(name)) {
            try {
              await entity.delete();
            } on Object {
              // 忽略。
            }
          }
        }
      }
    });
  }

  /// 移除并立即落盘(会话删除清理入口;见文件头注释)。文本与图片一并清除。
  void remove(String sessionId) {
    final hadText = _drafts.remove(sessionId) != null;
    final hadImages = _imageDrafts.remove(sessionId) != null;
    if (!hadText && !hadImages) return;
    _order.remove(sessionId);
    if (hadImages) _enqueueImageIo(() => _deleteImageDir(sessionId));
    _flushTimer?.cancel();
    _flushTimer = null;
    _lastPersist = _persist();
  }

  void _touch(String sessionId) {
    _order.remove(sessionId);
    _order[sessionId] = ++_seq;
  }

  /// 条目(文本∪图片)超限 → 按统一 last-write 序淘汰最旧(整条清,
  /// 含图片文件)。
  void _prune() {
    if (_order.length <= maxEntries) return;
    final keys = _order.keys.toList()
      ..sort((a, b) => _order[a]!.compareTo(_order[b]!));
    for (final key in keys.take(_order.length - maxEntries)) {
      _drafts.remove(key);
      final refs = _imageDrafts.remove(key);
      _order.remove(key);
      if (refs != null) _enqueueImageIo(() => _deleteImageDir(key));
    }
  }

  void _scheduleFlush() {
    _flushTimer?.cancel();
    _flushTimer = Timer(debounce, () {
      _flushTimer = null;
      _lastPersist = _persist();
    });
  }

  Future<void> _persist() async {
    try {
      // manifest 引用的文件必须先落盘:排空图片 IO 队列再写索引。
      await _imageIo;
      final f = await _file();
      final encoded = jsonEncode(<String, dynamic>{
        'version': _kDraftsFileVersion,
        'drafts': _drafts,
        'imageDrafts': <String, List<Map<String, dynamic>>>{
          for (final entry in _imageDrafts.entries)
            if (entry.value.isNotEmpty)
              entry.key: [for (final ref in entry.value) ref.toJson()],
        },
      });
      await f.writeAsString(encoded);
    } on Object {
      // 持久化失败静默(下次启动丢草稿可接受)。
    }
  }

  /// 测试钩子:最近一次落盘 future(null = 从未写过;不抛错,_persist 内部
  /// 已吞异常,settled 即写盘完成或已静默失败)。
  @visibleForTesting
  Future<void>? get lastPersistForTest => _lastPersist;

  /// 测试钩子:取消防抖计时器不落盘(widget 测试收尾清 pending timer 用;
  /// 生产代码不调用)。
  @visibleForTesting
  void cancelPendingFlushForTest() {
    _flushTimer?.cancel();
    _flushTimer = null;
  }

  /// 测试钩子:立即冲刷(取消防抖计时器直接落盘;生产代码不调用)。
  @visibleForTesting
  Future<void> flushForTest() async {
    _flushTimer?.cancel();
    _flushTimer = null;
    _lastPersist = _persist();
    await _lastPersist;
  }
}
