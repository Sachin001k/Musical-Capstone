abstract interface class FavouritesRepository {
  Set<String> load();
  Future<void> add(String songId);
  Future<void> remove(String songId);
}
