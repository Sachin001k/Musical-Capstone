import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/presentation/widgets/song_tile.dart';
import '../../player/presentation/mini_player.dart';
import '../../player/presentation/play_and_open.dart';
import 'downloads_controller.dart';

/// My Downloads (PRD B5): songs saved on the phone, with a storage meter.
class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(downloadsControllerProvider);
    final items = state.saved.values.toList()
      ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    final songs = [for (final d in items) d.song];
    final theme = Theme.of(context);

    void play(int index) => playAndOpen(context, ref, songs, startIndex: index);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myDownloads)),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Storage meter
          Card(
            elevation: 0,
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.sd_storage_rounded, size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      l10n.storageUsed(
                        items.length,
                        formatMegabytes(state.totalBytes),
                      ),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.download_rounded,
                    size: 80,
                    color: theme.colorScheme.primary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.noDownloads,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            )
          else ...[
            FilledButton.icon(
              onPressed: () => play(0),
              icon: const Icon(Icons.play_arrow_rounded, size: 32),
              label: Text(l10n.playAll),
            ),
            const SizedBox(height: 16),
            for (final (i, item) in items.indexed)
              SongTile(
                song: item.song,
                onTap: () => play(i),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${formatMegabytes(item.bytes)} MB'),
                    IconButton(
                      tooltip: l10n.deleteDownload,
                      iconSize: 28,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => ref
                          .read(downloadsControllerProvider.notifier)
                          .delete(item.song.id),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
