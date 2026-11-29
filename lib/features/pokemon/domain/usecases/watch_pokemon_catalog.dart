import '../entities/pokemon.dart';
import '../repositories/pokemon_repository.dart';

class WatchPokemonCatalog {
  final PokemonRepository repository;

  const WatchPokemonCatalog(this.repository);

  Stream<List<Pokemon>> call() {
    return repository.watchLocalCatalog();
  }
}
