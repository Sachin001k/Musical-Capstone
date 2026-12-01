import 'package:flutter_test/flutter_test.dart';
import 'package:musical_capstone/core/storage/key_value_store.dart';
import 'package:musical_capstone/core/sync/outbox.dart';

import '../helpers/fakes.dart';

void main() {
  late InMemoryKeyValueStore store;
  late RecordingRemoteSink sink;
  late Outbox outbox;
  var tick = 0;

  setUp(() {
    store = InMemoryKeyValueStore();
    sink = RecordingRemoteSink();
    outbox = Outbox(
      store,
      sink,
      clock: () => DateTime(2026, 1, 1, 0, 0, tick++),
      flushOnEnqueue: false,
    );
  });

  test(
    'sends items in the order they were created, then clears them',
    () async {
      await outbox.enqueue('feedback', OutboxOp.insert, {'n': 1});
      await outbox.enqueue('feedback', OutboxOp.insert, {'n': 2});

      expect(await outbox.flush(), 2);
      expect(sink.sent.map((i) => i.payload['n']), [1, 2]);
      expect(outbox.pending, isEmpty);
    },
  );

  test('keeps unsent items when the network fails midway', () async {
    await outbox.enqueue('feedback', OutboxOp.insert, {'n': 1});
    await outbox.enqueue('feedback', OutboxOp.insert, {'n': 2});
    sink.failOnCall = 1;

    expect(await outbox.flush(), 1);
    expect(outbox.pending.single.payload['n'], 2);
  });

  test('does nothing when no backend is available', () async {
    sink.available = false;
    await outbox.enqueue('feedback', OutboxOp.insert, {'n': 1});

    expect(await outbox.flush(), 0);
    expect(outbox.pending, hasLength(1));
  });

  test(
    'demo mode (no backend) queues nothing, so demo data never reaches production',
    () async {
      final demo = Outbox(InMemoryKeyValueStore(), NoopRemoteSink());
      await demo.enqueue('feedback', OutboxOp.insert, {'n': 1});
      expect(demo.pending, isEmpty);
    },
  );

  test('a new write is sent straight away when online', () async {
    final live = Outbox(store, sink);
    await live.enqueue('feedback', OutboxOp.insert, {'n': 1});
    await Future<void>.delayed(Duration.zero);
    expect(sink.sent, hasLength(1));
    expect(live.pending, isEmpty);
  });
}
