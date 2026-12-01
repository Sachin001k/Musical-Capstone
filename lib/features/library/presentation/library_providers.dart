import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/network_status.dart';
import '../../downloads/presentation/downloads_controller.dart';
import '../../favourites/presentation/favourites_controller.dart';
import '../../preferences/presentation/preferences_controller.dart';
import '../domain/catalog.dart';
import '../domain/mood.dart';
import '../domain/song.dart';

final catalogProvider = FutureProvider<Catalog>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchCatalog(),
);

final isOfflineProvider = Provider<bool>(
  (ref) => ref.watch(networkTypeProvider).value == NetworkType.none,
);

/// Songs she can actually play right now: everything when online,
/// only saved songs when offline.
final playableSongsProvider = Provider<List<Song>>((ref) {
  final saved = [
    for (final d in ref.watch(downloadsControllerProvider).saved.values) d.song,
  ];
  if (ref.watch(isOfflineProvider)) return saved;
  final catalog = ref.watch(catalogProvider).value?.songs ?? const [];
  return catalog.isEmpty ? saved : catalog;
});

final songsByMoodProvider = Provider.family<List<Song>, Mood>(
  (ref, mood) => [
    for (final s in ref.watch(playableSongsProvider))
      if (s.mood == mood) s,
  ],
);

/// What the big "Play calm music" button plays.
final suggestedQueueProvider = Provider<List<Song>>(
  (ref) => ref
      .watch(recommendationServiceProvider)
      .suggest(
        songs: ref.watch(playableSongsProvider),
        preferences: ref.watch(preferencesControllerProvider),
        favourites: ref.watch(favouritesControllerProvider),
      ),
);
