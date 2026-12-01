import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/playback_state.dart';

final playbackStateProvider = StreamProvider<PlaybackState>((ref) async* {
  final player = ref.watch(audioPlayerServiceProvider);
  yield player.state;
  yield* player.states;
});

/// Convenience: never null for the UI.
final playbackProvider = Provider<PlaybackState>(
  (ref) => ref.watch(playbackStateProvider).value ?? PlaybackState.idle,
);
