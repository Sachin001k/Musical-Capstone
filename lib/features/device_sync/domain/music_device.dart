/// The app's record of a physical player (class diagram: Music Device).
class MusicDevice {
  const MusicDevice({
    required this.id,
    required this.name,
    this.batteryPercent,
    this.songIds = const {},
  });

  final String id;
  final String name;
  final int? batteryPercent;
  final Set<String> songIds;
}
