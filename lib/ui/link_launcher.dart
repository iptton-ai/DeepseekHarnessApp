// LinkLauncher — 消息 markdown 链接外开助手(对齐 web render.tsx 的
// sanitizeUrl 语义):协议白名单 http/https/mailto,其余(javascript:/data:/
// file:/自定义 scheme)一律拒绝;外开失败(无浏览器/平台不支持)自动降级
// 复制到剪贴板,由调用方 toast/snackbar 提示。
//
// 文件链接分流(2026-10-27):destination 指向宿主工作区文件的链接
// (相对/绝对路径 + 可选 #L24 行锚,web file-link.ts 同款判定)不外开,
// 交给 [openFile] 回调进应用内文件查看器 —— 移动端没有「打开宿主路径」
// 的外部语义,路径不是 URL。
//
// 启动函数顶层可替换(测试注入 fake,不碰平台通道)。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:singleman/l10n/tr.dart';
import 'package:singleman/ui/file_link.dart';
import 'package:url_launcher/url_launcher.dart';

/// 白名单协议(小写;对齐 web render.tsx SAFE_PROTOCOLS)。
const Set<String> kSafeLinkSchemes = {'http', 'https', 'mailto'};

/// 协议白名单校验:null/空/非白名单 scheme → false。
bool isSafeExternalLink(String? url) {
  if (url == null || url.isEmpty) return false;
  final scheme = Uri.tryParse(url)?.scheme.toLowerCase();
  return scheme != null && kSafeLinkSchemes.contains(scheme);
}

/// 平台外开实现(url_launcher externalApplication);测试可替换为 fake。
Future<bool> Function(String url) urlLauncherImpl = (url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

typedef LinkOpenResult = ({bool opened, bool copied, String message});

/// 文件链接打开回调:[FileLinkTarget.path](相对会话工作区根或绝对)+
/// 行锚(无锚 null)。由调用方进应用内文件查看器。
typedef OpenFileLink = void Function(String path, int? line);

/// 打开外部链接的唯一入口:
/// 1. 非白名单协议 → 拒绝(提示不支持),不动剪贴板;
/// 2. 白名单 → 外开;成功即返回;
/// 3. 外开失败 → 复制到剪贴板兜底(web 无此降级,移动端无浏览器场景需要)。
Future<LinkOpenResult> openExternalLink(String? url) async {
  if (!isSafeExternalLink(url)) {
    return (opened: false, copied: false, message: tr.chat.unsupportedLinkMessage);
  }
  final target = url!;
  try {
    if (await urlLauncherImpl(target)) {
      return (opened: true, copied: false, message: '');
    }
  } on Object {
    // 平台通道异常走复制兜底。
  }
  await Clipboard.setData(ClipboardData(text: target));
  return (opened: false, copied: true, message: tr.chat.linkCopiedFallback);
}

/// markdown 链接统一外开入口(SnackBar 反馈版,消息气泡两处渲染路径
/// 共用):拒绝/降级提示 2s;成功静默。
///
/// [openFile] 非空时先做文件链接判定(parseFileLink):命中即回调并
/// 返回(绝不把路径当 URL 外开);判定为 URL 才走协议白名单。
Future<void> openMarkdownLink(
  BuildContext context,
  String? href, {
  OpenFileLink? openFile,
}) async {
  if (openFile != null && href != null && href.isNotEmpty) {
    final target = parseFileLink(href);
    if (target != null) {
      openFile(target.path, target.line);
      return;
    }
  }
  final result = await openExternalLink(href);
  if (result.message.isEmpty) return;
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      key: const ValueKey('link-open-toast'),
      duration: const Duration(seconds: 2),
      content: Text(result.message),
    ));
}
