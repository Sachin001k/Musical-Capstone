import 'dart:async';

import '../../../core/storage/key_value_store.dart';
import '../../library/domain/song.dart';
import '../domain/audio_player_service.dart';
import '../domain/playback_state.dart';

/// "Resume from where stopped" (SW-F4): remembers queue + position and
/// restores it (paused) on the next app start.
class PlaybackMemory {
  PlaybackMemory(this._store, this._player);

  final KeyValueStore _store;
  final AudioPlayerService _player;
  static const _key = 'last_session';
  StreamSubscription<PlaybackState>? _subscription;
  DateTime _lastSave = DateTime.fromMillisecondsSinceEpoch(0);
  bool _wasPlaying = false;
  String? _lastSongId;

  void start() {
    _subscription ??= _player.states.listen(_onState);
  }

  Future<void> _onState(PlaybackState s) async {
    final song = s.current;
    if (song == null) return;
    final now = DateTime.now();
    final paused = _wasPlaying && !s.playing;
    final changed = song.id != _lastSongId;
    _wasPlaying = s.playing;
    _lastSongId = song.id;
    if (paused ||
        changed ||
        now.difference(_lastSave) > const Duration(seconds: 5)) {
      _lastSave = now;
      await _store.writeJson(_key, {
        'queue': [for (final q in s.queue) q.toJson()],
        'index': s.index,
        'position_ms': s.position.inMilliseconds,
      });
    }
  }

  Future<void> restore() async {
    final json = _store.readJson(_key);
    if (json == null || _player.state.current != null) return;
    final queue = [
      for (final q in json['queue'] as List)
        Song.fromJson(Map<String, dynamic>.from(q as Map)),
    ];
    await _player.playQueue(
      queue,
      startIndex: json['index'] as int? ?? 0,
      startAt: Duration(milliseconds: json['position_ms'] as int? ?? 0),
      autoplay: false,
    );
  }

  Future<void> dispose() async => _subscription?.cancel();
}
