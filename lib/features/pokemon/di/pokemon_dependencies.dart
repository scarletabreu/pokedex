import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/connectivity/connection_status.dart';
import '../../../core/di/core_providers.dart';
import '../../../core/di/database_providers.dart';
import '../../../core/di/graphql_providers.dart';
import '../../../core/di/sync_providers.dart';
import '../data/datasources/pokemon_local_datasource.dart';
import '../data/datasources/pokemon_remote_datasource.dart';
import '../data/datasources/pokemon_supplement_remote_datasource.dart';
import '../data/repositories/catalog_sync_repository.dart';
import '../data/repositories/pokemon_repository_impl.dart';
import '../domain/repositories/pokemon_repository.dart';
import '../domain/usecases/refresh_pokemon_catalog.dart';
import '../domain/usecases/refresh_pokemon_detail.dart';
import '../domain/usecases/resync_pokemon_catalog.dart';
import '../domain/usecases/watch_pokemon_catalog.dart';
import '../domain/usecases/watch_pokemon_detail.dart';

final pokemonRemoteDataSourceProvider = Provider<PokemonRemoteDataSource>((
  ref,
) {
  return GraphQLPokemonRemoteDataSource(ref.watch(graphQLClientProvider));
});

final pokemonLocalDataSourceProvider = Provider<PokemonLocalDataSource>((ref) {
  return DriftPokemonLocalDataSource(ref.watch(appDatabaseProvider));
});

final pokemonSupplementRemoteDataSourceProvider =
    Provider<PokemonSupplementRemoteDataSource>((ref) {
      final client = http.Client();

      ref.onDispose(client.close);

      return PokeApiSupplementRemoteDataSource(client);
    });

final catalogSyncRepositoryProvider = Provider<CatalogSyncRepository>((ref) {
  return CatalogSyncRepository(
    remote: ref.watch(pokemonRemoteDataSourceProvider),
    supplementRemote: ref.watch(pokemonSupplementRemoteDataSourceProvider),
    local: ref.watch(pokemonLocalDataSourceProvider),
    syncMetadataDao: ref.watch(syncMetadataDaoProvider),
    coordinator: ref.watch(syncCoordinatorProvider),
  );
});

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

final syncActivityProvider = StreamProvider<bool>((ref) {
  return ref.watch(catalogSyncRepositoryProvider).watchSyncActivity();
});

/// Estado de conexión combinado con la actividad de sincronización Pokémon.
final connectionStatusProvider = Provider<AsyncValue<ConnectionStatus>>((ref) {
  final connection = ref.watch(serviceConnectionProvider);
  final syncing = ref.watch(syncActivityProvider).asData?.value ?? false;
  return connection.whenData((status) {
    if (status == ConnectionStatus.online && syncing) {
      return ConnectionStatus.syncing;
    }
    return status;
  });
});

final lastCatalogSyncProvider = StreamProvider<DateTime?>((ref) {
  return ref
      .watch(syncMetadataDaoProvider)
      .watch('catalog_sync')
      .map((metadata) => metadata?.lastSuccessAt)
      .distinct();
});
