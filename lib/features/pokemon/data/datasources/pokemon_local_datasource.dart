import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../models/pokemon_dto.dart';
import '../../../../core/database/daos/pokemon_dao.dart';
import '../models/pokemon_detail_dto.dart';

abstract interface class PokemonLocalDataSource {
  Stream<List<PokemonCatalogRecord>> watchCatalog();
  Future<void> saveCatalogPage({
    required List<PokemonDto> pokemons,
    required int limit,
    required int offset,
  });
  Future<int> getNextCatalogOffset({required int pageSize});
  Future<void> savePokemonDetail(PokemonDetailDto detail);
  Stream<PokemonDetailRecord?> watchDetailById(int id);
}

class DriftPokemonLocalDataSource implements PokemonLocalDataSource {
  final AppDatabase db;

  DriftPokemonLocalDataSource(this.db);

  @override
  Stream<List<PokemonCatalogRecord>> watchCatalog() {
    return db.pokemonDao.watchCatalog();
  }

  @override
  Stream<PokemonDetailRecord?> watchDetailById(int id) {
    return db.pokemonDao.watchDetailById(id);
  }

  @override
  Future<void> savePokemonDetail(PokemonDetailDto detail) async {
    final now = DateTime.now().toUtc();

    await db.transaction(() async {
      final pokemon = await db.pokemonDao.getById(detail.id);

      if (pokemon == null) {
        throw StateError(
          'No existe el Pokémon ${detail.id} en el catálogo local.',
        );
      }

      // Un Pokémon puede aprender el mismo movimiento en muchas versiones:
      // el movimiento y su tipo solo se guardan una vez.
      final moveTypesById = <int, String>{};
      final movesById = <int, PokemonMoveDto>{};

      for (final move in detail.moves) {
        moveTypesById[move.typeId] = move.typeName;
        movesById.putIfAbsent(move.id, () => move);
      }

      // Un solo viaje al aislado de SQLite en lugar de miles de sentencias.
      // El orden importa por las llaves foráneas: primero los padres.
      await db.batch((batch) {
        batch.update(
          db.pokemons,
          PokemonsCompanion(
            height: Value(detail.height),
            weight: Value(detail.weight),
            updatedAt: Value(now),
          ),
          where: (row) => row.id.equals(detail.id),
        );

        // Estadísticas.
        batch.deleteWhere(
          db.pokemonStats,
              (row) => row.pokemonId.equals(detail.id),
        );
        batch.insertAll(db.pokemonStats, [
          for (final stat in detail.stats)
            PokemonStatsCompanion.insert(
              pokemonId: detail.id,
              statName: stat.name,
              baseValue: stat.baseValue,
            ),
        ]);

        // Habilidades.
        batch.insertAllOnConflictUpdate(db.abilities, [
          for (final ability in detail.abilities)
            AbilitiesCompanion.insert(
              id: Value(ability.id),
              name: ability.name,
            ),
        ]);
        batch.deleteWhere(
          db.pokemonAbilities,
              (row) => row.pokemonId.equals(detail.id),
        );
        batch.insertAllOnConflictUpdate(db.pokemonAbilities, [
          for (final ability in detail.abilities)
            PokemonAbilitiesCompanion.insert(
              pokemonId: detail.id,
              abilityId: ability.id,
              slot: ability.slot,
              isHidden: Value(ability.isHidden),
            ),
        ]);

        // Movimientos: tipos -> movimientos -> relación con el Pokémon.
        batch.insertAllOnConflictUpdate(db.types, [
          for (final entry in moveTypesById.entries)
            TypesCompanion.insert(id: Value(entry.key), name: entry.value),
        ]);
        batch.insertAllOnConflictUpdate(db.moves, [
          for (final move in movesById.values)
            MovesCompanion.insert(
              id: Value(move.id),
              name: move.name,
              typeId: Value(move.typeId),
              power: Value(move.power),
              accuracy: Value(move.accuracy),
              pp: Value(move.pp),
            ),
        ]);
        batch.deleteWhere(
          db.pokemonMoves,
              (row) => row.pokemonId.equals(detail.id),
        );
        batch.insertAllOnConflictUpdate(db.pokemonMoves, [
          for (final move in detail.moves)
            PokemonMovesCompanion.insert(
              pokemonId: detail.id,
              moveId: move.id,
              versionGroupId: move.versionGroupId,
              method: move.learnMethod,
              levelLearnedAt: Value(move.levelLearnedAt),
            ),
        ]);

        // Especies de la cadena evolutiva y sus relaciones.
        batch.insertAllOnConflictUpdate(db.pokemonSpecies, [
          for (final species in detail.species)
            PokemonSpeciesCompanion.insert(
              id: Value(species.id),
              name: species.name,
              generationId: Value(species.generationId),
              evolutionChainId: Value(species.evolutionChainId),
              isLegendary: Value(species.isLegendary),
              isMythical: Value(species.isMythical),
            ),
        ]);
        batch.insertAllOnConflictUpdate(db.evolutionLinks, [
          for (final evolution in detail.evolutions)
            EvolutionLinksCompanion.insert(
              fromSpeciesId: evolution.fromSpeciesId,
              toSpeciesId: evolution.toSpeciesId,
              trigger: evolution.trigger,
              minLevel: Value(evolution.minLevel),
              itemName: Value(evolution.itemName),
              minHappiness: Value(evolution.minHappiness),
              timeOfDay: Value(evolution.timeOfDay),
              conditionsJson: Value(
                evolution.conditions.isEmpty
                    ? null
                    : jsonEncode(evolution.conditions),
              ),
            ),
        ]);

        // Formas.
        batch.deleteWhere(
          db.pokemonForms,
              (row) => row.pokemonId.equals(detail.id),
        );
        batch.insertAllOnConflictUpdate(db.pokemonForms, [
          for (final form in detail.forms)
            PokemonFormsCompanion.insert(
              id: Value(form.id),
              pokemonId: form.pokemonId,
              name: form.name,
              formName: Value(form.formName),
              imageUrl: const Value(null),
              isDefault: Value(form.isDefault),
              isMega: Value(form.isMega),
              isBattleOnly: Value(form.isBattleOnly),
              formOrder: Value(form.formOrder),
              versionGroupId: Value(form.versionGroupId),
            ),
        ]);
      });
    });
  }

  @override
  Future<int> getNextCatalogOffset({required int pageSize}) {
    return db.pokemonDao.getNextCatalogOffset(pageSize: pageSize);
  }

  @override
  Future<void> saveCatalogPage({
    required List<PokemonDto> pokemons,
    required int limit,
    required int offset,
  }) async {
    if (limit <= 0 || offset < 0) {
      throw ArgumentError(
        'Parametros de la página inválidos: limit=$limit, offset=$offset',
      );
    }

    if (pokemons.length > limit) {
      throw ArgumentError(
        'La página excede el límite de pedido: limit=$limit, pokemons=${pokemons.length}',
      );
    }

    final uniqueIds = pokemons.map((p) => p.id).toSet();
    if (uniqueIds.length != pokemons.length) {
      throw ArgumentError(
        'IDs de Pokémon duplicados en la página: ${pokemons.map((p) => p.id)}',
      );
    }

    final now = DateTime.now().toUtc();
    final pageKey = 'catalog:$limit:$offset';

    final speciesById = <int, String>{};
    final typesById = <int, String>{};

    for (final pokemon in pokemons) {
      speciesById[pokemon.speciesId] = pokemon.speciesName;

      for (final type in pokemon.types) {
        typesById[type.id] = type.name;
      }
    }

    final pokemonIds = [for (final pokemon in pokemons) pokemon.id];

    await db.transaction(() async {
      // Toda la página en un solo viaje a SQLite (antes eran ~9 sentencias
      // por Pokémon, esperadas una a una). Padres primero por las llaves
      // foráneas.
      await db.batch((batch) {
        batch.insertAllOnConflictUpdate(db.pokemonSpecies, [
          for (final entry in speciesById.entries)
            PokemonSpeciesCompanion.insert(
              id: Value(entry.key),
              name: entry.value,
            ),
        ]);

        batch.insertAllOnConflictUpdate(db.types, [
          for (final entry in typesById.entries)
            TypesCompanion.insert(id: Value(entry.key), name: entry.value),
        ]);

        batch.insertAllOnConflictUpdate(db.pokemons, [
          for (final pokemon in pokemons)
            PokemonsCompanion.insert(
              id: Value(pokemon.id),
              speciesId: Value(pokemon.speciesId),
              name: pokemon.name,
              isDefault: Value(pokemon.isDefault),
              updatedAt: now,
            ),
        ]);

        batch.deleteWhere(
          db.pokemonTypes,
              (row) => row.pokemonId.isIn(pokemonIds),
        );

        batch.insertAll(db.pokemonTypes, [
          for (final pokemon in pokemons)
            for (final type in pokemon.types)
              PokemonTypesCompanion.insert(
                pokemonId: pokemon.id,
                typeId: type.id,
                slot: type.slot,
              ),
        ]);

        // El upsert solo toca remote_url: no pisa local_path ni cached_at.
        batch.insertAllOnConflictUpdate(db.pokemonImages, [
          for (final pokemon in pokemons)
            if (pokemon.imageUrl != null)
              PokemonImagesCompanion.insert(
                pokemonId: pokemon.id,
                kind: 'official',
                remoteUrl: Value(pokemon.imageUrl),
              ),
        ]);
      });

      await db
          .into(db.catalogPages)
          .insertOnConflictUpdate(
        CatalogPagesCompanion.insert(
          pageKey: pageKey,
          offset: offset,
          pageSize: limit,
          returnedCount: pokemons.length,
          fetchedAt: now,
        ),
      );

      await db
          .into(db.syncMetadata)
          .insertOnConflictUpdate(
        SyncMetadataCompanion.insert(
          resourceKey: pageKey,
          status: 'completed',
          lastAttemptAt: Value(now),
          lastSuccessAt: Value(now),
          lastError: const Value(null),
          failureCount: const Value(0),
        ),
      );
    });
  }
}