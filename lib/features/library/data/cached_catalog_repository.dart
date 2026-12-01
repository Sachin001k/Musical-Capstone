import '../../../core/storage/key_value_store.dart';
import '../domain/catalog.dart';
import '../domain/catalog_repository.dart';

/// Decorator (Open/Closed): adds offline caching to ANY [CatalogRepository]
/// without changing it. Network first; falls back to the last saved copy.
class CachedCatalogRepository implements CatalogRepository {
  CachedCatalogRepository(this._remote, this._cache);

  final CatalogRepository _remote;
  final KeyValueStore _cache;
  static const _key = 'catalog';

  Catalog? get cached {
    final json = _cache.readJson(_key);
    return json == null ? null : Catalog.fromJson(json);
  }

  @override
  Future<Catalog> fetchCatalog() async {
    try {
      final fresh = await _remote.fetchCatalog();
      await _cache.writeJson(_key, fresh.toJson());
      return fresh;
    } catch (_) {
      final fallback = cached;
      if (fallback != null) return fallback;
      rethrow;
    }
  }
}
