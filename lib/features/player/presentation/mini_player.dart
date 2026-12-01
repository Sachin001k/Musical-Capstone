import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../shared/widgets/song_artwork.dart';
import 'player_providers.dart';

/// Small bar at the bottom of list screens while music is loaded.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playbackProvider);
    final song = state.current;
    if (song == null) return const SizedBox.shrink();
    final player = ref.read(audioPlayerServiceProvider);
    final progress =
        (state.duration == null || state.duration!.inMilliseconds == 0)
        ? 0.0
        : (state.position.inMilliseconds / state.duration!.inMilliseconds)
              .clamp(0.0, 1.0);

    return SafeArea(
      child: Material(
        color: Theme.of(context).colorScheme.secondaryContainer,
        child: InkWell(
          onTap: () => context.push(Routes.player),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(value: progress, minHeight: 3),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                child: Row(
                  children: [
                    SongArtwork(song: song, size: 48, radius: 12),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        song.title,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      iconSize: 44,
                      icon: Icon(
                        state.playing
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                      ),
                      onPressed: state.playing ? player.pause : player.play,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
