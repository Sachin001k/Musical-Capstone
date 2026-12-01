import 'package:flutter_test/flutter_test.dart';
import 'package:musical_capstone/features/device_sync/domain/device_sync_service.dart';
import 'package:musical_capstone/features/device_sync/domain/music_device.dart';
import 'package:musical_capstone/features/library/domain/mood.dart';
import 'package:musical_capstone/features/library/domain/song.dart';

void main() {
  test('only songs the device does not have are sent (PRD A8)', () {
    final songs = [
      for (final id in ['a', 'b', 'c'])
        Song(id: id, title: id, mood: Mood.calm, audioUrl: ''),
    ];
    const device = MusicDevice(id: 'd1', name: 'Player 1', songIds: {'a', 'c'});

    expect(songsToSend(device, songs).map((s) => s.id), ['b']);
  });
}
