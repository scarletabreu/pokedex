import '../repositories/favorites_repositories.dart';

class WatchFavorites {
  final FavoritesRepository repository;

  const WatchFavorites(this.repository);

  Stream<Set<int>> call() => repository.watchIds();
}
