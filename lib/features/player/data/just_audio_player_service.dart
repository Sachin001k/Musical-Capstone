import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../library/domain/song.dart';
import '../domain/audio_player_service.dart';
import '../domain/playback_state.dart';

class JustAudioPlayerService implements AudioPlayerService {
  JustAudioPlayerService(this._resolver, [AudioPlayer? player])
    : _player = player ?? AudioPlayer() {
    _subscriptions = [
      _player.playerStateStream.listen((s) {
        // A song loaded fine again: forget the earlier error.
        if (s.processingState == ProcessingState.ready) _hasError = false;
        _emit();
      }),
      _player.positionStream.listen((_) => _emit()),
      _player.durationStream.listen((_) => _emit()),
      _player.currentIndexStream.listen((_) {
        _hasError = false; // moved to another song
        _emit();
      }),
      _player.volumeStream.listen((_) => _emit()),
      _player.errorStream.listen((_) {
        _hasError = true;
        _emit();
      }),
    ];
  }

  final AudioSourceResolver _resolver;
  final AudioPlayer _player;
  final _controller = StreamController<PlaybackState>.broadcast();
  late final List<StreamSubscription<Object?>> _subscriptions;
  List<Song> _queue = const [];
  bool _hasError = false;

  /// Set while a new queue is loading. Until just_audio reports the new
  /// index/position, the old ones would point at the wrong song.
  ({int index, Duration position})? _pending;

  @override
  PlaybackState get state {
    final processing = _player.processingState;
    return PlaybackState(
      queue: _queue,
      index: _queue.isEmpty ? null : (_pending?.index ?? _player.currentIndex),
      playing: _player.playing && processing != ProcessingState.completed,
      buffering:
          processing == ProcessingState.loading ||
          processing == ProcessingState.buffering,
      position: _pending?.position ?? _player.position,
      duration: _player.duration,
      volume: _player.volume,
      hasError: _hasError,
    );
  }

  @override
  Stream<PlaybackState> get states => _controller.stream;

  void _emit() {
    if (!_controller.isClosed) _controller.add(state);
  }

  AudioSource _sourceFor(Song song) => AudioSource.uri(
    _resolver.resolve(song),
    tag: MediaItem(
      id: song.id,
      title: song.title,
      artist: song.artist,
      duration: song.duration,
    ),
  );

  @override
  Future<bool> playQueue(
    List<Song> songs, {
    int startIndex = 0,
    Duration startAt = Duration.zero,
    bool autoplay = true,
  }) async {
    if (songs.isEmpty) return false;
    _queue = List.unmodifiable(songs);
    _hasError = false;
    final pending = _pending = (index: startIndex, position: startAt);
    _emit();
    try {
      await _player.setAudioSources(
        [for (final s in songs) _sourceFor(s)],
        initialIndex: startIndex,
        initialPosition: startAt,
      );
    } on PlayerInterruptedException {
      // A newer playQueue() call replaced this one (e.g. a quick double tap).
      // Not an error, and the newer call owns the state now.
      return false;
    } catch (_) {
      if (identical(_pending, pending)) _hasError = true;
      return false;
    } finally {
      if (identical(_pending, pending)) {
        _pending = null;
        _emit();
      }
    }
    // play() completes only when playback stops, so don't await it.
    if (autoplay) unawaited(_player.play());
    return true;
  }

  @override
  Future<void> play() async {
    // Last load failed (e.g. signal dropped): pressing play retries the song.
    if (_hasError && _queue.isNotEmpty) {
      await playQueue(
        _queue,
        startIndex: _player.currentIndex ?? 0,
        startAt: _player.position,
      );
      return;
    }
    if (_player.processingState == ProcessingState.completed) {
      await _player.seek(Duration.zero, index: 0);
    }
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> next() async {
    if (_player.hasNext) await _player.seekToNext();
  }

  /// Like a radio: "back" restarts the song unless we are at its start.
  @override
  Future<void> previous() async {
    if (_player.position > const Duration(seconds: 3) || !_player.hasPrevious) {
      await _player.seek(Duration.zero);
    } else {
      await _player.seekToPrevious();
    }
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setVolume(double volume) =>
      _player.setVolume(volume.clamp(0, 1));

  @override
  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await _controller.close();
    await _player.dispose();
  }
}
