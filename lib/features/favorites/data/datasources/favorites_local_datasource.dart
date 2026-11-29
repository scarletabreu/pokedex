import '../../../../core/database/daos/favorite_dao.dart';

class FavoritesLocalDataSource {
  final FavoriteDao dao;

  const FavoritesLocalDataSource(this.dao);

  Stream<Set<int>> watchIds() {
    return dao.watchAll().map(
      (rows) => {for (final row in rows) row.pokemonId},
    );
  }

  Future<void> toggle(int pokemonId) => dao.toggle(pokemonId);
}
