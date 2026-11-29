import '../repositories/favorites_repositories.dart';

class ToggleFavorites {
  final FavoritesRepository repository;

  const ToggleFavorites(this.repository);

  Future<void> call(int pokemonId) => repository.toggle(pokemonId);
}
