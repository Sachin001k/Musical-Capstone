import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/storage/key_value_store.dart';
import '../../library/domain/song.dart';
import '../domain/download_manager.dart';

class DioDownloadManager implements DownloadManager {
  DioDownloadManager({
    required this._dio,
    required this._index,
    required this._documents,
  });

  final Dio _dio;

  /// songId → [DownloadedSong] JSON, with `file_path` RELATIVE to [_documents].
  final KeyValueStore _index;

  /// App documents folder. Its absolute path can change (iOS moves it on app
  /// updates), so only relative paths are stored.
  final Directory _documents;

  static String _relativeFor(String songId) => 'songs/$songId.audio';

  @override
  List<DownloadedSong> all() =>
      [for (final key in _index.keys) ?find(key)]
        ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));

  @override
  DownloadedSong? find(String songId) {
    final json = _index.readJson(songId);
    if (json == null) return null;
    final item = DownloadedSong.fromJson({
      ...json,
      'file_path': '${_documents.path}/${_relativeFor(songId)}',
    });
    // The file may have been removed by the OS / user: treat as not downloaded.
    return File(item.filePath).existsSync() ? item : null;
  }

  @override
  Future<DownloadedSong> download(
    Song song, {
    void Function(double progress)? onProgress,
  }) async {
    final relative = _relativeFor(song.id);
    final target = File('${_documents.path}/$relative');
    await target.parent.create(recursive: true);
    final partial = File('${target.path}.part');

    // Download to a .part file first so a half-finished file is never played.
    await _dio.download(
      song.audioUrl,
      partial.path,
      onReceiveProgress: (received, total) {
        if (total > 0) onProgress?.call(received / total);
      },
    );
    await partial.rename(target.path);

    final item = DownloadedSong(
      song: song,
      filePath: target.path,
      bytes: await target.length(),
      downloadedAt: DateTime.now(),
    );
    await _index.writeJson(song.id, {...item.toJson(), 'file_path': relative});
    return item;
  }

  @override
  Future<void> delete(String songId) async {
    final file = File('${_documents.path}/${_relativeFor(songId)}');
    if (file.existsSync()) await file.delete();
    await _index.delete(songId);
  }
}
