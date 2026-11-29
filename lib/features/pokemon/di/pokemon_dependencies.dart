import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/graphql_providers.dart';
import '../data/repositories/pokemon_repository_impl.dart';
import '../domain/repositories/pokemon_repository.dart';
import '../domain/usecases/refresh_pokemon_catalog.dart';
import '../domain/usecases/refresh_pokemon_detail.dart';
import '../domain/usecases/resync_pokemon_catalog.dart';
import '../domain/usecases/watch_pokemon_catalog.dart';
import '../domain/usecases/watch_pokemon_detail.dart';

/// Repositorio principal de Pokémon.
final pokemonRepositoryProvider = Provider<PokemonRepository>((ref) {
  return PokemonRepositoryImpl(
    local: ref.watch(pokemonLocalDataSourceProvider),
    catalogSync: ref.watch(catalogSyncRepositoryProvider),
  );
});

/// Observa el catálogo local.
final watchPokemonCatalogUseCaseProvider = Provider<WatchPokemonCatalog>((ref) {
  return WatchPokemonCatalog(ref.watch(pokemonRepositoryProvider));
});

/// Observa el detalle local de un Pokémon.
final watchPokemonDetailUseCaseProvider = Provider<WatchPokemonDetail>((ref) {
  return WatchPokemonDetail(ref.watch(pokemonRepositoryProvider));
});

/// Actualiza el catálogo, continuando desde el siguiente bloque pendiente.
final refreshPokemonCatalogUseCaseProvider = Provider<RefreshPokemonCatalog>((
  ref,
) {
  return RefreshPokemonCatalog(ref.watch(pokemonRepositoryProvider));
});

/// Actualiza el detalle de un Pokémon.
final refreshPokemonDetailUseCaseProvider = Provider<RefreshPokemonDetail>((
  ref,
) {
  return RefreshPokemonDetail(ref.watch(pokemonRepositoryProvider));
});

/// Reinicia la sincronización del catálogo desde el principio.
final resyncPokemonCatalogUseCaseProvider = Provider<ResyncPokemonCatalog>((
  ref,
) {
  return ResyncPokemonCatalog(ref.watch(pokemonRepositoryProvider));
});
