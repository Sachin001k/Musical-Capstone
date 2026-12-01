import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/catalog.dart';
import '../domain/catalog_repository.dart';
import '../domain/mood.dart';
import '../domain/playlist.dart';
import '../domain/song.dart';

/// Reads published songs/playlists (see supabase/migrations/0001_init.sql).
class SupabaseCatalogRepository implements CatalogRepository {
  SupabaseCatalogRepository(this._client, {this.bucket = 'songs'});

  final SupabaseClient _client;
  final String bucket;

  String? _publicUrl(String? path) => path == null || path.isEmpty
      ? null
      : _client.storage.from(bucket).getPublicUrl(path);

  @override
  Future<Catalog> fetchCatalog() async {
    final songRows = await _client
        .from('songs')
        .select(
          'id, title, artist, mood, language, region, audio_path, image_path, duration_seconds',
        )
        .eq('published', true)
        .order('created_at');

    final songs = [
      for (final row in songRows)
        Song.fromJson({
          ...row,
          'audio_url': _publicUrl(row['audio_path'] as String?),
          'image_url': _publicUrl(row['image_path'] as String?),
        }),
    ];

    final playlistRows = await _client
        .from('playlists')
        .select('id, title, mood, playlist_songs(song_id, position)')
        .eq('published', true)
        .order('created_at');

    final playlists = [
      for (final row in playlistRows)
        Playlist(
          id: row['id'] as String,
          title: row['title'] as String,
          mood: row['mood'] == null ? null : Mood.parse(row['mood'] as String),
          songIds:
              ([...(row['playlist_songs'] as List)]..sort(
                    (a, b) =>
                        (a['position'] as int).compareTo(b['position'] as int),
                  ))
                  .map((e) => e['song_id'] as String)
                  .toList(),
        ),
    ];

    return Catalog(songs: songs, playlists: playlists);
  }
}
