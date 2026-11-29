abstract interface class FavoritesRepository {
  Stream<Set<int>> watchIds();
  Future<void> toggle(int pokemonId);
}
