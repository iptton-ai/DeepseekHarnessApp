// WorkspaceFileReader 对拍(FakeDshHost 镜像真路由形状):
// - args 平铺 {path, range, workspaceFileScopeId}(typert wire 参数名逐字);
// - 值形状 WorkspaceFileText 解析 + splitLines(lines 权威);
// - 业务错误(not-text 等)原样折 RpcBusinessError。
// 末尾 \n = 终止最后一行,不产空行(宿主语义,假主机同款)。
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/api_client.dart';
import 'package:singleman/sessions/workspace_file_reader.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

import '../helpers/fake_dsh_host.dart';

void main() {
  late FakeDshHost host;
  late ApiClient client;
  late WorkspaceFileReader reader;

  setUp(() async {
    host = await FakeDshHost.start();
    client = ApiClient(baseUri: host.baseUri);
    reader = WorkspaceFileReader(api: client);
  });

  tearDown(() async {
    client.dispose();
    await host.stop();
  });

  test('args 平铺上 wire;默认页大小读回(不传 limit)', () async {
    host.workspaceFiles['sess-1'] = {
      'docs/a.txt': 'l1\nl2\nl3\nl4\nl5\n',
    };
    final page = await reader.readPage(
      sessionId: 'sess-1',
      path: 'docs/a.txt',
      offset: 3,
    );
    expect(host.workspaceFileReadCalls, 1);
    expect(host.lastWorkspaceFileArgs, <String, dynamic>{
      'path': 'docs/a.txt',
      'range': <String, dynamic>{'offset': 3},
      'workspaceFileScopeId': 'sess-1',
    });
    expect(page.offset, 3);
    expect(page.lines, 2); // 假主机页大小 2。
    expect(page.eof, isFalse);
    expect(page.text, 'l3\nl4');
    expect(page.splitLines(), ['l3', 'l4']);
    expect(page.absolutePath, '/fake/ws/docs/a.txt');
    expect(page.bytes, 'l1\nl2\nl3\nl4\nl5\n'.length);
  });

  test('eof 页与显式 limit', () async {
    host.workspaceFiles['s'] = {'f.md': 'a\nb\nc'};
    final last = await reader.readPage(sessionId: 's', path: 'f.md', offset: 3);
    expect(last.text, 'c');
    expect(last.lines, 1);
    expect(last.eof, isTrue);
    expect(last.splitLines(), ['c']);

    final limited = await reader.readPage(
      sessionId: 's',
      path: 'f.md',
      offset: 1,
      limit: 1,
    );
    expect(host.lastWorkspaceFileArgs!['range'], {
      'offset': 1,
      'limit': 1,
    });
    expect(limited.splitLines(), ['a']);
  });

  test('末尾换行不产空行;越过末行 = 0 行空页 + eof', () async {
    host.workspaceFiles['s'] = {'f.md': 'a\nb\n'};
    final page = await reader.readPage(sessionId: 's', path: 'f.md');
    expect(page.splitLines(), ['a', 'b']);
    expect(page.eof, isTrue);

    final past = await reader.readPage(sessionId: 's', path: 'f.md', offset: 9);
    expect(past.lines, 0);
    expect(past.text, '');
    expect(past.eof, isTrue);
    expect(past.splitLines(), isEmpty);
  });

  test('业务错误(not-text 等)折 RpcBusinessError', () async {
    host.workspaceFiles['s'] = {'bin.dat': '\u0000\u0001'};
    host.failNextWorkspaceFileRead = {'code': 'bad-request', 'message': 'not-text'};
    await expectLater(
      reader.readPage(sessionId: 's', path: 'bin.dat'),
      throwsA(isA<RpcBusinessError>()
          .having((e) => e.error, 'error', isA<RpcErrorBadRequest>())),
    );
  });
}
