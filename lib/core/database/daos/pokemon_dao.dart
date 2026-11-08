import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/pokemons.dart';
import '../tables/pokemon_types.dart';
import '../tables/types.dart';
import '../tables/pokemon_images.dart';
import '../tables/catalog_pages.dart';
import '../tables/pokemon_stats.dart';
import '../tables/abilities.dart';
import '../tables/pokemon_abilities.dart';
import '../tables/moves.dart';
import '../tables/pokemon_moves.dart';

import 'dart:convert';

import '../tables/pokemon_species.dart';
import '../tables/evolution_links.dart';
import '../tables/pokemon_forms.dart';

part 'pokemon_dao.g.dart';

/// Representa un registro combinado del catálogo local.
class PokemonCatalogRecord {
  final PokemonRow pokemon;
  final String? imageUrl;
  final List<String> types;

  const PokemonCatalogRecord({
    required this.pokemon,
    this.imageUrl,
    required this.types,
  });
}

class PokemonStatRecord {
  final String name;
  final int baseValue;

  const PokemonStatRecord({required this.name, required this.baseValue});
}

class PokemonAbilityRecord {
  final int id;
  final String name;
  final String? effectEs;
  final String? effectEn;
  final bool isHidden;

  const PokemonAbilityRecord({
    required this.id,
    required this.name,
    this.effectEs,
    this.effectEn,
    required this.isHidden,
  });
}

class PokemonMoveRecord {
  final int id;
  final String name;
  final int? power;
  final int? accuracy;
  final int? pp;
  final String? type;
  final int versionGroupId;
  final String learnMethod;
  final int levelLearnedAt;

  const PokemonMoveRecord({
    required this.id,
    required this.name,
    this.power,
    this.accuracy,
    this.pp,
    this.type,
    required this.versionGroupId,
    required this.learnMethod,
    required this.levelLearnedAt,
  });
}

class PokemonEvolutionRecord {
  final int fromSpeciesId;
  final String fromSpeciesName;
  final String? fromSpeciesImageUrl;
  final int toSpeciesId;
  final int pokemonId;
  final String pokemonName;
  final String? imageUrl;
  final String trigger;
  final int? minLevel;
  final String? itemName;
  final int? minHappiness;
  final String? timeOfDay;
  final Map<String, dynamic> conditions;

  const PokemonEvolutionRecord({
    required this.fromSpeciesId,
    required this.fromSpeciesName,
    this.fromSpeciesImageUrl,
    required this.toSpeciesId,
    required this.pokemonId,
    required this.pokemonName,
    this.imageUrl,
    required this.trigger,
    this.minLevel,
    this.itemName,
    this.minHappiness,
    this.timeOfDay,
    required this.conditions,
  });
}

class PokemonFormRecord {
  final int id;
  final String name;
  final String? formName;
  final String? imageUrl;
  final bool isDefault;
  final bool isMega;
  final bool isBattleOnly;
  final int formOrder;
  final int? versionGroupId;

  const PokemonFormRecord({
    required this.id,
    required this.name,
    this.formName,
    this.imageUrl,
    required this.isDefault,
    required this.isMega,
    required this.isBattleOnly,
    required this.formOrder,
    this.versionGroupId,
  });
}

class PokemonDetailRecord {
  final PokemonRow pokemon;
  final String? imageUrl;
  final List<String> types;
  final List<PokemonStatRecord> stats;
  final List<PokemonAbilityRecord> abilities;
  final List<PokemonMoveRecord> moves;
  final List<PokemonEvolutionRecord> evolutions;
  final List<PokemonFormRecord> forms;

  const PokemonDetailRecord({
    required this.pokemon,
    this.imageUrl,
    required this.types,
    required this.moves,
    required this.stats,
    required this.abilities,
    required this.evolutions,
    required this.forms,
  });
}

@DriftAccessor(
  tables: [
    Pokemons,
    PokemonTypes,
    Types,
    PokemonImages,
    CatalogPages,
    PokemonStats,
    Abilities,
    PokemonAbilities,
    Moves,
    PokemonMoves,
    PokemonSpecies,
    PokemonForms,
    EvolutionLinks,
  ],
)
class PokemonDao extends DatabaseAccessor<AppDatabase> with _$PokemonDaoMixin {
  PokemonDao(super.db);

  /// Observa todos los Pokémon locales.
  Stream<List<PokemonRow>> watchAll() {
    return (select(pokemons)..orderBy([(p) => OrderingTerm.asc(p.id)])).watch();
  }

  /// Observa un Pokémon por su ID.
  Stream<PokemonRow?> watchById(int id) {
    return (select(
      pokemons,
    )..where((p) => p.id.equals(id))).watchSingleOrNull();
  }

  Stream<PokemonDetailRecord?> watchDetailById(int id) {
    final moveTypes = alias(types, 'move_type');

    // Alias para recorrer las especies y los Pokémon de la cadena.
    final chainSpecies = alias(pokemonSpecies, 'chain_species');
    final targetSpecies = alias(pokemonSpecies, 'target_species');
    final evolvedPokemon = alias(pokemons, 'evolved_pokemon');
    final evolvedImage = alias(pokemonImages, 'evolved_image');
    final sourcePokemon = alias(pokemons, 'source_pokemon');
    final sourceImage = alias(pokemonImages, 'source_image');
    final formImage = alias(pokemonImages, 'form_image');

    final query = select(pokemons).join([
      leftOuterJoin(
        pokemonTypes,
        pokemonTypes.pokemonId.equalsExp(pokemons.id),
      ),
      leftOuterJoin(types, types.id.equalsExp(pokemonTypes.typeId)),
      leftOuterJoin(
        pokemonImages,
        pokemonImages.pokemonId.equalsExp(pokemons.id) &
            pokemonImages.kind.equals('official'),
      ),
      leftOuterJoin(
        pokemonForms,
        pokemonForms.pokemonId.equalsExp(pokemons.id),
      ),

      leftOuterJoin(
        formImage,
        formImage.pokemonId.equalsExp(pokemonForms.pokemonId) &
            formImage.kind.equals('official'),
      ),
      leftOuterJoin(
        pokemonStats,
        pokemonStats.pokemonId.equalsExp(pokemons.id),
      ),
      leftOuterJoin(
        pokemonAbilities,
        pokemonAbilities.pokemonId.equalsExp(pokemons.id),
      ),
      leftOuterJoin(
        abilities,
        abilities.id.equalsExp(pokemonAbilities.abilityId),
      ),
      leftOuterJoin(
        pokemonMoves,
        pokemonMoves.pokemonId.equalsExp(pokemons.id),
      ),
      leftOuterJoin(moves, moves.id.equalsExp(pokemonMoves.moveId)),
      leftOuterJoin(moveTypes, moveTypes.id.equalsExp(moves.typeId)),

      // Localizar la especie del Pokémon consultado.
      leftOuterJoin(
        pokemonSpecies,
        pokemonSpecies.id.equalsExp(pokemons.speciesId),
      ),

      // Obtener todas las especies de su cadena evolutiva.
      leftOuterJoin(
        chainSpecies,
        chainSpecies.evolutionChainId.equalsExp(
          pokemonSpecies.evolutionChainId,
        ),
      ),

      // Obtener el Pokémon predeterminado de la especie de origen.
      leftOuterJoin(
        sourcePokemon,
        sourcePokemon.speciesId.equalsExp(chainSpecies.id) &
            sourcePokemon.isDefault.equals(true),
      ),

      // Obtener su imagen oficial.
      leftOuterJoin(
        sourceImage,
        sourceImage.pokemonId.equalsExp(sourcePokemon.id) &
            sourceImage.kind.equals('official'),
      ),

      // Obtener las relaciones entre especies.
      leftOuterJoin(
        evolutionLinks,
        evolutionLinks.fromSpeciesId.equalsExp(chainSpecies.id),
      ),

      // Obtener la especie de destino.
      leftOuterJoin(
        targetSpecies,
        targetSpecies.id.equalsExp(evolutionLinks.toSpeciesId),
      ),

      // Obtener su Pokémon predeterminado.
      leftOuterJoin(
        evolvedPokemon,
        evolvedPokemon.speciesId.equalsExp(targetSpecies.id) &
            evolvedPokemon.isDefault.equals(true),
      ),

      // Obtener la imagen oficial del Pokémon evolucionado.
      leftOuterJoin(
        evolvedImage,
        evolvedImage.pokemonId.equalsExp(evolvedPokemon.id) &
            evolvedImage.kind.equals('official'),
      ),
    ]);

    query.where(pokemons.id.equals(id));

    return query.watch().map((rows) {
      if (rows.isEmpty) return null;

      final pokemon = rows.first.readTable(pokemons);

      String? imageUrl;

      final typeNames = <String>{};
      final stats = <String, PokemonStatRecord>{};
      final abilitiesById = <int, PokemonAbilityRecord>{};
      final movesByKey = <int, PokemonMoveRecord>{};
      final evolutionsByKey = <String, PokemonEvolutionRecord>{};
      final formsById = <int, PokemonFormRecord>{};

      for (final row in rows) {
        final image = row.readTableOrNull(pokemonImages);
        final type = row.readTableOrNull(types);
        final stat = row.readTableOrNull(pokemonStats);
        final pokemonAbility = row.readTableOrNull(pokemonAbilities);
        final ability = row.readTableOrNull(abilities);
        final pokemonMove = row.readTableOrNull(pokemonMoves);
        final move = row.readTableOrNull(moves);
        final moveType = row.readTableOrNull(moveTypes);
        final form = row.readTableOrNull(pokemonForms);
        final formImageRow = row.readTableOrNull(formImage);

        if (form != null) {
          formsById[form.id] = PokemonFormRecord(
            id: form.id,
            name: form.name,
            formName: form.formName,
            imageUrl: form.imageUrl ?? formImageRow?.remoteUrl,
            isDefault: form.isDefault,
            isMega: form.isMega,
            isBattleOnly: form.isBattleOnly,
            formOrder: form.formOrder,
            versionGroupId: form.versionGroupId,
          );
        }

        if (image?.remoteUrl != null) {
          imageUrl ??= image!.remoteUrl;
        }

        if (type != null) {
          typeNames.add(type.name);
        }

        if (stat != null) {
          stats[stat.statName] = PokemonStatRecord(
            name: stat.statName,
            baseValue: stat.baseValue,
          );
        }

        if (pokemonAbility != null && ability != null) {
          abilitiesById[ability.id] = PokemonAbilityRecord(
            id: ability.id,
            name: ability.name,
            effectEs: ability.effectEs,
            effectEn: ability.effectEn,
            isHidden: pokemonAbility.isHidden,
          );
        }

        if (pokemonMove != null && move != null) {
          movesByKey.putIfAbsent(
            move.id,
            () => PokemonMoveRecord(
              id: move.id,
              name: move.name,
              power: move.power,
              accuracy: move.accuracy,
              pp: move.pp,
              type: moveType?.name,
              versionGroupId: pokemonMove.versionGroupId,
              learnMethod: pokemonMove.method,
              levelLearnedAt: pokemonMove.levelLearnedAt,
            ),
          );
        }

        final link = row.readTableOrNull(evolutionLinks);
        final target = row.readTableOrNull(targetSpecies);
        final evolved = row.readTableOrNull(evolvedPokemon);
        final source = row.readTableOrNull(chainSpecies);
        final sourceImageRow = row.readTableOrNull(sourceImage);

        if (link != null &&
            source != null &&
            target != null &&
            evolved != null) {
          final key = '${link.fromSpeciesId}:${link.toSpeciesId}';

          final conditions = <String, dynamic>{};
          final rawConditions = link.conditionsJson;

          if (rawConditions != null && rawConditions.isNotEmpty) {
            try {
              final decoded = jsonDecode(rawConditions);

              if (decoded is Map) {
                conditions.addAll(Map<String, dynamic>.from(decoded));
              }
            } on FormatException {
              // Una condición malformada no debe impedir leer el Pokémon.
            }
          }

          final evolvedImageRow = row.readTableOrNull(evolvedImage);

          evolutionsByKey[key] = PokemonEvolutionRecord(
            fromSpeciesName: source.name,
            fromSpeciesId: link.fromSpeciesId,
            fromSpeciesImageUrl: sourceImageRow?.remoteUrl,
            toSpeciesId: link.toSpeciesId,
            pokemonId: evolved.id,
            pokemonName: evolved.name,
            imageUrl: evolvedImageRow?.remoteUrl,
            trigger: link.trigger,
            minLevel: link.minLevel,
            itemName: link.itemName,
            minHappiness: link.minHappiness,
            timeOfDay: link.timeOfDay,
            conditions: conditions,
          );
        }
      }

      return PokemonDetailRecord(
        pokemon: pokemon,
        imageUrl: imageUrl,
        types: typeNames.toList(growable: false),
        stats: stats.values.toList(growable: false),
        abilities: abilitiesById.values.toList(growable: false),
        moves: movesByKey.values.toList(growable: false),
        evolutions: evolutionsByKey.values.toList(growable: false),
        forms: formsById.values.toList(growable: false),
      );
    });
  }

  /// Calcula el offset de la primera página que todavía no se ha descargado.
  /// Devuelve -1 cuando ya existe una última página incompleta.
  Future<int> getNextCatalogOffset({required int pageSize}) async {
    if (pageSize <= 0) {
      throw ArgumentError.value(pageSize, 'pageSize');
    }

    final pages =
        await (select(catalogPages)
              ..where((page) => page.pageSize.equals(pageSize))
              ..orderBy([(page) => OrderingTerm.asc(page.offset)]))
            .get();

    var expectedOffset = 0;

    for (final page in pages) {
      // Encontramos un hueco: esta es la primera página pendiente.
      if (page.offset != expectedOffset) {
        return expectedOffset;
      }

      // Una página incompleta indica el final del catálogo.
      if (page.returnedCount < pageSize) {
        return -1;
      }

      expectedOffset += pageSize;
    }

    return expectedOffset;
  }

  /// Obtiene un Pokémon sin suscripción reactiva.
  Future<PokemonRow?> getById(int id) {
    return (select(pokemons)..where((p) => p.id.equals(id))).getSingleOrNull();
  }

  /// Observa el catálogo junto con sus tipos e imágenes.
  Stream<List<PokemonCatalogRecord>> watchCatalog() {
    final query = select(pokemons).join([
      leftOuterJoin(
        pokemonTypes,
        pokemonTypes.pokemonId.equalsExp(pokemons.id),
      ),
      leftOuterJoin(types, types.id.equalsExp(pokemonTypes.typeId)),
      leftOuterJoin(
        pokemonImages,
        pokemonImages.pokemonId.equalsExp(pokemons.id),
      ), // <-- JOIN con imágenes
    ]);

    query.orderBy([
      OrderingTerm.asc(pokemons.id),
      OrderingTerm.asc(pokemonTypes.slot),
    ]);

    return query.watch().map((rows) {
      final pokemonById = <int, PokemonRow>{};
      final imageByPokemonId = <int, String?>{};
      final typesByPokemonId = <int, List<String>>{};

      for (final row in rows) {
        final pokemon = row.readTable(pokemons);
        final type = row.readTableOrNull(types);
        final image = row.readTableOrNull(pokemonImages);

        pokemonById[pokemon.id] = pokemon;

        // Guardamos la URL de la imagen si existe (asumiendo columna url o imageUrl en la tabla)
        if (image != null) {
          // Ajusta 'imageUrl' o 'url' según la columna real de tu tabla pokemon_images
          imageByPokemonId[pokemon.id] = image.remoteUrl;
        }

        final pokemonTypesList = typesByPokemonId.putIfAbsent(
          pokemon.id,
          () => [],
        );

        if (type != null && !pokemonTypesList.contains(type.name)) {
          pokemonTypesList.add(type.name);
        }
      }

      return [
        for (final pokemon in pokemonById.values)
          PokemonCatalogRecord(
            pokemon: pokemon,
            imageUrl: imageByPokemonId[pokemon.id],
            types: List.unmodifiable(typesByPokemonId[pokemon.id] ?? []),
          ),
      ];
    });
  }

  /// Inserta o actualiza un Pokémon.
  Future<void> upsertPokemon(PokemonsCompanion pokemon) async {
    await into(pokemons).insertOnConflictUpdate(pokemon);
  }

  /// Inserta o actualiza varios Pokémon dentro de una transacción.
  Future<void> upsertPokemons(List<PokemonsCompanion> records) async {
    await transaction(() async {
      await batch((batch) {
        batch.insertAllOnConflictUpdate(pokemons, records);
      });
    });
  }

  /// Busca Pokémon por nombre en SQLite.
  Future<List<PokemonRow>> searchByName(String search) {
    final escaped = search
        .trim()
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');

    return (select(pokemons)
          ..where((p) => p.name.like('%$escaped%', escapeChar: r'\'))
          ..orderBy([(p) => OrderingTerm.asc(p.id)]))
        .get();
  }

  Future<int> getSavedPokemonsCount() async {
    final countExp = pokemons.id.count();
    final query = selectOnly(pokemons)..addColumns([countExp]);
    final count = await query.map((row) => row.read(countExp)).getSingle();

    return count ?? 0;
  }

  Stream<List<PokemonRow>> watchSearchByName(String search) {
    final escaped = search
        .trim()
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');

    return (select(pokemons)
          ..where((p) => p.name.like('%$escaped%', escapeChar: r'\'))
          ..orderBy([(p) => OrderingTerm.asc(p.id)]))
        .watch();
  }
}
