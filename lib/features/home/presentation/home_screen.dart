import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/offline_banner.dart';
import '../../library/domain/mood.dart';
import '../../library/presentation/library_providers.dart';
import '../../library/presentation/mood_l10n.dart';
import '../../player/presentation/mini_player.dart';
import '../../player/presentation/play_and_open.dart';
import '../../player/presentation/player_providers.dart';
import 'widgets/mood_tile.dart';
import 'widgets/play_calm_button.dart';

/// Home (PRD B5): one large "Play calm music" button + 4 mood tiles.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _playSuggested(BuildContext context, WidgetRef ref) async {
    final playback = ref.read(playbackProvider);
    if (playback.current != null) {
      // Already have music loaded: just continue it.
      if (!playback.playing) await ref.read(audioPlayerServiceProvider).play();
    } else {
      return playAndOpen(context, ref, ref.read(suggestedQueueProvider));
    }
    if (context.mounted) await context.push(Routes.player);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final catalog = ref.watch(catalogProvider);
    final isPlaying = ref.watch(playbackProvider.select((s) => s.playing));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.appTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        leading: IconButton(
          tooltip: l10n.changeLanguage,
          iconSize: 30,
          icon: const Icon(Icons.translate),
          onPressed: () => context.push(Routes.welcome),
        ),
        actions: [
          IconButton(
            tooltip: l10n.listenGuide,
            iconSize: 30,
            icon: const Icon(Icons.record_voice_over),
            onPressed: () => ref
                .read(voiceGuideProvider)
                .speak(
                  l10n.homeSpokenGuide,
                  languageCode: Localizations.localeOf(context).languageCode,
                ),
          ),
          IconButton(
            tooltip: l10n.myDownloads,
            iconSize: 30,
            icon: const Icon(Icons.download_for_offline),
            onPressed: () => context.push(Routes.downloads),
          ),
          IconButton(
            tooltip: l10n.sendToDevice,
            iconSize: 30,
            icon: const Icon(Icons.bluetooth_audio),
            onPressed: () => context.push(Routes.device),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(catalogProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              const OfflineBanner(),
              if (catalog.isLoading && !catalog.hasValue)
                const LinearProgressIndicator(),
              if (catalog.hasError && !catalog.hasValue)
                _LoadError(onRetry: () => ref.invalidate(catalogProvider)),
              const SizedBox(height: 12),
              Center(
                child: PlayCalmButton(
                  label: l10n.playCalmMusic,
                  isPlaying: isPlaying,
                  onPressed: () => _playSuggested(context, ref),
                ),
              ),
              const SizedBox(height: 32),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.05,
                children: [
                  for (final mood in Mood.values)
                    MoodTile(
                      mood: mood,
                      label: mood.label(l10n),
                      onTap: () => context.push(Routes.mood(mood)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        const Icon(Icons.cloud_off),
        const SizedBox(width: 8),
        Expanded(child: Text(l10n.loadError)),
        TextButton(onPressed: onRetry, child: Text(l10n.retry)),
      ],
    );
  }
}
