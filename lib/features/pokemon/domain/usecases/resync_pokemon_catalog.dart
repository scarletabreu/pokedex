import '../repositories/pokemon_repository.dart';

class ResyncPokemonCatalog {
  final PokemonRepository repository;

  const ResyncPokemonCatalog(this.repository);

  Future<void> call() {
    return repository.resyncCatalog();
  }
}
