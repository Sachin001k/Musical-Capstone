import '../../downloads/domain/download_manager.dart';
import '../../library/domain/song.dart';
import '../domain/audio_player_service.dart';

/// Prefer the saved file (works offline, saves data); otherwise stream.
class DownloadAwareSourceResolver implements AudioSourceResolver {
  DownloadAwareSourceResolver(this._downloads);

  final DownloadManager _downloads;

  @override
  Uri resolve(Song song) {
    final local = _downloads.find(song.id);
    return local != null ? Uri.file(local.filePath) : Uri.parse(song.audioUrl);
  }
}
