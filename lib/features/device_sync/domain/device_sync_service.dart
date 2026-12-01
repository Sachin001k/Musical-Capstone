import '../../library/domain/song.dart';
import 'music_device.dart';

/// Carries songs from the phone to a music device (class diagram: Device Sync).
abstract interface class DeviceSyncService {
  bool get isSupported;
  Stream<List<MusicDevice>> scan();
  Future<void> sendSongs(
    MusicDevice device,
    List<Song> songs, {
    void Function(double progress)? onProgress,
  });
}

/// Pure rule from PRD A8 step 4: "the app sends only new or changed songs".
List<Song> songsToSend(MusicDevice device, List<Song> wanted) => [
  for (final song in wanted)
    if (!device.songIds.contains(song.id)) song,
];
