import '../domain/catalog.dart';
import '../domain/catalog_repository.dart';
import '../domain/mood.dart';
import '../domain/playlist.dart';
import '../domain/song.dart';

/// Placeholder music used until Supabase keys are added. The audio files are
/// public test files hosted by Google — NOT the final calming compositions.
class DemoCatalogRepository implements CatalogRepository {
  static const _demoAudio = [
    'https://storage.googleapis.com/exoplayer-test-media-0/Jazz_In_Paris.mp3',
    'https://commondatastorage.googleapis.com/codeskulptor-assets/Epoq-Lepidoptera.ogg',
    'https://commondatastorage.googleapis.com/codeskulptor-demos/DDR_assets/Sevish_-__nbsp_.mp3',
    'https://commondatastorage.googleapis.com/codeskulptor-demos/DDR_assets/Kangaroo_MusiQue_-_The_Neverwritten_Role_Playing_Game.mp3',
    'https://commondatastorage.googleapis.com/codeskulptor-assets/sounddogs/soundtrack.mp3',
    'https://storage.googleapis.com/exoplayer-test-media-0/play.mp3',
  ];

  static const _titles = {
    Mood.calm: ['Kaveri Breeze', 'Still Lake', 'Soft Veena', 'Gentle Rain'],
    Mood.sleep: ['Moonlit Lullaby', 'Night Cradle', 'Quiet Stars'],
    Mood.morning: ['Sunrise Raga', 'Temple Bells Dawn', 'Fresh Jasmine'],
    Mood.devotional: ['Evening Prayer', 'Lamp Light', 'Peace Chant'],
  };

  @override
  Future<Catalog> fetchCatalog() async {
    final songs = <Song>[];
    var n = 1;
    for (final entry in _titles.entries) {
      for (final title in entry.value) {
        songs.add(
          Song(
            id: 'demo-$n',
            title: title,
            artist: 'Demo track',
            mood: entry.key,
            audioUrl: _demoAudio[(n - 1) % _demoAudio.length],
          ),
        );
        n++;
      }
    }
    final playlists = [
      for (final mood in Mood.values)
        Playlist(
          id: 'demo-${mood.name}',
          title: mood.name,
          mood: mood,
          songIds: [
            for (final s in songs)
              if (s.mood == mood) s.id,
          ],
        ),
    ];
    return Catalog(songs: songs, playlists: playlists);
  }
}
