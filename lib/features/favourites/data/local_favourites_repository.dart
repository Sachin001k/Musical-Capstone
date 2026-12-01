import '../../../core/storage/key_value_store.dart';
import '../../../core/sync/outbox.dart';
import '../domain/favourites_repository.dart';

class LocalFavouritesRepository implements FavouritesRepository {
  LocalFavouritesRepository(this._store, this._outbox);

  final KeyValueStore _store;
  final Outbox _outbox;

  @override
  Set<String> load() => _store.keys.toSet();

  @override
  Future<void> add(String songId) async {
    await _store.write(songId, DateTime.now().toIso8601String());
    await _outbox.enqueue('favourites', OutboxOp.upsert, {'song_id': songId});
  }

  @override
  Future<void> remove(String songId) async {
    await _store.delete(songId);
    await _outbox.enqueue('favourites', OutboxOp.delete, {'song_id': songId});
  }
}
