// 图片引用提取。活体形状 2026-09-10 实锤(dsh session-format v0 校验器 +
// llm ContentBlockMap):user/message data 即消息对象 {id,role,content,
// source},image 块 = {type:'image', attachment:{attachmentId,mediaType,
// bytes,width,height,name?,originalDimensions?}} —— 引用字段在嵌套
// attachment 对象里。历史平铺形状是 fixture 误形,仅作旧假主机兜底。
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

SessionEvent _evt(int seq, String type, Map<String, dynamic> data) {
  return SessionEvent.fromJson(<String, dynamic>{
    'type': type, 'seq': seq, 'time': 1786760000000 + seq, 'data': data,
  });
}

void main() {
  test('user/message 嵌套 attachment 图片块(活体形状)→ ChatNodeUser.images 填充', () {
    final nodes = extractNodes([eventInput(_evt(1, 'user/message', {
      'id': 'msg-1',
      'role': 'user',
      'content': [
        {'type': 'text', 'text': '看这张图'},
        {
          'type': 'image',
          'attachment': {
            'attachmentId': 'att-1',
            'mediaType': 'image/png',
            'bytes': 1200,
            'width': 800,
            'height': 600,
            'name': 'shot.png',
            'originalDimensions': {'width': 1600, 'height': 1200},
          },
        },
      ],
      'source': {'kind': 'user'},
    }))]);
    final user = nodes.whereType<ChatNodeUser>().single;
    expect(user.text, '看这张图');
    expect(user.images, hasLength(1));
    expect(user.images!.first.attachmentId, 'att-1');
    expect(user.images!.first.mediaType, 'image/png');
    expect(user.images!.first.bytes, 1200);
    expect(user.images!.first.width, 800);
    expect(user.images!.first.height, 600);
    expect(user.images!.first.name, 'shot.png');
  });

  test('嵌套 attachment 缺关键字段被跳过(不猜)', () {
    final nodes = extractNodes([eventInput(_evt(2, 'user/message', {
      'content': [
        {'type': 'text', 'text': 'x'},
        {
          'type': 'image',
          'attachment': {'attachmentId': 'att-2'}, // 缺 mediaType/尺寸
        },
      ],
      'source': {'kind': 'user'},
    }))]);
    final user = nodes.whereType<ChatNodeUser>().single;
    expect(user.images, isNull);
  });

  test('file 块(嵌套引用无图片字段)不误当图片', () {
    final nodes = extractNodes([eventInput(_evt(3, 'user/message', {
      'content': [
        {'type': 'text', 'text': 'x'},
        {
          'type': 'file',
          'attachment': {'attachmentId': 'file-1', 'name': 'a.pdf', 'bytes': 9},
        },
      ],
      'source': {'kind': 'user'},
    }))]);
    expect(nodes.whereType<ChatNodeUser>().single.images, isNull);
  });

  test('纯图消息(无文本,嵌套形状)也产节点', () {
    final nodes = extractNodes([eventInput(_evt(4, 'user/message', {
      'content': [
        {
          'type': 'image',
          'attachment': {
            'attachmentId': 'a',
            'mediaType': 'image/jpeg',
            'bytes': 10,
            'width': 1,
            'height': 1,
          },
        },
      ],
      'source': {'kind': 'user'},
    }))]);
    expect(nodes.whereType<ChatNodeUser>().single.images, hasLength(1));
  });

  test('assistant/message content 内嵌套图片块也能提取', () {
    final nodes = extractNodes([eventInput(_evt(5, 'assistant/message', {
      'content': [
        {'type': 'text', 'text': '分析如下'},
        {
          'type': 'image',
          'attachment': {
            'attachmentId': 'b',
            'mediaType': 'image/png',
            'bytes': 9,
            'width': 2,
            'height': 2,
          },
        },
      ],
    }))]);
    final asst = nodes.whereType<ChatNodeAssistant>().single;
    expect(asst.images, hasLength(1));
    expect(asst.images!.first.mediaType, 'image/png');
  });

  test('平铺形状(历史 fixture 误形)仍兼容 —— 旧假主机兜底', () {
    final nodes = extractNodes([eventInput(_evt(6, 'user/message', {
      'content': [
        {'type': 'text', 'text': 'x'},
        {
          'type': 'image',
          'attachmentId': 'flat-1',
          'mediaType': 'image/png',
          'bytes': 1200,
          'width': 800,
          'height': 600,
          'name': 'shot.png',
        },
      ],
      'source': {'kind': 'user'},
    }))]);
    final user = nodes.whereType<ChatNodeUser>().single;
    expect(user.images, hasLength(1));
    expect(user.images!.first.attachmentId, 'flat-1');
  });

  test('data.images 数组兜底形状仍兼容', () {
    final nodes = extractNodes([eventInput(_evt(7, 'assistant/message', {
      'content': [
        {'type': 'text', 'text': '分析如下'},
      ],
      'images': [
        {'attachmentId': 'b', 'mediaType': 'image/png', 'bytes': 9, 'width': 2, 'height': 2},
      ],
    }))]);
    final asst = nodes.whereType<ChatNodeAssistant>().single;
    expect(asst.images, hasLength(1));
    expect(asst.images!.first.mediaType, 'image/png');
  });
}
