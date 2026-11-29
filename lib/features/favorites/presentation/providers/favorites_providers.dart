import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/database_providers.dart';
import '../../data/datasources/favorites_local_datasource.dart';
import '../../data/repositories/favorites_repository_impl.dart';
import '../../domain/repositories/favorites_repositories.dart';
import '../../domain/usecases/toggle_favorites.dart';
import '../../domain/usecases/watch_favorites.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FavoritesRepositoryImpl(
    FavoritesLocalDataSource(ref.watch(favoriteDaoProvider)),
  );
});

final toggleFavoritesProvider = Provider<ToggleFavorites>((ref) {
  return ToggleFavorites(ref.watch(favoritesRepositoryProvider));
});

final favoriteIdsProvider = StreamProvider.autoDispose<Set<int>>((ref) {
  return WatchFavorites(ref.watch(favoritesRepositoryProvider))();
});
