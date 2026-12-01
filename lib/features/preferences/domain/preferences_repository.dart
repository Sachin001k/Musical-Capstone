import 'preferences.dart';

abstract interface class PreferencesRepository {
  /// Null until the user has answered (or skipped) the picture questions.
  Preferences? load();
  Future<void> save(Preferences preferences);
}
