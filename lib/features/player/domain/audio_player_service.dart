import '../../library/domain/song.dart';
import 'playback_state.dart';

/// The play button on a radio (class diagram: Music Player).
/// UI talks only to this interface; just_audio is an implementation detail.
abstract interface class AudioPlayerService {
  PlaybackState get state;
  Stream<PlaybackState> get states;

  /// Returns false if the first song could not be loaded.
  Future<bool> playQueue(
    List<Song> songs, {
    int startIndex = 0,
    Duration startAt = Duration.zero,
    bool autoplay = true,
  });
  Future<void> play();
  Future<void> pause();
  Future<void> next();
  Future<void> previous();
  Future<void> seek(Duration position);
  Future<void> setVolume(double volume);
  Future<void> dispose();
}

/// Decides where a song's audio comes from (Dependency Inversion: the player
/// doesn't know about downloads).
abstract interface class AudioSourceResolver {
  Uri resolve(Song song);
}
