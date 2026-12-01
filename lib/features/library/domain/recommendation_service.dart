import '../../preferences/domain/preferences.dart';
import 'mood.dart';
import 'song.dart';

/// Picks what the big "Play calm music" button plays (SW-F8).
abstract interface class RecommendationService {
  List<Song> suggest({
    required List<Song> songs,
    Preferences? preferences,
    Set<String> favourites = const {},
  });
}

/// Simple, explainable rules — good enough for the pilot:
/// 1. favourites first, 2. then songs in moods she said she likes,
/// 3. then calm songs, 4. then everything else.
class RuleBasedRecommendationService implements RecommendationService {
  const RuleBasedRecommendationService();

  @override
  List<Song> suggest({
    required List<Song> songs,
    Preferences? preferences,
    Set<String> favourites = const {},
  }) {
    final liked = preferences?.likedMoods ?? const <Mood>{};
    int score(Song s) {
      if (favourites.contains(s.id)) return 0;
      if (liked.contains(s.mood)) return 1;
      if (s.mood == Mood.calm) return 2;
      return 3;
    }

    final indexed = songs.indexed.toList()
      ..sort((a, b) {
        final byScore = score(a.$2).compareTo(score(b.$2));
        return byScore != 0 ? byScore : a.$1.compareTo(b.$1); // stable
      });
    return [for (final e in indexed) e.$2];
  }
}
