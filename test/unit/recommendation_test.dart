import 'package:flutter_test/flutter_test.dart';
import 'package:musical_capstone/features/library/domain/mood.dart';
import 'package:musical_capstone/features/library/domain/recommendation_service.dart';
import 'package:musical_capstone/features/library/domain/song.dart';
import 'package:musical_capstone/features/preferences/domain/preferences.dart';

Song song(String id, Mood mood) =>
    Song(id: id, title: id, mood: mood, audioUrl: 'https://x/$id.mp3');

void main() {
  const service = RuleBasedRecommendationService();
  final songs = [
    song('morning1', Mood.morning),
    song('sleep1', Mood.sleep),
    song('calm1', Mood.calm),
    song('devotional1', Mood.devotional),
  ];

  test('favourites first, then liked moods, then calm, then the rest', () {
    final result = service.suggest(
      songs: songs,
      preferences: const Preferences(likedMoods: {Mood.sleep}),
      favourites: {'devotional1'},
    );
    expect(result.map((s) => s.id), [
      'devotional1',
      'sleep1',
      'calm1',
      'morning1',
    ]);
  });

  test('with no preferences, calm music comes first', () {
    expect(service.suggest(songs: songs).first.id, 'calm1');
  });
}
