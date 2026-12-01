import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musical_capstone/app/app.dart';
import 'package:musical_capstone/app/providers.dart';
import 'package:musical_capstone/core/storage/key_value_store.dart';
import 'package:musical_capstone/core/storage/stores.dart';
import 'package:musical_capstone/core/voice/voice_guide.dart';

import 'fakes.dart';

class TestHarness {
  final stores = {for (final n in StoreName.values) n: InMemoryKeyValueStore()};
  final player = FakeAudioPlayerService();
  final network = FakeNetworkStatus();
  final downloads = FakeDownloadManager();

  KeyValueStore store(StoreName name) => stores[name]!;

  /// Pretend onboarding already happened.
  Future<void> completeOnboarding({String language = 'en'}) async {
    await store(StoreName.settings).write('locale', language);
    await store(StoreName.settings).write('local_user_id', 'guest-test');
    await store(
      StoreName.settings,
    ).writeJson('preferences', {'liked_moods': <String>[]});
  }

  Future<void> pump(WidgetTester tester) async {
    // Phone-sized screen (like a Pixel), not the default 800x600 test window.
    tester.view
      ..physicalSize = const Size(1080, 2424)
      ..devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storesProvider.overrideWithValue(stores),
          networkStatusProvider.overrideWithValue(network),
          audioPlayerServiceProvider.overrideWithValue(player),
          downloadManagerProvider.overrideWithValue(downloads),
          voiceGuideProvider.overrideWithValue(SilentVoiceGuide()),
        ],
        child: const MusicalApp(),
      ),
    );
    await tester.pumpAndSettle();
  }
}
