import '../repositories/pokemon_repository.dart';

class RefreshPokemonDetail {
  final PokemonRepository repository;

  const RefreshPokemonDetail(this.repository);

  Future<void> call(int id) {
    return repository.refreshPokemonDetail(id);
  }
}
