import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql/client.dart';

import '../network/graphql_client_factory.dart';
import 'database_providers.dart';
import 'sync_providers.dart';

import '../../features/pokemon/data/datasources/pokemon_local_datasource.dart';
import '../../features/pokemon/data/datasources/pokemon_remote_datasource.dart';
import '../../features/pokemon/data/repositories/catalog_sync_repository.dart';

import 'package:http/http.dart' as http;

import '../../features/pokemon/data/datasources/pokemon_supplement_remote_datasource.dart';

final graphQLClientProvider = Provider<GraphQLClient>((ref) {
  return GraphQLClientFactory.create();
});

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
