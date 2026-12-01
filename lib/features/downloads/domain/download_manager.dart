import '../../library/domain/song.dart';

/// A song saved on the phone. Keeps a copy of the [song] details so the
/// Downloads screen works with no internet at all.
class DownloadedSong {
  const DownloadedSong({
    required this.song,
    required this.filePath,
    required this.bytes,
    required this.downloadedAt,
  });

  factory DownloadedSong.fromJson(Map<String, dynamic> json) => DownloadedSong(
    song: Song.fromJson(Map<String, dynamic>.from(json['song'] as Map)),
    filePath: json['file_path'] as String,
    bytes: json['bytes'] as int,
    downloadedAt: DateTime.parse(json['downloaded_at'] as String),
  );

  final Song song;
  final String filePath;
  final int bytes;
  final DateTime downloadedAt;

  Map<String, dynamic> toJson() => {
    'song': song.toJson(),
    'file_path': filePath,
    'bytes': bytes,
    'downloaded_at': downloadedAt.toIso8601String(),
  };
}

/// The "cupboard at home" (class diagram: Download Manager).
abstract interface class DownloadManager {
  List<DownloadedSong> all();
  DownloadedSong? find(String songId);
  Future<DownloadedSong> download(
    Song song, {
    void Function(double progress)? onProgress,
  });
  Future<void> delete(String songId);
}
