import 'mood.dart';
import 'playlist.dart';
import 'song.dart';

/// Everything the server publishes: songs + playlists.
class Catalog {
  const Catalog({required this.songs, required this.playlists});

  factory Catalog.fromJson(Map<String, dynamic> json) => Catalog(
    songs: [
      for (final s in json['songs'] as List)
        Song.fromJson(Map<String, dynamic>.from(s as Map)),
    ],
    playlists: [
      for (final p in json['playlists'] as List)
        Playlist.fromJson(Map<String, dynamic>.from(p as Map)),
    ],
  );

  static const empty = Catalog(songs: [], playlists: []);

  final List<Song> songs;
  final List<Playlist> playlists;

  List<Song> byMood(Mood mood) => songs.where((s) => s.mood == mood).toList();

  Song? byId(String id) {
    for (final s in songs) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<Song> songsOf(Playlist playlist) => [
    for (final id in playlist.songIds) ?byId(id),
  ];

  Map<String, dynamic> toJson() => {
    'songs': [for (final s in songs) s.toJson()],
    'playlists': [for (final p in playlists) p.toJson()],
  };
}
