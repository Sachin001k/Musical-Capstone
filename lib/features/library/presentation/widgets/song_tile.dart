import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/song_artwork.dart';
import '../../../downloads/presentation/download_button.dart';
import '../../../favourites/presentation/favourite_button.dart';
import '../../domain/song.dart';

class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.isCurrent = false,
    this.trailing,
  });

  final Song song;
  final VoidCallback onTap;
  final bool isCurrent;

  /// Replaces the default heart + download buttons.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: isCurrent ? theme.colorScheme.primaryContainer : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SongArtwork(song: song, size: 64),
                  if (isCurrent)
                    const Icon(
                      Icons.graphic_eq_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (song.duration != null)
                      Text(
                        formatDuration(song.duration!),
                        style: theme.textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
              trailing ??
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FavouriteButton(songId: song.id),
                      DownloadButton(song: song),
                    ],
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
