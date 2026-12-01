import 'catalog.dart';

/// Source of published music. Implementations: Supabase (remote), demo
/// (no backend yet) and a caching decorator for offline use.
abstract interface class CatalogRepository {
  Future<Catalog> fetchCatalog();
}
