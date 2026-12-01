import 'package:flutter_riverpod/misc.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/env.dart';
import '../core/storage/hive_key_value_store.dart';
import '../core/storage/key_value_store.dart';
import '../core/storage/stores.dart';
import 'providers.dart';

/// Everything that must be ready BEFORE the first frame. Returns the provider
/// overrides that plug real infrastructure into the app.
Future<List<Override>> bootstrap() async {
  await JustAudioBackground.init(
    androidNotificationChannelId: 'org.samriddhi.musical_capstone.audio',
    androidNotificationChannelName: 'Music playback',
    androidNotificationOngoing: true,
  );

  await HiveKeyValueStore.initialise();
  final stores = <StoreName, KeyValueStore>{
    for (final name in StoreName.values)
      name: await HiveKeyValueStore.open(name.name),
  };

  SupabaseClient? client;
  if (Env.hasSupabase) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseKey,
    );
    client = Supabase.instance.client;
  }

  return [
    storesProvider.overrideWithValue(stores),
    supabaseClientProvider.overrideWithValue(client),
    documentsDirectoryProvider.overrideWithValue(
      await getApplicationDocumentsDirectory(),
    ),
  ];
}
