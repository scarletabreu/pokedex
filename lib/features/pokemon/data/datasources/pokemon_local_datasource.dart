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

      await (db.update(
        db.pokemons,
      )..where((row) => row.id.equals(detail.id))).write(
        PokemonsCompanion(
          height: Value(detail.height),
          weight: Value(detail.weight),
          updatedAt: Value(now),
        ),
      );

      await (db.delete(
        db.pokemonStats,
      )..where((row) => row.pokemonId.equals(detail.id))).go();

      for (final stat in detail.stats) {
        await db
            .into(db.pokemonStats)
            .insert(
              PokemonStatsCompanion.insert(
                pokemonId: detail.id,
                statName: stat.name,
                baseValue: stat.baseValue,
              ),
            );
      }

      for (final ability in detail.abilities) {
        await db
            .into(db.abilities)
            .insertOnConflictUpdate(
              AbilitiesCompanion.insert(
                id: Value(ability.id),
                name: ability.name,
              ),
            );
      }

      // Actualizar las asociaciones anteriores de movimientos.
      await (db.delete(
        db.pokemonMoves,
      )..where((row) => row.pokemonId.equals(detail.id))).go();

      for (final move in detail.moves) {
        // Guardar el tipo del movimiento.
        await db
            .into(db.types)
            .insertOnConflictUpdate(
              TypesCompanion.insert(
                id: Value(move.typeId),
                name: move.typeName,
              ),
            );

        // Guardar o actualizar los datos del movimiento.
        await db
            .into(db.moves)
            .insertOnConflictUpdate(
              MovesCompanion.insert(
                id: Value(move.id),
                name: move.name,
                typeId: Value(move.typeId),
                power: Value(move.power),
                accuracy: Value(move.accuracy),
                pp: Value(move.pp),
              ),
            );

        // Guardar cómo y cuándo aprende el Pokémon el movimiento.
        await db
            .into(db.pokemonMoves)
            .insertOnConflictUpdate(
              PokemonMovesCompanion.insert(
                pokemonId: detail.id,
                moveId: move.id,
                versionGroupId: move.versionGroupId,
                method: move.learnMethod,
                levelLearnedAt: Value(move.levelLearnedAt),
              ),
            );
      }

      await (db.delete(
        db.pokemonAbilities,
      )..where((row) => row.pokemonId.equals(detail.id))).go();

      for (final ability in detail.abilities) {
        await db
            .into(db.pokemonAbilities)
            .insert(
              PokemonAbilitiesCompanion.insert(
                pokemonId: detail.id,
                abilityId: ability.id,
                slot: ability.slot,
                isHidden: Value(ability.isHidden),
              ),
            );
      }

      // Guardar todas las especies de la cadena evolutiva.
      for (final species in detail.species) {
        await db
            .into(db.pokemonSpecies)
            .insertOnConflictUpdate(
              PokemonSpeciesCompanion.insert(
                id: Value(species.id),
                name: species.name,
                generationId: Value(species.generationId),
                evolutionChainId: Value(species.evolutionChainId),
                isLegendary: Value(species.isLegendary),
                isMythical: Value(species.isMythical),
              ),
            );
      }

      // Guardar las relaciones evolutivas.
      for (final evolution in detail.evolutions) {
        await db
            .into(db.evolutionLinks)
            .insertOnConflictUpdate(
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
            );
      }

      // Actualizar las formas del Pokémon.
      await (db.delete(
        db.pokemonForms,
      )..where((row) => row.pokemonId.equals(detail.id))).go();

      for (final form in detail.forms) {
        await db
            .into(db.pokemonForms)
            .insertOnConflictUpdate(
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
            );
      }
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
      for (final pokemon in pokemons) {
        await db
            .into(db.pokemonSpecies)
            .insertOnConflictUpdate(
              PokemonSpeciesCompanion.insert(
                id: Value(pokemon.speciesId),
                name: pokemon.speciesName,
              ),
            );

        for (final type in pokemon.types) {
          await db
              .into(db.types)
              .insertOnConflictUpdate(
                TypesCompanion.insert(id: Value(type.id), name: type.name),
              );
        }

        await db
            .into(db.pokemons)
            .insertOnConflictUpdate(
              PokemonsCompanion.insert(
                id: Value(pokemon.id),
                speciesId: Value(pokemon.speciesId),
                name: pokemon.name,
                isDefault: Value(pokemon.isDefault),
                updatedAt: now,
              ),
            );

        await (db.delete(
          db.pokemonTypes,
        )..where((row) => row.pokemonId.equals(pokemon.id))).go();

        for (final type in pokemon.types) {
          await db
              .into(db.pokemonTypes)
              .insert(
                PokemonTypesCompanion.insert(
                  pokemonId: pokemon.id,
                  typeId: type.id,
                  slot: type.slot,
                ),
              );
        }

        if (pokemon.imageUrl != null) {
          await db
              .into(db.pokemonImages)
              .insert(
                PokemonImagesCompanion.insert(
                  pokemonId: pokemon.id,
                  kind: 'official',
                  remoteUrl: Value(pokemon.imageUrl),
                ),
                onConflict: DoUpdate(
                  (old) => PokemonImagesCompanion(
                    remoteUrl: Value(pokemon.imageUrl),
                  ),
                  target: [db.pokemonImages.pokemonId, db.pokemonImages.kind],
                ),
              );
        }
      }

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
