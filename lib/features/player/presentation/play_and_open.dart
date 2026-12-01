import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../library/domain/song.dart';

bool _opening = false;

/// Starts [songs] from [startIndex] and opens Now Playing. A second tap while
/// the first is still loading is ignored, so we never stack two player
/// screens or interrupt our own load. Now Playing shows any load error.
Future<void> playAndOpen(
  BuildContext context,
  WidgetRef ref,
  List<Song> songs, {
  int startIndex = 0,
}) async {
  if (_opening || songs.isEmpty) return;
  _opening = true;
  try {
    await ref
        .read(audioPlayerServiceProvider)
        .playQueue(songs, startIndex: startIndex);
    if (context.mounted) await context.push(Routes.player);
  } finally {
    _opening = false;
  }
}
