// parseFileLink 语义表(web file-link.ts 逐条对拍;2026-10-27 文件链接查看)。
// 判定即契约:文件 destination → FileLinkTarget;URL/畸形/锚不合法 → null。
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/ui/file_link.dart';

void main() {
  test('相对/绝对路径与空格、百分号编码', () {
    expect(parseFileLink('README.md')!.path, 'README.md');
    expect(parseFileLink('README.md')!.line, isNull);
    expect(parseFileLink('lib/ui/foo.dart')!.path, 'lib/ui/foo.dart');
    expect(parseFileLink('docs/a b.md')!.path, 'docs/a b.md');
    expect(parseFileLink('/abs/path/x.md')!.path, '/abs/path/x.md');
    expect(parseFileLink('%E4%B8%AD%E6%96%87.md')!.path, '中文.md');
    // Windows 盘符(scheme 规则的例外)。
    expect(parseFileLink(r'C:\src\a.md')!.path, r'C:\src\a.md');
  });

  test('行锚 #L<n> / #L<n>-L<m>', () {
    expect(parseFileLink('lib/ui/a.dart#L24')!.line, 24);
    expect(parseFileLink('lib/ui/a.dart#L24-L30')!.line, 24);
    // 非法锚:0 开头 / 倒序 / 尾巴多余 / 非 L 片段。
    expect(parseFileLink('a.md#L0'), isNull);
    expect(parseFileLink('a.md#L01'), isNull);
    expect(parseFileLink('a.md#L30-L24'), isNull);
    expect(parseFileLink('a.md#L4x'), isNull);
    expect(parseFileLink('a.md#section'), isNull);
  });

  test('URL 与畸形 destination 一律拒绝', () {
    expect(parseFileLink('https://example.com/a.md'), isNull);
    expect(parseFileLink('http://example.com'), isNull);
    expect(parseFileLink('mailto:a@b.c'), isNull);
    expect(parseFileLink('javascript:alert(1)'), isNull);
    expect(parseFileLink('//example.com/a'), isNull);
    expect(parseFileLink('a.md?x=1'), isNull);
    expect(parseFileLink(''), isNull);
    // 畸形百分号转义。
    expect(parseFileLink('%ZZ.md'), isNull);
    // 控制字符。
    expect(parseFileLink('a\tb.md'), isNull);
  });
}
