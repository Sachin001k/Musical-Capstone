import '../../../core/sync/outbox.dart';
import '../domain/feedback.dart';

class OutboxFeedbackRepository implements FeedbackRepository {
  OutboxFeedbackRepository(this._outbox);

  final Outbox _outbox;

  @override
  Future<void> submit(SongFeedback feedback) =>
      _outbox.enqueue('feedback', OutboxOp.insert, feedback.toJson());
}

class OutboxPlayEventLogger implements PlayEventLogger {
  OutboxPlayEventLogger(
    this._outbox, {
    this.minimumListen = const Duration(seconds: 5),
  });

  final Outbox _outbox;

  /// Ignore accidental taps / quick skips.
  final Duration minimumListen;

  @override
  Future<void> logPlay({
    required String songId,
    required Duration listened,
  }) async {
    if (listened < minimumListen) return;
    await _outbox.enqueue('play_events', OutboxOp.insert, {
      'song_id': songId,
      'seconds_listened': listened.inSeconds,
      'played_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
