import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/storage/key_value_store.dart';
import '../../../core/storage/stores.dart';
import '../../library/domain/song.dart';
import '../domain/download_manager.dart';

class DownloadsState {
  const DownloadsState({
    this.saved = const {},
    this.progress = const {},
    this.failed = const {},
  });

  final Map<String, DownloadedSong> saved;

  /// songId → 0..1 while downloading.
  final Map<String, double> progress;
  final Set<String> failed;

  int get totalBytes => saved.values.fold(0, (sum, d) => sum + d.bytes);
  bool isSaved(String songId) => saved.containsKey(songId);

  DownloadsState copyWith({
    Map<String, DownloadedSong>? saved,
    Map<String, double>? progress,
    Set<String>? failed,
  }) => DownloadsState(
    saved: saved ?? this.saved,
    progress: progress ?? this.progress,
    failed: failed ?? this.failed,
  );
}

/// Screen-facing state for offline songs (SW-F5).
class DownloadsController extends Notifier<DownloadsState> {
  DownloadManager get _manager => ref.read(downloadManagerProvider);
  KeyValueStore get _settings => ref.read(storeProvider(StoreName.settings));
  static const _skipKey = 'auto_save_skip';
  bool _autoSaving = false;
  List<Song>? _autoSaveAgain;

  /// Songs she deleted herself: auto-save must not bring them back.
  Set<String> get _autoSaveSkip => {
    ...?_settings.readJsonList(_skipKey)?.cast<String>(),
  };

  @override
  DownloadsState build() => DownloadsState(
    saved: {
      for (final d in ref.watch(downloadManagerProvider).all()) d.song.id: d,
    },
  );

  /// She tapped "save": allow auto-save for this song again.
  Future<void> download(Song song) async {
    final skip = _autoSaveSkip;
    if (skip.remove(song.id)) {
      await _settings.writeJson(_skipKey, skip.toList());
    }
    await _download(song);
  }

  Future<void> _download(Song song) async {
    if (state.isSaved(song.id) || state.progress.containsKey(song.id)) return;
    state = state.copyWith(
      progress: {...state.progress, song.id: 0},
      failed: {...state.failed}..remove(song.id),
    );
    try {
      final item = await _manager.download(
        song,
        onProgress: (p) =>
            state = state.copyWith(progress: {...state.progress, song.id: p}),
      );
      state = state.copyWith(saved: {...state.saved, song.id: item});
    } catch (_) {
      state = state.copyWith(failed: {...state.failed, song.id});
    } finally {
      state = state.copyWith(progress: {...state.progress}..remove(song.id));
    }
  }

  /// Downloads one at a time to be gentle on slow connections.
  Future<void> downloadAll(Iterable<Song> songs) async {
    for (final song in songs) {
      await download(song);
    }
  }

  /// Quietly saves favourites on Wi-Fi (Journey 2). Runs one job at a time;
  /// a request that arrives mid-job is remembered and run afterwards.
  Future<void> autoSave(List<Song> songs) async {
    if (_autoSaving) {
      _autoSaveAgain = songs;
      return;
    }
    _autoSaving = true;
    try {
      var next = songs;
      while (true) {
        final skip = _autoSaveSkip;
        for (final song in next) {
          if (!skip.contains(song.id)) await _download(song);
        }
        final again = _autoSaveAgain;
        if (again == null) break;
        _autoSaveAgain = null;
        next = again;
      }
    } finally {
      _autoSaving = false;
    }
  }

  Future<void> delete(String songId) async {
    await _settings.writeJson(_skipKey, (_autoSaveSkip..add(songId)).toList());
    await _manager.delete(songId);
    state = state.copyWith(saved: {...state.saved}..remove(songId));
    await _reloadPlayerIfQueued(songId);
  }

  /// The player resolved this song to the local file when its queue was
  /// built. Rebuild the queue so it streams instead of hitting a missing file.
  Future<void> _reloadPlayerIfQueued(String songId) async {
    final player = ref.read(audioPlayerServiceProvider);
    final s = player.state;
    if (!s.queue.any((song) => song.id == songId)) return;
    await player.playQueue(
      s.queue,
      startIndex: s.index ?? 0,
      startAt: s.position,
      autoplay: s.playing,
    );
  }
}

final downloadsControllerProvider =
    NotifierProvider<DownloadsController, DownloadsState>(
      DownloadsController.new,
    );
