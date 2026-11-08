import '../entities/pokemon.dart';

abstract interface class PokemonRepository {
  Stream<Pokemon?> watchById(int id);

  Future<void> refreshCatalog();

  Future<void> refreshPokemonDetail(int id);

  Stream<List<Pokemon>> watchLocalCatalog();

  Future<void> resyncCatalog();
}
