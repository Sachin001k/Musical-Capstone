/// Smiley ratings (SW-F9). Order = from most to least positive.
enum FeedbackRating { happy, calm, okay, sad }

/// A suggestion-box entry (class diagram: Feedback).
class SongFeedback {
  const SongFeedback({
    required this.songId,
    required this.rating,
    required this.createdAt,
  });

  final String songId;
  final FeedbackRating rating;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'song_id': songId,
    'rating': rating.name,
    'created_at': createdAt.toUtc().toIso8601String(),
  };
}

abstract interface class FeedbackRepository {
  Future<void> submit(SongFeedback feedback);
}

/// Listening history for reports (SW-US9, SW-F13).
abstract interface class PlayEventLogger {
  Future<void> logPlay({required String songId, required Duration listened});
}
