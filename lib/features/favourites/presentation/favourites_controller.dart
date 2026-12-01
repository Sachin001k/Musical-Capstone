import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';

/// Song ids marked with a heart (SW-US5).
class FavouritesController extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.watch(favouritesRepositoryProvider).load();

  Future<void> toggle(String songId) async {
    final repo = ref.read(favouritesRepositoryProvider);
    if (state.contains(songId)) {
      state = {...state}..remove(songId);
      await repo.remove(songId);
    } else {
      state = {...state, songId};
      await repo.add(songId);
    }
  }
}

final favouritesControllerProvider =
    NotifierProvider<FavouritesController, Set<String>>(
      FavouritesController.new,
    );
