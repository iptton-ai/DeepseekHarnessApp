// WorkspaceFileReader — 会话工作区文本文件只读下行域(dsh 0.2.1
// workspaceFiles/* 家族的 read 端点;web 文件预览的移动对应物)。
//
// 契约(codegen 快照 api-workspace-files.json,typert runtime 冻结):
// - POST /api/workspaceFiles/read,args 平铺:
//   {path, range:{offset?, limit?}, workspaceFileScopeId}
//   · workspaceFileScopeId = 会话 id(宿主据此解析相对路径的根,
//     相对路径按会话工作区根解析,绝对路径原样);
//   · range.offset = 1-based 起始行(缺省 1);limit 缺省 = 宿主配置
//     maxLines,超出即网关 bad-request —— 客户端不传 limit,页大小
//     以服务端为准(响应 lines 即本页实际行数,可作翻页步长);
// - 值形状 WorkspaceFileText:{offset, text, lines, eof, absolutePath,
//   version, bytes?}:text = 本页各行以 \n 相接、末行无终止符;
//   lines = 本页行数(0 = offset 已越过文件末行;此时 text 为空);
//   eof = 本页含文件最后一行;bytes = 完整文件字节大小(可缺省);
// - 非 UTF-8 文件 read 失败(not-text),按 RpcBusinessError 抛出,
//   UI 呈现错误 + 重试;二进制不走本域(web 同款边界)。
//
// 纪律:纯 Dart,只依赖 ApiClient,一个 unary RPC;无缓存(查看器
// 每页现拉,version/bytes 随页携带供后续刷新判断)。
import 'package:singleman/connection/api_client.dart';

/// 一页文本(workspaceFiles/read 值形状的面向对象投影)。
class WorkspaceFilePage {
  const WorkspaceFilePage({
    required this.offset,
    required this.text,
    required this.lines,
    required this.eof,
    required this.absolutePath,
    required this.version,
    this.bytes,
  });

  /// 本页起始行(1-based,如请求)。
  final int offset;

  /// 本页文本(各行以 \n 相接,末行无终止符)。
  final String text;

  /// 本页行数(0 = offset 越过文件末行)。
  final int lines;

  /// 本页是否包含文件最后一行。
  final bool eof;

  /// 宿主执行世界里的绝对路径(symlink 已解析)。
  final String absolutePath;

  /// 宿主侧新鲜度令牌(不透明)。
  final String version;

  /// 完整文件字节大小(后端可缺省)。
  final int? bytes;

  /// 本页拆成行(lines 权威:0 行页 text 为空但不是「一行空行」)。
  List<String> splitLines() {
    if (lines <= 0) return const <String>[];
    final parts = text.split('\n');
    // 宿主保证 text 恰为 lines 行;防御空串 split 的 [''] 形状。
    if (parts.length == 1 && parts[0].isEmpty && lines == 1) return parts;
    return parts;
  }

  factory WorkspaceFilePage.fromJson(Map<String, dynamic> json) {
    return WorkspaceFilePage(
      offset: (json['offset'] as num?)?.toInt() ?? 1,
      text: json['text'] as String? ?? '',
      lines: (json['lines'] as num?)?.toInt() ?? 0,
      eof: json['eof'] == true,
      absolutePath: json['absolutePath'] as String? ?? '',
      version: json['version'] as String? ?? '',
      bytes: (json['bytes'] as num?)?.toInt(),
    );
  }
}

/// UI 依赖的窄视图(widget 测试注入假实现,不碰 HTTP)。
abstract class WorkspaceFileReadView {
  /// 拉取 [path] 的第 [offset] 行起的一页(页大小由服务端定,[limit]
  /// 仅在确知不超过宿主 maxLines 时传入)。
  Future<WorkspaceFilePage> readPage({
    required String sessionId,
    required String path,
    int offset = 1,
    int? limit,
  });
}

class WorkspaceFileReader implements WorkspaceFileReadView {
  WorkspaceFileReader({required this.api});

  final ApiClient api;

  @override
  Future<WorkspaceFilePage> readPage({
    required String sessionId,
    required String path,
    int offset = 1,
    int? limit,
  }) {
    // 'workspaceFiles/read' 为斜杠端点直连名(不在生成 RpcMethods 里,
    // 快照 manifest 在册);args 平铺 = typert wire 参数名逐字上 wire。
    return api.call(
      'workspaceFiles/read',
      <String, dynamic>{
        'path': path,
        'range': <String, dynamic>{
          'offset': offset,
          if (limit != null) 'limit': limit,
        },
        'workspaceFileScopeId': sessionId,
      },
      parse: WorkspaceFilePage.fromJson,
    );
  }
}
