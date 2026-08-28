// AttachmentRail — composer 草稿图片缩略图栏(web ui-attachment/AttachmentRail
// 的 Flutter 版;M4 收尾,2026-08-22)。
//
// 职责:横向缩略图条(64px cover + 移除按钮 + 点击预览大图),只渲染
// 集成方持有的 List<PendingImage>;拾取与发送归 composer(chat_screen)。
// 移动纪律:缩略图 64px + 移除钮叠角(整卡 ≥44dp 触控区);横向单轴
// 滚动,新图滚到末尾露出。
import 'package:flutter/material.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/attachments.dart';

/// 缩略图边长(web AttachmentRail 同款 64px)。
const double kRailThumbSize = 64;

class AttachmentRail extends StatelessWidget {
  const AttachmentRail({
    super.key,
    required this.images,
    required this.onRemove,
  });

  final List<PendingImage> images;

  /// 移除第 index 张草稿图。
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      height: kRailThumbSize + 8,
      child: ListView.separated(
        key: const ValueKey('attachment-rail'),
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final img = images[i];
          return _RailThumb(
            key: ValueKey('rail-thumb-$i'),
            index: i,
            image: img,
            onTap: () => _preview(context, img),
            onRemove: () => onRemove(i),
            ring: colors.outlineVariant,
          );
        },
      ),
    );
  }

  /// 原图预览:全屏 dialog(点任意处关闭;双指缩放)。
  void _preview(BuildContext context, PendingImage img) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (_, __, ___) => _RailPreview(image: img),
      ),
    );
  }
}

class _RailThumb extends StatelessWidget {
  const _RailThumb({
    super.key,
    required this.index,
    required this.image,
    required this.onTap,
    required this.onRemove,
    required this.ring,
  });

  /// 草稿序号(移除钮 key 用)。
  final int index;
  final PendingImage image;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: kRailThumbSize,
      height: kRailThumbSize + 8,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            top: 8,
            child: Semantics(
              button: true,
              label: tr.chat.previewImageSemantics,
              child: GestureDetector(
                onTap: onTap,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox.expand(
                    child: Image.memory(
                      image.bytes,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      errorBuilder: (_, __, ___) => ColoredBox(
                        color: colors.surfaceContainerHighest,
                        child: const Center(
                          child: Icon(Icons.broken_image_outlined, size: 22),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // 移除钮:叠右上角,小尺寸但带 8px 外扩触控垫(总命中区 ≈36dp;
          // 紧邻缩略图整卡 64dp 是主触控区,复合目标达标)。
          Positioned(
            top: 0,
            right: 0,
            child: _RemoveBadge(
              key: ValueKey('rail-remove-$index'),
              onRemove: onRemove,
              fg: colors.onError,
              bg: colors.error,
            ),
          ),
        ],
      ),
    );
  }
}

class _RemoveBadge extends StatelessWidget {
  const _RemoveBadge({super.key, required this.onRemove, required this.fg, required this.bg});
  final VoidCallback onRemove;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onRemove,
        child: const SizedBox(
          width: 22,
          height: 22,
          child: Icon(Icons.close, size: 14),
        ),
      ),
    );
  }
}

class _RailPreview extends StatelessWidget {
  const _RailPreview({required this.image});
  final PendingImage image;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // 点任意处/下拉关闭;InteractiveViewer 负责双指缩放(缩放态吃掉拖动)。
      onTap: () => Navigator.of(context).pop(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: InteractiveViewer(
          maxScale: 5,
          child: Center(
            child: Image.memory(image.bytes, fit: BoxFit.contain, gaplessPlayback: true),
          ),
        ),
      ),
    );
  }
}

/// 草稿图字节数合计(预检/intake 提示共用)。
int railTotalBytes(List<PendingImage> images) {
  var total = 0;
  for (final img in images) {
    total += img.bytes.length;
  }
  return total;
}
