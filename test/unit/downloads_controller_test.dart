import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musical_capstone/app/providers.dart';
import 'package:musical_capstone/core/storage/key_value_store.dart';
import 'package:musical_capstone/core/storage/stores.dart';
import 'package:musical_capstone/features/downloads/presentation/downloads_controller.dart';
import 'package:musical_capstone/features/library/domain/mood.dart';
import 'package:musical_capstone/features/library/domain/song.dart';

import '../helpers/fakes.dart';

void main() {
  late ProviderContainer container;
  late FakeDownloadManager manager;
  late FakeAudioPlayerService player;
  const song = Song(
    id: 's1',
    title: 'S1',
    mood: Mood.calm,
    audioUrl: 'https://x/s1.mp3',
  );

  setUp(() {
    manager = FakeDownloadManager();
    player = FakeAudioPlayerService();
    container = ProviderContainer(
      overrides: [
        storesProvider.overrideWithValue({
          for (final n in StoreName.values) n: InMemoryKeyValueStore(),
        }),
        downloadManagerProvider.overrideWithValue(manager),
        audioPlayerServiceProvider.overrideWithValue(player),
      ],
    );
    addTearDown(container.dispose);
  });

  DownloadsController controller() =>
      container.read(downloadsControllerProvider.notifier);

  test('auto-save does not bring back a song she deleted', () async {
    await controller().autoSave([song]);
    expect(manager.saved, contains('s1'));

    await controller().delete('s1');
    await controller().autoSave([song]);
    expect(manager.saved, isNot(contains('s1')));
  });

  test('saving it again by hand re-enables auto-save', () async {
    await controller().delete('s1'); // she deleted it once
    await controller().download(song); // ...then saved it by hand again
    await manager.delete('s1'); // the phone later cleared the file
    container.invalidate(downloadsControllerProvider); // next app start

    await controller().autoSave([song]);
    expect(manager.saved, contains('s1'));
  });

  test('deleting a song in the playing queue rebuilds the queue', () async {
    await controller().download(song);
    await player.playQueue([song]);
    await player.seek(const Duration(seconds: 30));
    var reloads = 0;
    final sub = player.states.listen((s) {
      if (s.position == const Duration(seconds: 30) && s.playing) reloads++;
    });

    await controller().delete('s1');
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(reloads, 1);
    expect(player.state.current, song);
  });
}
