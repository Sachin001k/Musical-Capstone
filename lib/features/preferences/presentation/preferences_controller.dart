import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/preferences.dart';

class PreferencesController extends Notifier<Preferences?> {
  @override
  Preferences? build() => ref.watch(preferencesRepositoryProvider).load();

  Future<void> save(Preferences preferences) async {
    await ref.read(preferencesRepositoryProvider).save(preferences);
    state = preferences;
  }
}

final preferencesControllerProvider =
    NotifierProvider<PreferencesController, Preferences?>(
      PreferencesController.new,
    );
