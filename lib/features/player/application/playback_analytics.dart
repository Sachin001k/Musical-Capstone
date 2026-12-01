import 'dart:async';

import '../../feedback/domain/feedback.dart';
import '../domain/audio_player_service.dart';
import '../domain/playback_state.dart';

/// Watches the player and records how long each song was listened to
/// (for "which songs are played most", SW-US9).
class PlaybackAnalytics {
  PlaybackAnalytics(this._player, this._logger);

  final AudioPlayerService _player;
  final PlayEventLogger _logger;
  StreamSubscription<PlaybackState>? _subscription;
  String? _songId;
  Duration _furthest = Duration.zero;

  void start() {
    _subscription ??= _player.states.listen((s) {
      final id = s.current?.id;
      if (id != _songId) {
        _flush();
        _songId = id;
        _furthest = Duration.zero;
      }
      if (s.position > _furthest) _furthest = s.position;
    });
  }

  void _flush() {
    final id = _songId;
    if (id != null) unawaited(_logger.logPlay(songId: id, listened: _furthest));
  }

  Future<void> dispose() async {
    _flush();
    await _subscription?.cancel();
  }
}
