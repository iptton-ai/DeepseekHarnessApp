import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/event_nodes.dart';
import 'package:singleman/wire/generated/wire_generated.dart';

SessionEvent _ev(int seq, String type, dynamic data) => SessionEvent(
  type: type, seq: seq, time: 1786723605000 + seq.toDouble(), data: data);

void main() {
  test('live tool/result image parses into ChatNodeTool.images', () {
    final data = {
      'turn': 1, 'step': 2,
      'message': {
        'source': {'kind': 'tool', 'callId': 'call_x'},
        'content': [
          {
            'type': 'tool-result', 'toolCallId': 'call_x', 'isError': false,
            'content': [
              {'type': 'text', 'text': '<path>/tmp/probe.png</path>'},
              {'type': 'image', 'attachment': {
                'attachmentId': 'sha256:c414', 'mediaType': 'image/png',
                'bytes': 70, 'width': 1, 'height': 1, 'name': 'probe.png'}},
            ],
          },
        ],
        'role': 'user', 'id': 'd08e',
      },
      'meta': {'path': '/tmp/probe.png'},
    };
    final call = {
      'turn': 1, 'step': 2,
      'message': {
        'source': {'kind': 'tool', 'callId': 'call_x'},
        'content': [
          {'type': 'tool-call', 'id': 'call_x', 'name': 'read_image',
           'arguments': '{"file_path":"/tmp/probe.png"}'},
        ],
        'role': 'user', 'id': 'a',
      },
    };
    final nodes = extractNodes([
      EventNodeInput(_ev(23, 'tool/call', call)),
      EventNodeInput(_ev(24, 'tool/result', data)),
    ]);
    final tools = nodes.whereType<ChatNodeTool>().toList();
    expect(tools, isNotEmpty);
    expect(tools.first.images, isNotEmpty, reason: 'tool card must carry image ref');
    expect(tools.first.images.first.attachmentId, 'sha256:c414');
  });
}
