import '../../library/domain/song.dart';

/// Immutable snapshot of the player, consumed by the UI.
class PlaybackState {
  const PlaybackState({
    this.queue = const [],
    this.index,
    this.playing = false,
    this.buffering = false,
    this.position = Duration.zero,
    this.duration,
    this.volume = 1,
    this.hasError = false,
  });

  static const idle = PlaybackState();

  final List<Song> queue;
  final int? index;
  final bool playing;
  final bool buffering;
  final Duration position;
  final Duration? duration;
  final double volume;

  /// True when the current song could not be loaded (e.g. offline, not saved).
  final bool hasError;

  Song? get current => index != null && index! >= 0 && index! < queue.length
      ? queue[index!]
      : null;
  bool get hasNext => index != null && index! < queue.length - 1;
  bool get hasPrevious => index != null && index! > 0;
}
