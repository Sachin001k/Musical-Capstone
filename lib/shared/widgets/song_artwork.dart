import 'package:flutter/material.dart';

import '../../features/library/domain/song.dart';

/// Picture for a song. Falls back to the mood colour + icon, so the app looks
/// right offline and before real artwork is uploaded.
class SongArtwork extends StatelessWidget {
  const SongArtwork({
    super.key,
    required this.song,
    this.size = 56,
    this.radius = 16,
  });

  final Song song;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [song.mood.color.withValues(alpha: 0.65), song.mood.color],
        ),
      ),
      child: Center(
        child: Icon(song.mood.icon, color: Colors.white, size: size * 0.5),
      ),
    );
    final url = song.imageUrl;
    return SizedBox.square(
      dimension: size,
      child: url == null
          ? fallback
          : ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }
}
