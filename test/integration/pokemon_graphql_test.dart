import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/network/graphql_client_factory.dart';
import 'package:pokedex/core/sync/sync_coordinator.dart';
import 'package:pokedex/features/pokemon/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex/features/pokemon/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex/features/pokemon/data/datasources/pokemon_supplement_remote_datasource.dart';
import 'package:pokedex/features/pokemon/data/repositories/catalog_sync_repository.dart';
import 'package:pokedex/core/database/daos/sync_metadata_dao.dart';

void main() {
  test(
    'descarga páginas reales y repara el catálogo al actualizar el detalle',
    () async {
      final database = AppDatabase(NativeDatabase.memory());

      final supplementClient = http.Client();
      final coordinator = SyncCoordinator();
      try {
        final client = GraphQLClientFactory.create();
        addTearDown(client.link.dispose);

        final repository = CatalogSyncRepository(
          remote: GraphQLPokemonRemoteDataSource(client),
          local: DriftPokemonLocalDataSource(database),
          syncMetadataDao: SyncMetadataDao(database),
          supplementRemote: PokeApiSupplementRemoteDataSource(supplementClient),
          coordinator: coordinator,
        );

        final firstCount = await repository.syncPage(limit: 10, offset: 0);

        final secondCount = await repository.syncPage(limit: 10, offset: 10);

        final pokemons = await database.select(database.pokemons).get();

        final pages = await database.select(database.catalogPages).get();

        expect(firstCount, 10);
        expect(secondCount, 10);
        expect(pokemons.length, 20);
        expect(pokemons.map((p) => p.id).toSet().length, 20);
        expect(pages.length, 2);

        await repository.syncPage(limit: 10, offset: 0);

        final afterResync = await database.select(database.pokemons).get();

        expect(afterResync.length, 20);

        final original = pokemons.firstWhere((pokemon) => pokemon.id == 1);
        await database.favoriteDao.toggle(original.id);
        await (database.update(database.pokemons)
              ..where((row) => row.id.equals(original.id)))
            .write(const PokemonsCompanion(name: Value('alterado')));

        await repository.syncPokemonDetail(id: original.id);

        final repaired = await database.pokemonDao.getById(original.id);
        expect(repaired?.name, original.name);
        expect(
          await database.favoriteDao.watchIsFavorite(original.id).first,
          isTrue,
        );

        final detail = (await database.pokemonDao
            .watchDetailById(original.id)
            .first)!;
        expect(detail.shinyUrl, startsWith('https://'));
        expect(
          detail.abilities.any(
            (ability) => ability.effectEs != null || ability.effectEn != null,
          ),
          isTrue,
        );
        expect(
          detail.moves.map((move) => move.versionGroupId).toSet().length,
          greaterThan(1),
        );
        expect(
          detail.moves.map((move) => move.learnMethod).toSet(),
          containsAll(['level-up', 'machine']),
        );
        expect(
          detail.moves.map((move) => move.id).toSet().length,
          lessThan(detail.moves.length),
        );

        await repository.syncPokemonDetail(id: 493);
        final arceus = (await database.pokemonDao.watchDetailById(493).first)!;
        final bug = arceus.forms.firstWhere((form) => form.formName == 'bug');
        expect(bug.types, contains('bug'));
        expect(bug.imageUrl, startsWith('https://'));
      } finally {
        coordinator.dispose();
        supplementClient.close();
        await database.close();
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
