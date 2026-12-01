import 'dart:async';

import 'package:musical_capstone/core/network/network_status.dart';
import 'package:musical_capstone/core/sync/outbox.dart';
import 'package:musical_capstone/features/downloads/domain/download_manager.dart';
import 'package:musical_capstone/features/library/domain/song.dart';
import 'package:musical_capstone/features/player/domain/audio_player_service.dart';
import 'package:musical_capstone/features/player/domain/playback_state.dart';

class FakeNetworkStatus implements NetworkStatus {
  FakeNetworkStatus([this.type = NetworkType.wifi]);
  NetworkType type;
  final _changes = StreamController<NetworkType>.broadcast();

  void set(NetworkType value) {
    type = value;
    _changes.add(value);
  }

  @override
  Future<NetworkType> current() async => type;

  @override
  Stream<NetworkType> get changes => _changes.stream;
}

class FakeAudioPlayerService implements AudioPlayerService {
  PlaybackState _state = PlaybackState.idle;
  final _controller = StreamController<PlaybackState>.broadcast();

  void _set(PlaybackState s) {
    _state = s;
    _controller.add(s);
  }

  @override
  PlaybackState get state => _state;

  @override
  Stream<PlaybackState> get states => _controller.stream;

  @override
  Future<bool> playQueue(
    List<Song> songs, {
    int startIndex = 0,
    Duration startAt = Duration.zero,
    bool autoplay = true,
  }) async {
    _set(
      PlaybackState(
        queue: songs,
        index: startIndex,
        playing: autoplay,
        position: startAt,
      ),
    );
    return true;
  }

  PlaybackState _copy({bool? playing, int? index, Duration? position}) =>
      PlaybackState(
        queue: _state.queue,
        index: index ?? _state.index,
        playing: playing ?? _state.playing,
        position: position ?? _state.position,
        volume: _state.volume,
      );

  @override
  Future<void> play() async => _set(_copy(playing: true));

  @override
  Future<void> pause() async => _set(_copy(playing: false));

  @override
  Future<void> next() async {
    if (_state.hasNext) {
      _set(_copy(index: _state.index! + 1, position: Duration.zero));
    }
  }

  @override
  Future<void> previous() async {
    if (_state.hasPrevious) {
      _set(_copy(index: _state.index! - 1, position: Duration.zero));
    }
  }

  @override
  Future<void> seek(Duration position) async => _set(_copy(position: position));

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> dispose() async => _controller.close();
}

class FakeDownloadManager implements DownloadManager {
  final saved = <String, DownloadedSong>{};

  @override
  List<DownloadedSong> all() => saved.values.toList();

  @override
  DownloadedSong? find(String songId) => saved[songId];

  @override
  Future<DownloadedSong> download(
    Song song, {
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(1);
    return saved[song.id] = DownloadedSong(
      song: song,
      filePath: '/fake/${song.id}',
      bytes: 1024 * 1024,
      downloadedAt: DateTime(2026),
    );
  }

  @override
  Future<void> delete(String songId) async => saved.remove(songId);
}

class RecordingRemoteSink implements RemoteSink {
  final sent = <OutboxItem>[];
  bool available = true;
  int failOnCall = -1;

  @override
  bool get isConfigured => true;

  @override
  bool get isAvailable => available;

  @override
  Future<void> send(OutboxItem item) async {
    if (sent.length == failOnCall) throw Exception('offline');
    sent.add(item);
  }
}
