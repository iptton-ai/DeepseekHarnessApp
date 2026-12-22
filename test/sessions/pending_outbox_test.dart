import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:singleman/sessions/pending_outbox.dart';

void main() {
  test('enqueues messages in FIFO order and flushes cleanly', () async {
    final outbox = PendingOutbox();
    final sent = <String>[];
    outbox.enqueue(sessionId: 's1', text: 'first');
    outbox.enqueue(sessionId: 's1', text: 'second');
    outbox.enqueue(sessionId: 's2', text: 'other');

    expect(outbox.forSession('s1').length, 2);
    await outbox.flush(
      sender: (sid, text, _, __) async => sent.add('$sid:$text'),
    );
    expect(sent, ['s1:first', 's1:second', 's2:other']);
    expect(outbox.isEmpty, isTrue);
  });

  test('cancel removes queued message before flush', () async {
    final outbox = PendingOutbox();
    final a = outbox.enqueue(sessionId: 's1', text: 'drop me');
    outbox.enqueue(sessionId: 's1', text: 'keep me');
    expect(outbox.cancel(a.id), isTrue);

    final sent = <String>[];
    await outbox.flush(sender: (_, text, __, ___) async => sent.add(text));
    expect(sent, ['keep me']);
  });

  test('failure preserves head message and order for retry', () async {
    final outbox = PendingOutbox();
    outbox.enqueue(sessionId: 's1', text: 'a');
    outbox.enqueue(sessionId: 's1', text: 'b');

    await outbox.flush(
      sender: (_, text, __, ___) async {
        throw StateError('offline');
      },
    );
    expect(outbox.items.length, 2);
    expect(outbox.items.first.lastError, contains('offline'));

    final sent = <String>[];
    await outbox.flush(sender: (_, text, __, ___) async => sent.add(text));
    expect(sent, ['a', 'b']);
    expect(outbox.isEmpty, isTrue);
  });

  test('concurrent flush calls do not duplicate sends', () async {
    final outbox = PendingOutbox();
    outbox.enqueue(sessionId: 's1', text: 'once');
    final gate = Completer<void>();
    var calls = 0;

    final f1 = outbox.flush(
      sender: (_, __, ___, ____) async {
        calls++;
        await gate.future;
      },
    );
    final f2 = outbox.flush(
      sender: (_, __, ___, ____) async {
        calls++;
      },
    );
    gate.complete();
    await Future.wait([f1, f2]);
    expect(calls, 1);
  });
}
