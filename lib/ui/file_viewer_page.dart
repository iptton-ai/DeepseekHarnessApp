// FileViewerPage — 会话内文本文件查看器(0.2.1 workspaceFiles/read
// 分页只读;web 文件预览的移动对应物)。
//
// 入口(chat_screen._openSessionFile,唯一):
// - 助手消息 markdown 的文件链接([名](<path[#L行锚]>)、<path>);
// - 产出文件行(deliverables)chip。
//
// 行为:
// - 按行分页拉取(不传 limit,页大小以宿主 maxLines 为准);锚点链接
//   (#L24)从锚前若干行开始装载并定位高亮;
// - 顶部「加载更早」/ 底部「加载更多」双向翻页(去重对齐,失败不清空
//   已有内容,SnackBar + 重试;首载失败 = 全屏错误态 + 重试);
// - 每行 = 行号槽 + 可选中正文(monospace,长行折行);锚点行底色高亮;
// - AppBar 动作:复制已加载全文 / 刷新。
//
// 纪律:零平台通道;网络失败可见可重试(retry_toast 同哲学);空文件
// 有占位;页大小永远是服务端权威(lines 字段),客户端不猜 maxLines。
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/sessions/workspace_file_reader.dart';

/// 锚点链接(#L<n>)起装的回看行数:锚点不必顶在屏幕第一行。
const int kFileAnchorContextLines = 15;

/// 行号槽宽度(≥5 位行号;等宽槽避免行文本左缘抖动)。
const double kFileGutterWidth = 56;

/// 预置滚动位置估算用的单行高度(monospace 13 × height 1.45 的近似;
/// 只用于锚点首跳的粗定位,精确对齐由锚行 ensureVisible 修正)。
const double kFileRowExtentEstimate = 20.0;

/// 会话内文本文件查看页。
class FileViewerPage extends StatefulWidget {
  const FileViewerPage({
    super.key,
    required this.reader,
    required this.sessionId,
    required this.path,
    this.initialLine,
  });

  final WorkspaceFileReadView reader;
  final String sessionId;

  /// 文件路径(相对会话工作区根,或宿主绝对路径;wire 原样)。
  final String path;

  /// 行锚(#L<n> 的起始行);null = 从文件头装载。
  final int? initialLine;

  @override
  State<FileViewerPage> createState() => _FileViewerPageState();
}

class _FileViewerPageState extends State<FileViewerPage> {
  final ScrollController _controller = ScrollController();

  /// 行号槽右对齐用的锚行 GlobalKey(ensureVisible 修正跳转)。
  final GlobalKey _anchorKey = GlobalKey();

  /// 已装载行(_texts[i] 的行号 = _head + i)。
  int _head = 1;
  List<String> _texts = const <String>[];
  bool _eof = false;
  String? _absolutePath;
  int? _bytes;

  /// 首载进行中(整页 spinner)。
  bool _loading = true;

  /// 翻页进行中(按钮内 spinner,防重入)。
  bool _appending = false;
  bool _prepending = false;

  /// 首载失败(全屏错误态;翻页失败不清内容,走 SnackBar)。
  Object? _initialError;

  /// 服务端观测页大小(首响应 lines;「加载更早」的步长)。
  int _pageSize = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_initialLoad());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _title {
    final p = widget.path;
    final i = p.lastIndexOf('/');
    final j = p.lastIndexOf('\\');
    final k = math.max(i, j);
    return k >= 0 ? p.substring(k + 1) : p;
  }

  /// 路径条文本:绝对路径(缺省回落原样)+ 文件大小(stat 可报时)。
  String get _stripText {
    final base =
        _absolutePath?.isNotEmpty == true ? _absolutePath! : widget.path;
    final size = _bytes;
    if (size == null || size < 0) return base;
    return '$base  ·  ${_formatBytes(size)}';
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
    }
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }

  // ── 装载 ──────────────────────────────────────────────────────

  Future<void> _initialLoad() async {
    setState(() {
      _loading = true;
      _initialError = null;
    });
    final anchor = widget.initialLine;
    final offset = anchor == null
        ? 1
        : math.max(1, anchor - kFileAnchorContextLines);
    try {
      final page = await widget.reader.readPage(
        sessionId: widget.sessionId,
        path: widget.path,
        offset: offset,
      );
      if (!mounted) return;
      setState(() {
        _head = page.offset;
        _texts = page.splitLines();
        _eof = page.eof;
        _absolutePath = page.absolutePath;
        _bytes = page.bytes;
        _pageSize = math.max(_pageSize, page.lines);
        _loading = false;
      });
      if (anchor != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToAnchor());
      }
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _initialError = e;
        _loading = false;
      });
    }
  }

  /// 底部追加下一页(offset = 已装载末行 + 1;不传 limit,页大小服务端定)。
  Future<void> _loadMore() async {
    if (_appending || _eof || _texts.isEmpty) return;
    setState(() => _appending = true);
    final next = _head + _texts.length;
    try {
      final page = await widget.reader.readPage(
        sessionId: widget.sessionId,
        path: widget.path,
        offset: next,
      );
      if (!mounted) return;
      setState(() {
        if (page.offset == next || _texts.isEmpty) {
          _texts = [..._texts, ...page.splitLines()];
          if (_texts.isEmpty) _head = page.offset;
        } else if (page.offset > _head) {
          // 重叠/乱序防御:切掉与本窗重叠的前缀再接(理论不达)。
          final drop = math.max(0, next - page.offset);
          final lines = page.splitLines();
          _texts = [
            ..._texts,
            ...lines.skip(math.min(drop, lines.length)),
          ];
        }
        _eof = page.eof;
        _pageSize = math.max(_pageSize, page.lines);
        _appending = false;
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _appending = false);
      _showPagingError(e, _loadMore);
    }
  }

  /// 顶部前插更早一页:步长 = 观测页大小,limit 精确取回 [head) 区间
  /// (≤ 页大小 ≤ 宿主 maxLines,不会触发 bad-request)。
  Future<void> _loadEarlier() async {
    if (_prepending || _head <= 1) return;
    setState(() => _prepending = true);
    final stride = _pageSize > 0 ? _pageSize : kFileAnchorContextLines * 2;
    final newOffset = math.max(1, _head - stride);
    final want = _head - newOffset;
    final keepBottom = _head;
    var inserted = 0;
    try {
      final page = await widget.reader.readPage(
        sessionId: widget.sessionId,
        path: widget.path,
        offset: newOffset,
        limit: want,
      );
      if (!mounted) return;
      setState(() {
        final lines = page.splitLines();
        // 只保留 < 旧头的部分(与既有窗口重叠防御)。
        var end = lines.length;
        while (end > 0 && newOffset + end > keepBottom) {
          end -= 1;
        }
        final kept = lines.sublist(0, end);
        if (kept.isNotEmpty) {
          _head = newOffset;
          _texts = [...kept, ..._texts];
          inserted = kept.length;
        }
        _prepending = false;
      });
      _stabilizeAfterPrepend(inserted);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _prepending = false);
      _showPagingError(e, _loadEarlier);
    }
  }

  /// 前插后的视觉稳定:非顶部时按插入行数补偿滚动(估算,行折行使
  /// 补偿近似;顶部则留在新头)。
  void _stabilizeAfterPrepend(int inserted) {
    if (!_controller.hasClients || inserted <= 0) return;
    final atTop = _controller.offset <= 1;
    if (atTop) return;
    final target = _controller.offset + inserted * kFileRowExtentEstimate;
    _controller.jumpTo(
      target.clamp(0.0, _controller.position.maxScrollExtent),
    );
  }

  /// 首跳定位:先粗跳(估算行高 × 行差),落地后锚行已入构建缓存
  /// (cacheExtent 放大),再 ensureVisible 精修。两段都在帧后执行。
  void _jumpToAnchor() {
    final anchor = widget.initialLine;
    if (anchor == null || !_controller.hasClients) return;
    final index = anchor - _head;
    if (index < 0 || index >= _texts.length) return;
    if (_anchorKey.currentContext != null) {
      Scrollable.ensureVisible(_anchorKey.currentContext!, alignment: 0.2);
      return;
    }
    final target = index * kFileRowExtentEstimate;
    _controller.jumpTo(
      target.clamp(0.0, _controller.position.maxScrollExtent),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _anchorKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(ctx, alignment: 0.2);
      }
    });
  }

  void _showPagingError(Object e, Future<void> Function() retry) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 3),
        content: Text(tr.chat.fileLoadFailed(e)),
        action: SnackBarAction(label: tr.chat.retryAction, onPressed: () {
          unawaited(retry().catchError((Object _) {}));
        }),
      ));
  }

  Future<void> _copyAll() async {
    await Clipboard.setData(ClipboardData(text: _texts.join('\n')));
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        key: const ValueKey('file-copied-toast'),
        duration: const Duration(milliseconds: 1500),
        content: Text(tr.chat.fileCopiedToast),
      ));
  }

  // ── 渲染 ──────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_title, key: const ValueKey('file-viewer-title')),
        actions: [
          IconButton(
            key: const ValueKey('file-copy'),
            tooltip: tr.chat.fileCopyTooltip,
            onPressed: _texts.isEmpty ? null : _copyAll,
            icon: const Icon(Icons.copy, size: 20),
          ),
          IconButton(
            key: const ValueKey('file-reload'),
            tooltip: tr.chat.fileReloadTooltip,
            onPressed: _loading ? null : () => unawaited(_initialLoad()),
            icon: const Icon(Icons.refresh, size: 22),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              key: ValueKey('file-loading'),
              child: CircularProgressIndicator(),
            )
          : _initialError != null
              ? _errorView(context, colors)
              : _contentView(context, colors),
    );
  }

  Widget _errorView(BuildContext context, ColorScheme colors) {
    return Center(
      key: const ValueKey('file-error'),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 36, color: colors.error),
            const SizedBox(height: 12),
            Text(
              tr.chat.fileLoadFailed(_initialError!),
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              key: const ValueKey('file-retry'),
              onPressed: () => unawaited(_initialLoad()),
              icon: const Icon(Icons.refresh, size: 16),
              label: Text(tr.chat.retryAction),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contentView(BuildContext context, ColorScheme colors) {
    if (_texts.isEmpty) {
      return Center(
        key: const ValueKey('file-empty'),
        child: Text(
          tr.chat.fileEmptyLabel,
          style: TextStyle(color: colors.outline, fontSize: 13),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 完整路径条(标题只放 basename;绝对路径给上下文)。
        Material(
          color: colors.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: Text(
              _stripText,
              key: const ValueKey('file-path-strip'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: colors.outline,
              ),
            ),
          ),
        ),
        if (_head > 1)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Center(
              child: _pagingButton(
                key: const ValueKey('file-load-earlier'),
                label: tr.chat.fileLoadEarlier,
                busy: _prepending,
                onPressed: _loadEarlier,
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            controller: _controller,
            cacheExtent: 4000,
            padding: const EdgeInsets.only(top: 4, bottom: 12),
            itemCount: _texts.length,
            itemBuilder: (context, i) => _lineRow(context, colors, i),
          ),
        ),
        if (!_eof)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Center(
              child: _pagingButton(
                key: const ValueKey('file-load-more'),
                label: tr.chat.fileLoadMore,
                busy: _appending,
                onPressed: _loadMore,
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: Text(
              tr.chat.fileEofLabel,
              key: const ValueKey('file-eof'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: colors.outline),
            ),
          ),
      ],
    );
  }

  Widget _pagingButton({
    required Key key,
    required String label,
    required bool busy,
    required Future<void> Function() onPressed,
  }) {
    return TextButton.icon(
      key: key,
      onPressed: busy ? null : () => unawaited(onPressed()),
      icon: busy
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.expand_more, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _lineRow(BuildContext context, ColorScheme colors, int i) {
    final lineNo = _head + i;
    final isAnchor = lineNo == widget.initialLine;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: kFileGutterWidth,
            child: Text(
              '$lineNo',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                height: 1.7,
                color: colors.outline.withValues(alpha: .8),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SelectableText(
              _texts[i],
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.45,
                color: colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
    if (!isAnchor) {
      return Container(
        key: ValueKey('file-line-' + lineNo.toString()),
        color: colors.surface,
        child: row,
      );
    }
    return Container(
      key: const ValueKey('file-anchor-line'),
      color: colors.primaryContainer.withValues(alpha: .4),
      child: row,
    );
  }
}
