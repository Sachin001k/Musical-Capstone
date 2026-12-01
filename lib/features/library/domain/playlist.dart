import 'mood.dart';

/// A group of songs played together (class diagram: Playlist).
/// A Playlist contains many Songs; a Song can be in many Playlists.
class Playlist {
  const Playlist({
    required this.id,
    required this.title,
    required this.songIds,
    this.mood,
  });

  factory Playlist.fromJson(Map<String, dynamic> json) => Playlist(
    id: json['id'] as String,
    title: json['title'] as String,
    mood: json['mood'] == null ? null : Mood.parse(json['mood'] as String),
    songIds: List<String>.from(json['song_ids'] as List? ?? const []),
  );

  final String id;
  final String title;
  final Mood? mood;
  final List<String> songIds;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'mood': mood?.name,
    'song_ids': songIds,
  };
}
