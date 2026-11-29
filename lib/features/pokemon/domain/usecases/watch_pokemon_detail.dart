import '../entities/pokemon.dart';
import '../repositories/pokemon_repository.dart';

class WatchPokemonDetail {
  final PokemonRepository repository;

  const WatchPokemonDetail(this.repository);

  Stream<Pokemon?> call(int id) {
    return repository.watchById(id);
  }
}
