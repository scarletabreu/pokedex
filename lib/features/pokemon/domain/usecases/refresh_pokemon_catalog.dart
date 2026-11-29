import '../repositories/pokemon_repository.dart';

class RefreshPokemonCatalog {
  final PokemonRepository repository;

  const RefreshPokemonCatalog(this.repository);

  Future<void> call() {
    return repository.refreshCatalog();
  }
}
