// alpha_wire 解码器单测 —— 钉 dsh 0.3.0-rc.2 的 session/control 投影帧形状
// (0.2.2-alpha.2 起「一帧多键」:`{type:'projection', sessionId, seq,
// changes:[{key, val}]}`),并保留 0.2.1 单键旧形状的回退。
import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/connection/alpha_wire.dart';

void main() {
  group('decodeAlphaControl · projection', () {
    test('0.3.0 形状:changes 数组逐项解出(key/val),seq 取整', () {
      final frame = decodeAlphaControl(<String, dynamic>{
        'type': 'projection',
        'sessionId': 's1',
        'seq': 42,
        'changes': <dynamic>[
          <String, dynamic>{'key': 'title', 'val': '标题'},
          <String, dynamic>{
            'key': 'inbox',
            'val': <String, dynamic>{'next-turn': <dynamic>[], 'next-step': <dynamic>[]},
          },
          <String, dynamic>{'key': 'contextPressure', 'val': null},
        ],
      });
      expect(frame, isA<AlphaControlProjection>());
      final p = frame! as AlphaControlProjection;
      expect(p.sessionId, 's1');
      expect(p.seq, 42);
      expect(p.changes.map((c) => c.key).toList(), <String>['title', 'inbox', 'contextPressure']);
      expect(p.changes[0].value, '标题');
      expect((p.changes[1].value as Map)['next-turn'], <dynamic>[]);
      expect(p.changes[2].value, isNull, reason: 'val:null 是合法值(键被清空)');
    });

    test('空 changes = 合法 no-op 帧(不是畸形帧)', () {
      final frame = decodeAlphaControl(<String, dynamic>{
        'type': 'projection',
        'sessionId': 's1',
        'seq': 7,
        'changes': <dynamic>[],
      });
      expect(frame, isA<AlphaControlProjection>());
      expect((frame! as AlphaControlProjection).changes, isEmpty);
    });

    test('畸形条目跳过(缺 key / 非对象);全畸形 = 空帧', () {
      final frame = decodeAlphaControl(<String, dynamic>{
        'type': 'projection',
        'sessionId': 's1',
        'seq': 7,
        'changes': <dynamic>[
          <String, dynamic>{'val': 'no-key'},
          'not-an-object',
          <String, dynamic>{'key': 'ok', 'val': 1},
        ],
      });
      final p = frame! as AlphaControlProjection;
      expect(p.changes.map((c) => c.key).toList(), <String>['ok']);
    });

    test('0.2.1 旧形状(key/value 单键)回退成单元素 changes', () {
      final frame = decodeAlphaControl(<String, dynamic>{
        'type': 'projection',
        'sessionId': 's1',
        'key': 'title',
        'value': '旧标题',
        'seq': 5,
      });
      final p = frame! as AlphaControlProjection;
      expect(p.seq, 5);
      expect(p.changes, hasLength(1));
      expect(p.changes.single.key, 'title');
      expect(p.changes.single.value, '旧标题');
    });

    test('新形状优先:同时带 changes 与旧键时只认 changes', () {
      final frame = decodeAlphaControl(<String, dynamic>{
        'type': 'projection',
        'sessionId': 's1',
        'seq': 9,
        'key': 'legacy',
        'value': 'x',
        'changes': <dynamic>[
          <String, dynamic>{'key': 'a', 'val': 1},
        ],
      });
      expect((frame! as AlphaControlProjection).changes.single.key, 'a');
    });

    test('缺 sessionId / seq / 既无 changes 也无 key → 畸形帧(null)', () {
      expect(decodeAlphaControl(<String, dynamic>{'type': 'projection', 'seq': 1, 'changes': <dynamic>[]}), isNull);
      expect(decodeAlphaControl(<String, dynamic>{'type': 'projection', 'sessionId': 's', 'changes': <dynamic>[]}), isNull);
      expect(decodeAlphaControl(<String, dynamic>{'type': 'projection', 'sessionId': 's', 'seq': 1}), isNull);
      expect(decodeAlphaControl('not-a-map'), isNull);
    });
  });
}
