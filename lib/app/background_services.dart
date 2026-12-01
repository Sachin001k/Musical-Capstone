import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/network_status.dart';
import '../core/storage/stores.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/downloads/presentation/downloads_controller.dart';
import '../features/favourites/presentation/favourites_controller.dart';
import '../features/library/presentation/library_providers.dart';
import '../features/player/application/playback_analytics.dart';
import '../features/player/application/playback_memory.dart';
import 'providers.dart';

/// Long-running helpers that are not tied to any one screen. Each does ONE
/// job; this provider just switches them on. Watched once from the root widget.
final backgroundServicesProvider = Provider<void>((ref) {
  final player = ref.watch(audioPlayerServiceProvider);

  // 1. Remember & resume playback position (SW-F4).
  final memory = PlaybackMemory(
    ref.watch(storeProvider(StoreName.playback)),
    player,
  )..start();
  unawaited(memory.restore());
  ref.onDispose(memory.dispose);

  // 2. Record listening time for reports (SW-US9).
  final analytics = PlaybackAnalytics(
    player,
    ref.watch(playEventLoggerProvider),
  )..start();
  ref.onDispose(analytics.dispose);

  // 3. Send queued feedback/favourites when back online (Journey 2) or
  //    right after signing in (before sign-in the server rejects writes).
  //    New writes also trigger a send themselves (Outbox.enqueue).
  final outbox = ref.watch(outboxProvider);
  unawaited(outbox.flush());
  ref.listen(authControllerProvider, (_, user) {
    if (user != null) unawaited(outbox.flush());
  });

  // 4. On Wi-Fi, quietly save favourite songs for offline (Journey 2, step 1).
  Future<void> autoSaveFavourites() async {
    if (ref.read(networkTypeProvider).value != NetworkType.wifi) return;
    final catalog = ref.read(catalogProvider).value;
    if (catalog == null) return;
    final favourites = ref.read(favouritesControllerProvider);
    await ref.read(downloadsControllerProvider.notifier).autoSave([
      for (final id in favourites) ?catalog.byId(id),
    ]);
  }

  ref.listen(networkTypeProvider, (previous, next) {
    if (next.value != NetworkType.none) unawaited(outbox.flush());
    unawaited(autoSaveFavourites());
  });
  ref.listen(
    favouritesControllerProvider,
    (_, _) => unawaited(autoSaveFavourites()),
  );
  ref.listen(catalogProvider, (_, _) => unawaited(autoSaveFavourites()));
});
