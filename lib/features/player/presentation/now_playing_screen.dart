import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/song_artwork.dart';
import '../../downloads/presentation/download_button.dart';
import '../../favourites/presentation/favourite_button.dart';
import '../../feedback/presentation/feedback_bar.dart';
import 'player_providers.dart';

/// Now Playing (PRD B5): large play/pause, next, back, heart, smiley feedback.
class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(playbackProvider);
    final player = ref.read(audioPlayerServiceProvider);
    final song = state.current;
    final theme = Theme.of(context);

    if (song == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.noSongs)),
      );
    }

    final total = state.duration ?? song.duration ?? Duration.zero;
    final position = state.position > total ? total : state.position;

    return Scaffold(
      backgroundColor: Color.lerp(
        theme.scaffoldBackgroundColor,
        song.mood.color,
        0.12,
      ),
      appBar: AppBar(
        title: Text(l10n.nowPlaying),
        actions: [DownloadButton(song: song)],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 16,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Hero(
                    tag: 'artwork',
                    child: SongArtwork(
                      song: song,
                      size: constraints.maxWidth * 0.62,
                      radius: 32,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          song.title,
                          style: theme.textTheme.headlineSmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      FavouriteButton(songId: song.id, size: 38),
                    ],
                  ),
                  if (state.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        l10n.playbackError,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  Slider(
                    value: position.inMilliseconds.toDouble(),
                    max: total.inMilliseconds.toDouble().clamp(
                      1,
                      double.infinity,
                    ),
                    onChanged: total == Duration.zero
                        ? null
                        : (v) => player.seek(Duration(milliseconds: v.round())),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(formatDuration(position)),
                        Text(formatDuration(total)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        iconSize: 56,
                        icon: const Icon(Icons.skip_previous_rounded),
                        onPressed: player.previous,
                      ),
                      SizedBox.square(
                        dimension: 96,
                        child: state.buffering
                            ? const Padding(
                                padding: EdgeInsets.all(24),
                                child: CircularProgressIndicator(),
                              )
                            : IconButton.filled(
                                iconSize: 64,
                                icon: Icon(
                                  state.playing
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                                onPressed: state.playing
                                    ? player.pause
                                    : player.play,
                              ),
                      ),
                      IconButton(
                        iconSize: 56,
                        icon: const Icon(Icons.skip_next_rounded),
                        onPressed: state.hasNext ? player.next : null,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.volume_down_rounded),
                      Expanded(
                        child: Slider(
                          value: state.volume,
                          label: l10n.volume,
                          onChanged: player.setVolume,
                        ),
                      ),
                      const Icon(Icons.volume_up_rounded),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FeedbackBar(songId: song.id),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
