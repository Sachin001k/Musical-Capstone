import 'dart:async';
import 'dart:math';

import '../storage/key_value_store.dart';

enum OutboxOp { insert, upsert, delete }

/// One pending write to the server (feedback, play event, favourite...).
class OutboxItem {
  OutboxItem({
    required this.id,
    required this.table,
    required this.op,
    required this.payload,
    required this.createdAt,
  });

  factory OutboxItem.fromJson(Map<String, dynamic> json) => OutboxItem(
    id: json['id'] as String,
    table: json['table'] as String,
    op: OutboxOp.values.byName(json['op'] as String),
    payload: Map<String, dynamic>.from(json['payload'] as Map),
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  final String id;
  final String table;
  final OutboxOp op;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'table': table,
    'op': op.name,
    'payload': payload,
    'createdAt': createdAt.toIso8601String(),
  };
}

/// Where outbox items are finally delivered (Supabase in production).
abstract interface class RemoteSink {
  /// A real backend exists. When false (demo mode) nothing is queued, so
  /// demo listening data never reaches production later.
  bool get isConfigured;

  /// Configured AND signed in, so writes can be sent right now.
  bool get isAvailable;
  Future<void> send(OutboxItem item);
}

/// Used when no backend is configured (demo mode).
class NoopRemoteSink implements RemoteSink {
  @override
  bool get isConfigured => false;

  @override
  bool get isAvailable => false;

  @override
  Future<void> send(OutboxItem item) async {}
}

/// Offline-first write queue (PRD Journey 2, step 3): everything is saved
/// locally first and sent to the server when the phone is back online.
class Outbox {
  Outbox(
    this._store,
    this._sink, {
    DateTime Function()? clock,
    this.flushOnEnqueue = true,
  }) : _clock = clock ?? DateTime.now;

  /// Try to send straight away after each write (off in some unit tests).
  final bool flushOnEnqueue;

  final KeyValueStore _store;
  final RemoteSink _sink;
  final DateTime Function() _clock;
  final _random = Random();
  bool _flushing = false;

  List<OutboxItem> get pending {
    final items =
        _store.keys
            .map((k) => OutboxItem.fromJson(_store.readJson(k)!))
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  Future<void> enqueue(
    String table,
    OutboxOp op,
    Map<String, dynamic> payload,
  ) async {
    if (!_sink.isConfigured) return;
    final now = _clock();
    final id = '${now.microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';
    final item = OutboxItem(
      id: id,
      table: table,
      op: op,
      payload: payload,
      createdAt: now,
    );
    await _store.writeJson(id, item.toJson());
    if (flushOnEnqueue) unawaited(flush());
  }

  /// Sends queued items in order. Stops at the first failure so ordering is
  /// preserved; the rest are retried next time. Returns how many were sent.
  Future<int> flush() async {
    if (!_sink.isAvailable || _flushing) return 0;
    _flushing = true;
    var sent = 0;
    try {
      for (final item in pending) {
        await _sink.send(item);
        await _store.delete(item.id);
        sent++;
      }
    } catch (_) {
      // Offline or server error: keep the remaining items for later.
    } finally {
      _flushing = false;
    }
    return sent;
  }
}
