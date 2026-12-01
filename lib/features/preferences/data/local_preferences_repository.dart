import '../../../core/storage/key_value_store.dart';
import '../../../core/sync/outbox.dart';
import '../domain/preferences.dart';
import '../domain/preferences_repository.dart';

/// Saved on the phone immediately, synced to the server via the outbox.
class LocalPreferencesRepository implements PreferencesRepository {
  LocalPreferencesRepository(this._store, this._outbox);

  final KeyValueStore _store;
  final Outbox _outbox;
  static const _key = 'preferences';

  @override
  Preferences? load() {
    final json = _store.readJson(_key);
    return json == null ? null : Preferences.fromJson(json);
  }

  @override
  Future<void> save(Preferences preferences) async {
    await _store.writeJson(_key, preferences.toJson());
    await _outbox.enqueue('preferences', OutboxOp.upsert, preferences.toJson());
  }
}
