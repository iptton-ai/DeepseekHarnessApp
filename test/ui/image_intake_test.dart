// image_intake 单元测试:MIME 归一(扩展名/声明 type)、xFileToPending
// 的类型拒绝路径。真拾取(ImagePicker 平台通道)不在 widget 测试跑。
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:singleman/sessions/attachments.dart';
import 'package:singleman/ui/image_intake.dart';

/// 最小 PNG(签名 + IHDR 1x1)—— probeImageSize 能识别即够。
final Uint8List _png = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, //
]);

void main() {
  group('normalizeImageMime', () {
    test('扩展名优先:png/jpg/jpeg/webp/gif 四类归一', () {
      expect(normalizeImageMime(path: '/tmp/a.PNG', declaredType: null), 'image/png');
      expect(normalizeImageMime(path: 'b.jpg', declaredType: null), 'image/jpeg');
      expect(normalizeImageMime(path: 'b.JPEG', declaredType: null), 'image/jpeg');
      expect(normalizeImageMime(path: 'c.webp', declaredType: null), 'image/webp');
      expect(normalizeImageMime(path: 'd.gif', declaredType: null), 'image/gif');
    });

    test('扩展名缺席 → 声明 type 兜底(大小写归一)', () {
      expect(
        normalizeImageMime(path: 'content://media/42', declaredType: 'image/jpeg'),
        'image/jpeg',
      );
      expect(
        normalizeImageMime(path: 'content://media/43', declaredType: 'IMAGE/PNG'),
        'image/png',
      );
    });

    test('闭合枚举外拒绝(null):bmp/heic/空', () {
      expect(normalizeImageMime(path: 'x.bmp', declaredType: null), isNull);
      expect(normalizeImageMime(path: 'x.heic', declaredType: null), isNull);
      expect(normalizeImageMime(path: 'noext', declaredType: null), isNull);
      expect(
        normalizeImageMime(path: 'noext', declaredType: 'video/mp4'),
        isNull,
      );
    });
  });

  group('xFileToPending', () {
    test('合法 PNG → PendingImage(尺寸探测 + 文件名)', () {
      // 生产形态:picker 返回真实文件路径(读盘 + 探测)。
      final dir = Directory.systemTemp.createTempSync('intake_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}${Platform.pathSeparator}shot 1.png';
      File(path).writeAsBytesSync(_png);
      final p = xFileToPending(XFile(path, mimeType: 'image/png'));
      expect(p, isNotNull);
      expect(p!.mediaType, 'image/png');
      expect(p.width, 1);
      expect(p.height, 1);
      expect(p.name, 'shot 1.png');
    });

    test('不支持类型 → null(不炸)', () {
      final dir = Directory.systemTemp.createTempSync('intake_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}${Platform.pathSeparator}a.bmp';
      File(path).writeAsBytesSync(_png);
      expect(xFileToPending(XFile(path, mimeType: 'image/bmp')), isNull);
    });

    test('字节非图(探测失败)→ null', () {
      final dir = Directory.systemTemp.createTempSync('intake_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      final path = '${dir.path}${Platform.pathSeparator}a.png';
      File(path).writeAsBytesSync(Uint8List.fromList(List<int>.filled(64, 0x41)));
      expect(xFileToPending(XFile(path, mimeType: 'image/png')), isNull);
    });
  });

  group('ImageIntakeView 契约', () {
    test('假实现可注入(pickFromGallery 返回 programmed)', () async {
      final fake = _FakeIntake(<PendingImage>[
        PendingImage(bytes: _png, mediaType: 'image/png', width: 1, height: 1),
      ]);
      final out = await fake.pickFromGallery();
      expect(out, hasLength(1));
      expect(fake.calls, 1);
    });
  });
}

class _FakeIntake implements ImageIntakeView {
  _FakeIntake(this.programmed);
  final List<PendingImage> programmed;
  int calls = 0;

  @override
  Future<List<PendingImage>> pickFromGallery({int maxImages = 8}) async {
    calls++;
    return programmed;
  }
}
