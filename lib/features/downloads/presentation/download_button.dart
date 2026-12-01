import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../library/domain/song.dart';
import 'downloads_controller.dart';

/// Shows: arrow (not saved) → progress ring (saving) → green tick (saved).
class DownloadButton extends ConsumerWidget {
  const DownloadButton({super.key, required this.song});

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(downloadsControllerProvider);
    final progress = state.progress[song.id];
    if (state.isSaved(song.id)) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Icon(Icons.download_done_rounded, color: Colors.green, size: 30),
      );
    }
    if (progress != null) {
      return Padding(
        padding: const EdgeInsets.all(14),
        child: SizedBox.square(
          dimension: 26,
          child: CircularProgressIndicator(
            value: progress == 0 ? null : progress,
            strokeWidth: 3,
          ),
        ),
      );
    }
    return IconButton(
      tooltip: AppLocalizations.of(context).saveForOffline,
      iconSize: 30,
      icon: Icon(
        state.failed.contains(song.id)
            ? Icons.sync_problem_rounded
            : Icons.download_rounded,
        color: state.failed.contains(song.id) ? Colors.orange : null,
      ),
      onPressed: () =>
          ref.read(downloadsControllerProvider.notifier).download(song),
    );
  }
}
