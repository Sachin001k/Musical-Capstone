import 'mood.dart';

/// One piece of music (class diagram: Song).
class Song {
  const Song({
    required this.id,
    required this.title,
    required this.mood,
    required this.audioUrl,
    this.artist = '',
    this.language = 'ta',
    this.region = 'tamil_nadu',
    this.imageUrl,
    this.duration,
  });

  factory Song.fromJson(Map<String, dynamic> json) => Song(
    id: json['id'] as String,
    title: json['title'] as String,
    artist: (json['artist'] as String?) ?? '',
    mood: Mood.parse(json['mood'] as String?),
    language: (json['language'] as String?) ?? 'ta',
    region: (json['region'] as String?) ?? '',
    audioUrl: json['audio_url'] as String,
    imageUrl: json['image_url'] as String?,
    duration: json['duration_seconds'] == null
        ? null
        : Duration(seconds: (json['duration_seconds'] as num).toInt()),
  );

  final String id;
  final String title;
  final String artist;
  final Mood mood;
  final String language;
  final String region;
  final String audioUrl;
  final String? imageUrl;
  final Duration? duration;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'artist': artist,
    'mood': mood.name,
    'language': language,
    'region': region,
    'audio_url': audioUrl,
    'image_url': imageUrl,
    'duration_seconds': duration?.inSeconds,
  };

  @override
  bool operator ==(Object other) => other is Song && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
