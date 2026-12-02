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
      final catalog = detail.catalog;
      if (catalog != null) {
        await _repairCatalogRecords([catalog], now);
      }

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

        if (catalog != null) {
          batch.insertAllOnConflictUpdate(db.pokemonImages, [
            PokemonImagesCompanion.insert(
              pokemonId: detail.id,
              kind: 'shiny',
              remoteUrl: Value(detail.shinyUrl),
            ),
          ]);
        }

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
              effectEs: ability.effectEs == null
                  ? const Value.absent()
                  : Value(ability.effectEs),
              effectEn: ability.effectEn == null
                  ? const Value.absent()
                  : Value(ability.effectEn),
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
              genderRate: Value(species.genderRate),
              hasGenderDifferences: Value(species.hasGenderDifferences),
              habitatName: Value(species.habitatName),
            ),
        ]);

        // Grupos huevo de la especie actual.
        final currentSpecies = detail.species.firstWhere(
          (species) => species.id == pokemon.speciesId,
        );

        batch.insertAllOnConflictUpdate(db.eggGroups, [
          for (final group in currentSpecies.eggGroups)
            EggGroupsCompanion.insert(id: Value(group.id), name: group.name),
        ]);

        batch.deleteWhere(
          db.speciesEggGroups,
          (row) => row.speciesId.equals(currentSpecies.id),
        );

        batch.insertAllOnConflictUpdate(db.speciesEggGroups, [
          for (final group in currentSpecies.eggGroups)
            SpeciesEggGroupsCompanion.insert(
              speciesId: currentSpecies.id,
              eggGroupId: group.id,
            ),
        ]);

        // Apariciones en videojuegos.
        batch.deleteWhere(
          db.pokemonGameAppearances,
          (row) => row.pokemonId.equals(detail.id),
        );

        batch.insertAllOnConflictUpdate(db.pokemonGameAppearances, [
          for (final appearance in detail.gameAppearances)
            PokemonGameAppearancesCompanion.insert(
              pokemonId: detail.id,
              versionId: appearance.versionId,
              versionName: appearance.versionName,
              gameIndex: Value(appearance.gameIndex),
              generationId: Value(appearance.generationId),
              generationName: Value(appearance.generationName),
              versionGroupId: Value(appearance.versionGroupId),
              versionGroupName: Value(appearance.versionGroupName),
              regionName: Value(appearance.regionName),
              flavorTextEs: Value(appearance.flavorTextEs),
              flavorTextEn: Value(appearance.flavorTextEn),
            ),
        ]);

        // Sprites por generación y juego.
        batch.deleteWhere(
          db.pokemonGameSprites,
          (row) => row.pokemonId.equals(detail.id),
        );

        batch.insertAllOnConflictUpdate(db.pokemonGameSprites, [
          for (final sprite in detail.supplement.gameSprites)
            PokemonGameSpritesCompanion.insert(
              pokemonId: detail.id,
              generationKey: sprite.generationKey,
              generationName: sprite.generationName,
              gameKey: sprite.gameKey,
              gameName: sprite.gameName,
              frontDefault: Value(sprite.frontDefault),
              backDefault: Value(sprite.backDefault),
              frontShiny: Value(sprite.frontShiny),
              backShiny: Value(sprite.backShiny),
              frontFemale: Value(sprite.frontFemale),
              backFemale: Value(sprite.backFemale),
              frontShinyFemale: Value(sprite.frontShinyFemale),
              backShinyFemale: Value(sprite.backShinyFemale),
            ),
        ]);

        // Gritos.
        batch.insertAllOnConflictUpdate(
          db.pokemonCries,
          [
            PokemonCriesCompanion.insert(
              pokemonId: Value(detail.id),
              latestUrl: Value(detail.supplement.cries.latestUrl),
              legacyUrl: Value(detail.supplement.cries.legacyUrl),
            ),
          ],
        );

        // Sprites femeninos generales.
        // Se reutiliza pokemon_images: no hace falta una tabla adicional.
        final genderImages = detail.supplement.genderSprites.entries
            .where((entry) => entry.value != null && entry.value!.isNotEmpty)
            .toList(growable: false);

        batch.insertAllOnConflictUpdate(db.pokemonImages, [
          for (final entry in genderImages)
            PokemonImagesCompanion.insert(
              pokemonId: detail.id,
              kind: entry.key,
              remoteUrl: Value(entry.value),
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
              imageUrl: Value(form.imageUrl),
              shinyUrl: Value(form.shinyUrl),
              typesJson: Value(jsonEncode(form.types)),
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

    await db.transaction(() async {
      await _repairCatalogRecords(pokemons, now);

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

  Future<void> _repairCatalogRecords(
    List<PokemonDto> pokemons,
    DateTime now,
  ) async {
    if (pokemons.isEmpty) return;

    final ids = pokemons.map((pokemon) => pokemon.id).toList();
    final rows = await (db.select(
      db.pokemons,
    )..where((row) => row.id.isIn(ids))).get();
    final speciesIds = pokemons.map((pokemon) => pokemon.speciesId).toSet();
    final species = await (db.select(
      db.pokemonSpecies,
    )..where((row) => row.id.isIn(speciesIds))).get();
    final statsRows = await (db.select(
      db.pokemonStats,
    )..where((row) => row.pokemonId.isIn(ids))).get();

    final speciesById = {
      for (final row in species) row.id: row,
    };

    final statsByPokemonId = <int, Map<String, int>>{};

    for (final stat in statsRows) {
      statsByPokemonId
          .putIfAbsent(stat.pokemonId, () => {})[stat.statName] =
          stat.baseValue;
    }
    final images =
        await (db.select(db.pokemonImages)..where(
              (row) => row.pokemonId.isIn(ids) & row.kind.equals('official'),
            ))
            .get();
    final typeQuery = db.select(db.pokemonTypes).join([
      innerJoin(db.types, db.types.id.equalsExp(db.pokemonTypes.typeId)),
    ])..where(db.pokemonTypes.pokemonId.isIn(ids));
    final typeRows = await typeQuery.get();

    final localById = {for (final row in rows) row.id: row};
    final speciesNames = {for (final row in species) row.id: row.name};
    final imageUrls = {for (final row in images) row.pokemonId: row.remoteUrl};
    final types = <int, Set<(int, int, String)>>{};
    for (final row in typeRows) {
      final relation = row.readTable(db.pokemonTypes);
      final type = row.readTable(db.types);
      (types[relation.pokemonId] ??= {}).add((
        relation.slot,
        type.id,
        type.name,
      ));
    }

    final changed = pokemons.where((pokemon) {
      final row = localById[pokemon.id];
      final localTypes = types[pokemon.id];
      return row == null ||
          row.name != pokemon.name ||
          row.speciesId != pokemon.speciesId ||
          row.isDefault != pokemon.isDefault ||
          speciesNames[pokemon.speciesId] != pokemon.speciesName ||
          imageUrls[pokemon.id] != pokemon.imageUrl ||
          localTypes == null ||
          localTypes.length != pokemon.types.length ||
          speciesById[pokemon.speciesId]?.generationId !=
              pokemon.generationId ||
          (statsByPokemonId[pokemon.id]?.length ?? 0) !=
              pokemon.stats.length ||
          pokemon.stats.any(
                (stat) =>
            statsByPokemonId[pokemon.id]?[stat.name] !=
                stat.baseValue,
          ) ||
          pokemon.types.any(
            (type) => !localTypes.contains((type.slot, type.id, type.name)),
          );
    }).toList();

    if (changed.isEmpty) return;
    await _writeCatalogRecords(changed, now);
  }


  Future<void> _writeCatalogRecords(
      List<PokemonDto> pokemons,
      DateTime now,
      ) async {
    final speciesById = <int, String>{};
    final generationBySpeciesId = <int, int?>{};
    final typesById = <int, String>{};

    for (final pokemon in pokemons) {
      speciesById[pokemon.speciesId] = pokemon.speciesName;
      generationBySpeciesId[pokemon.speciesId] =
          pokemon.generationId;

      for (final type in pokemon.types) {
        typesById[type.id] = type.name;
      }
    }

    final pokemonIds = [
      for (final pokemon in pokemons) pokemon.id,
    ];

    await db.batch((batch) {
      batch.insertAllOnConflictUpdate(db.pokemonSpecies, [
        for (final entry in speciesById.entries)
          PokemonSpeciesCompanion.insert(
            id: Value(entry.key),
            name: entry.value,
            generationId: Value(
              generationBySpeciesId[entry.key],
            ),
          ),
      ]);

      batch.insertAllOnConflictUpdate(db.types, [
        for (final entry in typesById.entries)
          TypesCompanion.insert(
            id: Value(entry.key),
            name: entry.value,
          ),
      ]);

      batch.insertAllOnConflictUpdate(db.pokemons, [
        for (final pokemon in pokemons)
          PokemonsCompanion.insert(
            id: Value(pokemon.id),
            speciesId: Value(pokemon.speciesId),
            name: pokemon.name,
            isDefault: Value(pokemon.isDefault),
            baseStatTotal: Value(
              pokemon.stats.fold<int>(
                0,
                    (total, stat) => total + stat.baseValue,
              ),
            ),
            updatedAt: now,
          ),
      ]);

      // Reemplazar las estadísticas de la página.
      batch.deleteWhere(
        db.pokemonStats,
            (row) => row.pokemonId.isIn(pokemonIds),
      );

      batch.insertAll(db.pokemonStats, [
        for (final pokemon in pokemons)
          for (final stat in pokemon.stats)
            PokemonStatsCompanion.insert(
              pokemonId: pokemon.id,
              statName: stat.name,
              baseValue: stat.baseValue,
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

      // No sobrescribir local_path ni cached_at.
      batch.insertAllOnConflictUpdate(db.pokemonImages, [
        for (final pokemon in pokemons)
          PokemonImagesCompanion.insert(
            pokemonId: pokemon.id,
            kind: 'official',
            remoteUrl: Value(pokemon.imageUrl),
          ),
      ]);
    });
  }

}
