import '../../domain/repositories/favorites_repositories.dart';
import '../datasources/favorites_local_datasource.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesLocalDataSource local;

  const FavoritesRepositoryImpl(this.local);

  @override
  Stream<Set<int>> watchIds() => local.watchIds();

  @override
  Future<void> toggle(int pokemonId) => local.toggle(pokemonId);
}
