import '../../library/domain/song.dart';
import '../domain/device_sync_service.dart';
import '../domain/music_device.dart';

/// Phase 1 placeholder. In Phase 2 add a `BluetoothDeviceSyncService`
/// (flutter_blue_plus + ESP32) implementing the same interface and swap it in
/// lib/app/providers.dart — no screen code needs to change.
class UnsupportedDeviceSyncService implements DeviceSyncService {
  @override
  bool get isSupported => false;

  @override
  Stream<List<MusicDevice>> scan() => const Stream.empty();

  @override
  Future<void> sendSongs(
    MusicDevice device,
    List<Song> songs, {
    void Function(double progress)? onProgress,
  }) => throw UnsupportedError('Device sync arrives in Phase 2');
}
