// ImageIntake — composer 添加图片(W2-C 收尾 + web ui-attachment 对齐)。
//
// 职责:拾取流程编排,不含 UI:
//  1. pickFromGallery():image_picker pickMultipleMedia(federated;桌面为
//     文件对话框,移动为系统相册多选;上限 8 = web AttachmentRail 经验值,
//     超限宿主 imageLimits 也会拒,这里先到先得);
//  2. xFileToPending():XFile → PendingImage(读字节 + 头部尺寸探测 +
//     MIME 归一:扩展名/声明的 type 只认识闭合枚举四类,其余拒绝);
//  3. 预检由集成方经 validateImages(imageLimits 缺席时退化为仅类型检查,
//     服务端权威)。
//
// 不做的事:onPickImages 的 UI 意图上抛在 composer;拾取失败(用户取消 /
// 无权限)返回空列表或抛 ImageIntakeException,由集成方决定静默与否。
import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/attachments.dart';

/// 相册多选上限(先到先得;宿主 maxImagesPerMessage 预检仍在)。
const int kIntakeMaxPicks = 8;

/// 拾取/解码失败(用户取消不算:pick 返回空列表)。
class ImageIntakeException implements Exception {
  const ImageIntakeException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// MIME 归一:扩展名优先(XFile.path 在相册回链上 type 常缺失),
/// 声明 type 兜底;闭合枚举四类之外的输入返回 null。
String? normalizeImageMime({required String path, String? declaredType}) {
  const byExt = <String, String>{
    'png': 'image/png',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'webp': 'image/webp',
    'gif': 'image/gif',
  };
  final dot = path.lastIndexOf('.');
  final ext = dot >= 0 ? path.substring(dot + 1).toLowerCase() : '';
  final fromExt = byExt[ext];
  if (fromExt != null) return fromExt;
  const byType = <String, String>{
    'image/png': 'image/png',
    'image/jpeg': 'image/jpeg',
    'image/webp': 'image/webp',
    'image/gif': 'image/gif',
  };
  if (declaredType != null) {
    final lower = declaredType.toLowerCase();
    if (byType.containsKey(lower)) return byType[lower];
  }
  return null;
}

/// 单文件 → PendingImage;类型不认识/读失败/尺寸探测不出 → null。
PendingImage? xFileToPending(XFile file) {
  final mediaType =
      normalizeImageMime(path: file.path, declaredType: file.mimeType);
  if (mediaType == null) return null;
  final Uint8List bytes;
  try {
    bytes = File(file.path).readAsBytesSync();
  } on Object {
    return null;
  }
  final size = probeImageSize(bytes, mediaType);
  if (size == null) return null;
  return PendingImage(
    bytes: bytes,
    mediaType: mediaType,
    width: size.$1,
    height: size.$2,
    name: _baseName(file.path),
  );
}

String _baseName(String path) {
  final sep = path.lastIndexOf(Platform.pathSeparator);
  final slash = path.lastIndexOf('/');
  final cut = sep > slash ? sep : slash;
  return cut >= 0 ? path.substring(cut + 1) : path;
}

/// 窄视图(composer/widget 测试注入假实现,不碰平台通道)。
abstract class ImageIntakeView {
  /// 拉起系统选择器。空列表 = 用户取消或全部被拒;失败抛 [ImageIntakeException]。
  Future<List<PendingImage>> pickFromGallery(
      {int maxImages = kIntakeMaxPicks});
}

/// 生产实现:image_picker 多选 → 逐文件归一(不认识的类型逐条丢弃,
/// 不炸整批)。
class ImageIntake implements ImageIntakeView {
  const ImageIntake();

  @override
  Future<List<PendingImage>> pickFromGallery(
      {int maxImages = kIntakeMaxPicks}) async {
    final List<XFile> files;
    try {
      files = await ImagePicker().pickMultipleMedia(limit: maxImages);
    } on Object catch (e) {
      throw ImageIntakeException(tr.chat.imagePickerOpenFailed(e));
    }
    return <PendingImage>[
      for (final f in files)
        if (xFileToPending(f) != null) xFileToPending(f)!,
    ];
  }
}
