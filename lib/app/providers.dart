import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/network/network_status.dart';
import '../core/storage/stores.dart';
import '../core/sync/outbox.dart';
import '../core/sync/supabase_remote_sink.dart';
import '../core/voice/voice_guide.dart';
import '../features/auth/data/local_auth_repository.dart';
import '../features/auth/data/supabase_auth_repository.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/device_sync/data/unsupported_device_sync_service.dart';
import '../features/device_sync/domain/device_sync_service.dart';
import '../features/downloads/data/dio_download_manager.dart';
import '../features/downloads/domain/download_manager.dart';
import '../features/favourites/data/local_favourites_repository.dart';
import '../features/favourites/domain/favourites_repository.dart';
import '../features/feedback/data/outbox_feedback_repository.dart';
import '../features/feedback/domain/feedback.dart';
import '../features/library/data/cached_catalog_repository.dart';
import '../features/library/data/demo_catalog_repository.dart';
import '../features/library/data/supabase_catalog_repository.dart';
import '../features/library/domain/catalog_repository.dart';
import '../features/library/domain/recommendation_service.dart';
import '../features/player/data/download_aware_source_resolver.dart';
import '../features/player/data/just_audio_player_service.dart';
import '../features/player/domain/audio_player_service.dart';
import '../features/preferences/data/local_preferences_repository.dart';
import '../features/preferences/domain/preferences_repository.dart';

/// COMPOSITION ROOT
/// ----------------
/// The only place that knows which concrete class implements each interface.
/// Screens and controllers depend on the interfaces only (Dependency
/// Inversion), so swapping demo → Supabase, or adding Bluetooth in Phase 2,
/// is a one-line change here. Tests override these providers with fakes.

/// Null when Supabase keys are not configured → app runs in demo/offline mode.
final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);

final networkStatusProvider = Provider<NetworkStatus>(
  (ref) => ConnectivityNetworkStatus(),
);

final networkTypeProvider = StreamProvider<NetworkType>((ref) async* {
  final status = ref.watch(networkStatusProvider);
  yield await status.current();
  yield* status.changes;
});

final voiceGuideProvider = Provider<VoiceGuide>((ref) => TtsVoiceGuide());

final remoteSinkProvider = Provider<RemoteSink>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? NoopRemoteSink() : SupabaseRemoteSink(client);
});

final outboxProvider = Provider<Outbox>(
  (ref) => Outbox(
    ref.watch(storeProvider(StoreName.outbox)),
    ref.watch(remoteSinkProvider),
  ),
);

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final remote = client == null
      ? DemoCatalogRepository()
      : SupabaseCatalogRepository(client);
  return CachedCatalogRepository(
    remote,
    ref.watch(storeProvider(StoreName.catalog)),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null
      ? LocalAuthRepository(ref.watch(storeProvider(StoreName.settings)))
      : SupabaseAuthRepository(client);
});

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => LocalPreferencesRepository(
    ref.watch(storeProvider(StoreName.settings)),
    ref.watch(outboxProvider),
  ),
);

final favouritesRepositoryProvider = Provider<FavouritesRepository>(
  (ref) => LocalFavouritesRepository(
    ref.watch(storeProvider(StoreName.favourites)),
    ref.watch(outboxProvider),
  ),
);

final feedbackRepositoryProvider = Provider<FeedbackRepository>(
  (ref) => OutboxFeedbackRepository(ref.watch(outboxProvider)),
);

final playEventLoggerProvider = Provider<PlayEventLogger>(
  (ref) => OutboxPlayEventLogger(ref.watch(outboxProvider)),
);

/// App documents folder, resolved once in bootstrap().
final documentsDirectoryProvider = Provider<Directory>(
  (ref) => throw UnimplementedError('override in bootstrap()'),
);

final downloadManagerProvider = Provider<DownloadManager>(
  (ref) => DioDownloadManager(
    dio: Dio(),
    index: ref.watch(storeProvider(StoreName.downloads)),
    documents: ref.watch(documentsDirectoryProvider),
  ),
);

final audioPlayerServiceProvider = Provider<AudioPlayerService>((ref) {
  final service = JustAudioPlayerService(
    DownloadAwareSourceResolver(ref.watch(downloadManagerProvider)),
  );
  ref.onDispose(service.dispose);
  return service;
});

final recommendationServiceProvider = Provider<RecommendationService>(
  (ref) => const RuleBasedRecommendationService(),
);

final deviceSyncServiceProvider = Provider<DeviceSyncService>(
  (ref) => UnsupportedDeviceSyncService(),
);
