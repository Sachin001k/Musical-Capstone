import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/offline_banner.dart';
import '../../downloads/presentation/downloads_controller.dart';
import '../../player/presentation/mini_player.dart';
import '../../player/presentation/play_and_open.dart';
import '../../player/presentation/player_providers.dart';
import '../domain/mood.dart';
import 'library_providers.dart';
import 'mood_l10n.dart';
import 'widgets/song_tile.dart';

/// Song library for one mood (SW-F3): big pictures, minimal text.
class MoodSongsScreen extends ConsumerWidget {
  const MoodSongsScreen({super.key, required this.mood});

  final Mood mood;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final songs = ref.watch(songsByMoodProvider(mood));
    final currentId = ref.watch(playbackProvider.select((s) => s.current?.id));
    final allSaved = songs.every(
      (s) => ref.watch(downloadsControllerProvider).isSaved(s.id),
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: mood.color.withValues(alpha: 0.18),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(mood.icon, color: mood.color, size: 30),
            const SizedBox(width: 10),
            Text(mood.label(l10n)),
          ],
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: songs.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const OfflineBanner(),
                    if (ref.watch(catalogProvider).isLoading)
                      const CircularProgressIndicator()
                    else
                      Text(l10n.noSongs),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const OfflineBanner(),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: mood.color,
                        ),
                        onPressed: () => playAndOpen(context, ref, songs),
                        icon: const Icon(Icons.play_arrow_rounded, size: 32),
                        label: Text(l10n.playAll),
                      ),
                    ),
                    if (!allSaved) ...[
                      const SizedBox(width: 12),
                      IconButton.filledTonal(
                        tooltip: l10n.downloadAll,
                        iconSize: 32,
                        padding: const EdgeInsets.all(14),
                        onPressed: () => ref
                            .read(downloadsControllerProvider.notifier)
                            .downloadAll(songs),
                        icon: const Icon(Icons.download_for_offline_rounded),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                for (final (i, song) in songs.indexed)
                  SongTile(
                    song: song,
                    isCurrent: song.id == currentId,
                    onTap: () =>
                        playAndOpen(context, ref, songs, startIndex: i),
                  ),
              ],
            ),
    );
  }
}
