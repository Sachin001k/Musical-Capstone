import 'package:flutter_test/flutter_test.dart';
import 'package:musical_capstone/core/storage/key_value_store.dart';
import 'package:musical_capstone/features/library/data/cached_catalog_repository.dart';
import 'package:musical_capstone/features/library/data/demo_catalog_repository.dart';
import 'package:musical_capstone/features/library/domain/catalog.dart';
import 'package:musical_capstone/features/library/domain/catalog_repository.dart';

class _Switchable implements CatalogRepository {
  _Switchable(this.inner);
  final CatalogRepository inner;
  bool online = true;

  @override
  Future<Catalog> fetchCatalog() =>
      online ? inner.fetchCatalog() : Future.error(Exception('offline'));
}

void main() {
  test('returns the last saved catalog when the network fails', () async {
    final remote = _Switchable(DemoCatalogRepository());
    final repo = CachedCatalogRepository(remote, InMemoryKeyValueStore());

    final online = await repo.fetchCatalog();
    remote.online = false;
    final offline = await repo.fetchCatalog();

    expect(offline.songs.map((s) => s.id), online.songs.map((s) => s.id));
  });

  test('throws when offline and nothing was ever saved', () {
    final remote = _Switchable(DemoCatalogRepository())..online = false;
    expect(
      CachedCatalogRepository(remote, InMemoryKeyValueStore()).fetchCatalog(),
      throwsException,
    );
  });
}
