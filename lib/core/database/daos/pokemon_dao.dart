import 'dart:async';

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
import '../tables/pokemon_game_sprites.dart';
import '../tables/pokemon_cries.dart';

import 'dart:convert';

import '../tables/pokemon_species.dart';
import '../tables/evolution_links.dart';
import '../tables/pokemon_forms.dart';

import '../tables/egg_groups.dart';
import '../tables/species_egg_groups.dart';
import '../tables/pokemon_game_appearances.dart';

part 'pokemon_dao.g.dart';

/// Representa un registro combinado del catálogo local.

class PokemonCatalogRecord {
  final PokemonRow pokemon;
  final String? imageUrl;
  final List<String> types;
  final List<PokemonStatRecord> stats;
  final PokemonSpeciesInfoRecord? speciesInfo;

  const PokemonCatalogRecord({
    required this.pokemon,
    this.imageUrl,
    required this.types,
    this.stats = const [],
    this.speciesInfo,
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
  final String? shinyUrl;
  final List<String> types;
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
    this.shinyUrl,
    this.types = const [],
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

class PokemonSpeciesInfoRecord {
  final int speciesId;
  final int? generationId;
  final bool isLegendary;
  final bool isMythical;
  final int? genderRate;
  final bool? hasGenderDifferences;
  final String? habitatName;
  final List<String> eggGroups;

  const PokemonSpeciesInfoRecord({
    required this.speciesId,
    this.generationId,
    required this.isLegendary,
    required this.isMythical,
    this.genderRate,
    this.hasGenderDifferences,
    this.habitatName,
    this.eggGroups = const [],
  });
}

class PokemonGameAppearanceRecord {
  final int versionId;
  final String versionName;
  final int? gameIndex;
  final int? generationId;
  final String? generationName;
  final int? versionGroupId;
  final String? versionGroupName;
  final String? regionName;
  final String? flavorTextEs;
  final String? flavorTextEn;

  const PokemonGameAppearanceRecord({
    required this.versionId,
    required this.versionName,
    this.gameIndex,
    this.generationId,
    this.generationName,
    this.versionGroupId,
    this.versionGroupName,
    this.regionName,
    this.flavorTextEs,
    this.flavorTextEn,
  });
}

class PokemonGameSpriteRecord {
  final String generationKey;
  final String generationName;
  final String gameKey;
  final String gameName;
  final String? frontDefault;
  final String? backDefault;
  final String? frontShiny;
  final String? backShiny;
  final String? frontFemale;
  final String? backFemale;
  final String? frontShinyFemale;
  final String? backShinyFemale;

  const PokemonGameSpriteRecord({
    required this.generationKey,
    required this.generationName,
    required this.gameKey,
    required this.gameName,
    this.frontDefault,
    this.backDefault,
    this.frontShiny,
    this.backShiny,
    this.frontFemale,
    this.backFemale,
    this.frontShinyFemale,
    this.backShinyFemale,
  });
}

class PokemonCryRecord {
  final String? latestUrl;
  final String? legacyUrl;

  const PokemonCryRecord({this.latestUrl, this.legacyUrl});
}

class PokemonDetailRecord {
  final String? shinyUrl;
  final PokemonRow pokemon;
  final String? imageUrl;
  final List<String> types;
  final List<PokemonStatRecord> stats;
  final List<PokemonAbilityRecord> abilities;
  final List<PokemonMoveRecord> moves;
  final List<PokemonEvolutionRecord> evolutions;
  final List<PokemonFormRecord> forms;
  final PokemonSpeciesInfoRecord? speciesInfo;
  final List<PokemonGameAppearanceRecord> gameAppearances;
  final List<PokemonGameSpriteRecord> gameSprites;
  final PokemonCryRecord? cries;
  final String? femaleFrontDefaultUrl;
  final String? femaleBackDefaultUrl;
  final String? femaleFrontShinyUrl;
  final String? femaleBackShinyUrl;

  const PokemonDetailRecord({
    this.shinyUrl,
    required this.pokemon,
    this.imageUrl,
    required this.types,
    required this.moves,
    required this.stats,
    required this.abilities,
    required this.evolutions,
    required this.forms,
    this.speciesInfo,
    this.gameAppearances = const [],
    this.gameSprites = const [],
    this.cries,
    this.femaleFrontDefaultUrl,
    this.femaleBackDefaultUrl,
    this.femaleFrontShinyUrl,
    this.femaleBackShinyUrl,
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
    EggGroups,
    SpeciesEggGroups,
    PokemonGameAppearances,
    PokemonGameSprites,
    PokemonCries,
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

  Future<List<PokemonGameSpriteRecord>> _loadGameSprites(int pokemonId) async {
    final rows =
        await (select(pokemonGameSprites)
              ..where((row) => row.pokemonId.equals(pokemonId))
              ..orderBy([
                (row) => OrderingTerm.asc(row.generationKey),
                (row) => OrderingTerm.asc(row.gameKey),
              ]))
            .get();

    return [
      for (final row in rows)
        PokemonGameSpriteRecord(
          generationKey: row.generationKey,
          generationName: row.generationName,
          gameKey: row.gameKey,
          gameName: row.gameName,
          frontDefault: row.frontDefault,
          backDefault: row.backDefault,
          frontShiny: row.frontShiny,
          backShiny: row.backShiny,
          frontFemale: row.frontFemale,
          backFemale: row.backFemale,
          frontShinyFemale: row.frontShinyFemale,
          backShinyFemale: row.backShinyFemale,
        ),
    ];
  }

  Future<PokemonCryRecord?> _loadCries(int pokemonId) async {
    final row = await (select(
      pokemonCries,
    )..where((item) => item.pokemonId.equals(pokemonId))).getSingleOrNull();

    if (row == null) return null;

    return PokemonCryRecord(latestUrl: row.latestUrl, legacyUrl: row.legacyUrl);
  }

  /// Tablas cuyo cambio puede alterar el detalle de un Pokémon.
  List<ResultSetImplementation<dynamic, dynamic>> get _detailTables => [
    pokemons,
    pokemonTypes,
    types,
    pokemonImages,
    pokemonForms,
    pokemonStats,
    abilities,
    pokemonAbilities,
    moves,
    pokemonMoves,
    pokemonSpecies,
    evolutionLinks,
    eggGroups,
    speciesEggGroups,
    pokemonGameAppearances,
  ];

  /// Observa el detalle de un Pokémon.
  ///
  /// En lugar de un único JOIN gigante (que multiplicaba movimientos x stats x
  /// habilidades x cadena evolutiva), el detalle se arma con varias consultas
  /// pequeñas que corren en paralelo. Se vuelve a cargar cuando cambia alguna
  /// de las tablas involucradas; las recargas simultáneas se fusionan en una.
  Stream<PokemonDetailRecord?> watchDetailById(int id) {
    late final StreamController<PokemonDetailRecord?> controller;
    StreamSubscription<Set<TableUpdate>>? subscription;
    var closed = false;
    var loading = false;
    var reloadRequested = false;

    Future<void> load() async {
      if (loading) {
        reloadRequested = true;
        return;
      }

      loading = true;

      try {
        do {
          reloadRequested = false;

          final record = await _loadDetail(id);

          if (!closed) controller.add(record);
        } while (reloadRequested && !closed);
      } catch (error, stackTrace) {
        if (!closed) controller.addError(error, stackTrace);
      } finally {
        loading = false;
      }
    }

    controller = StreamController<PokemonDetailRecord?>(
      onListen: () {
        // Nos suscribimos antes de la primera carga para no perder cambios.
        subscription = tableUpdates(TableUpdateQuery.onAllTables(_detailTables))
            .listen((_) => load());

        load();
      },
      onCancel: () async {
        closed = true;
        await subscription?.cancel();
      },
    );

    return controller.stream;
  }

  Future<PokemonDetailRecord?> _loadDetail(int id) async {
    final pokemon = await getById(id);

    if (pokemon == null) return null;

    final results = await Future.wait([
      _loadTypeNames(id),
      _loadImageUrl(id, 'official'),
      _loadImageUrl(id, 'shiny'),
      _loadStats(id),
      _loadAbilities(id),
      _loadMoves(id),
      _loadSpeciesInfo(pokemon.speciesId),
      _loadGameAppearances(id),
      _loadGameSprites(id),
      _loadCries(id),
      _loadImageUrl(id, 'female_front_default'),
      _loadImageUrl(id, 'female_back_default'),
      _loadImageUrl(id, 'female_front_shiny'),
      _loadImageUrl(id, 'female_back_shiny'),
      (select(pokemonForms)
            ..where((form) => form.pokemonId.equals(id))
            ..orderBy([(form) => OrderingTerm.asc(form.formOrder)]))
          .get(),
      _loadEvolutions(pokemon.speciesId),
    ]);

    final typeNames = results[0] as List<String>;
    final imageUrl = results[1] as String?;
    final shinyUrl = results[2] as String?;
    final stats = results[3] as List<PokemonStatRecord>;
    final abilityRecords = results[4] as List<PokemonAbilityRecord>;
    final moveRecords = results[5] as List<PokemonMoveRecord>;
    final speciesInfo = results[6] as PokemonSpeciesInfoRecord?;
    final gameAppearances = results[7] as List<PokemonGameAppearanceRecord>;
    final gameSprites = results[8] as List<PokemonGameSpriteRecord>;
    final cries = results[9] as PokemonCryRecord?;
    final femaleFrontDefaultUrl = results[10] as String?;
    final femaleBackDefaultUrl = results[11] as String?;
    final femaleFrontShinyUrl = results[12] as String?;
    final femaleBackShinyUrl = results[13] as String?;
    final formRows = results[14] as List<PokemonForm>;
    final evolutions = results[15] as List<PokemonEvolutionRecord>;

    return PokemonDetailRecord(
      pokemon: pokemon,
      imageUrl: imageUrl,
      types: typeNames,
      stats: stats,
      shinyUrl: shinyUrl,
      abilities: abilityRecords,
      moves: moveRecords,
      evolutions: evolutions,
      speciesInfo: speciesInfo,
      gameAppearances: gameAppearances,
      gameSprites: gameSprites,
      cries: cries,
      femaleFrontDefaultUrl: femaleFrontDefaultUrl,
      femaleBackDefaultUrl: femaleBackDefaultUrl,
      femaleFrontShinyUrl: femaleFrontShinyUrl,
      femaleBackShinyUrl: femaleBackShinyUrl,
      forms: [
        for (final form in formRows)
          PokemonFormRecord(
            id: form.id,
            name: form.name,
            formName: form.formName,
            imageUrl: form.imageUrl,
            shinyUrl: form.shinyUrl,
            types: form.typesJson == null
                ? const []
                : (jsonDecode(form.typesJson!) as List).cast<String>(),
            isDefault: form.isDefault,
            isMega: form.isMega,
            isBattleOnly: form.isBattleOnly,
            formOrder: form.formOrder,
            versionGroupId: form.versionGroupId,
          ),
      ],
    );
  }

  Future<List<String>> _loadTypeNames(int pokemonId) async {
    final query =
        select(pokemonTypes)
            .join([innerJoin(types, types.id.equalsExp(pokemonTypes.typeId))])
          ..where(pokemonTypes.pokemonId.equals(pokemonId))
          ..orderBy([OrderingTerm.asc(pokemonTypes.slot)]);

    final rows = await query.get();

    return [for (final row in rows) row.readTable(types).name];
  }

  Future<String?> _loadImageUrl(int pokemonId, String kind) async {
    final row =
        await (select(pokemonImages)..where(
              (image) =>
                  image.pokemonId.equals(pokemonId) & image.kind.equals(kind),
            ))
            .getSingleOrNull();

    return row?.remoteUrl;
  }

  static const _statOrder = [
    'hp',
    'attack',
    'defense',
    'special-attack',
    'special-defense',
    'speed',
  ];

  Future<List<PokemonStatRecord>> _loadStats(int pokemonId) async {
    final rows = await (select(
      pokemonStats,
    )..where((stat) => stat.pokemonId.equals(pokemonId))).get();

    int rank(String name) {
      final index = _statOrder.indexOf(name);
      return index == -1 ? _statOrder.length : index;
    }

    final records = [
      for (final stat in rows)
        PokemonStatRecord(name: stat.statName, baseValue: stat.baseValue),
    ]..sort((a, b) => rank(a.name).compareTo(rank(b.name)));

    return records;
  }

  Future<List<PokemonAbilityRecord>> _loadAbilities(int pokemonId) async {
    final query =
        select(pokemonAbilities).join([
            innerJoin(
              abilities,
              abilities.id.equalsExp(pokemonAbilities.abilityId),
            ),
          ])
          ..where(pokemonAbilities.pokemonId.equals(pokemonId))
          ..orderBy([OrderingTerm.asc(pokemonAbilities.slot)]);

    final rows = await query.get();
    final byId = <int, PokemonAbilityRecord>{};

    for (final row in rows) {
      final ability = row.readTable(abilities);
      final link = row.readTable(pokemonAbilities);

      byId[ability.id] = PokemonAbilityRecord(
        id: ability.id,
        name: ability.name,
        effectEs: ability.effectEs,
        effectEn: ability.effectEn,
        isHidden: link.isHidden,
      );
    }

    return byId.values.toList(growable: false);
  }

  Future<List<PokemonMoveRecord>> _loadMoves(int pokemonId) async {
    final moveTypes = alias(types, 'move_type');

    final query =
        select(pokemonMoves).join([
            innerJoin(moves, moves.id.equalsExp(pokemonMoves.moveId)),
            leftOuterJoin(moveTypes, moveTypes.id.equalsExp(moves.typeId)),
          ])
          ..where(pokemonMoves.pokemonId.equals(pokemonId))
          ..orderBy([
            OrderingTerm.desc(pokemonMoves.versionGroupId),
            OrderingTerm.asc(pokemonMoves.levelLearnedAt),
            OrderingTerm.asc(moves.name),
          ]);

    final rows = await query.get();
    return rows
        .map((row) {
          final move = row.readTable(moves);
          final link = row.readTable(pokemonMoves);
          return PokemonMoveRecord(
            id: move.id,
            name: move.name,
            power: move.power,
            accuracy: move.accuracy,
            pp: move.pp,
            type: row.readTableOrNull(moveTypes)?.name,
            versionGroupId: link.versionGroupId,
            learnMethod: link.method,
            levelLearnedAt: link.levelLearnedAt,
          );
        })
        .toList(growable: false);
  }

  Future<List<PokemonEvolutionRecord>> _loadEvolutions(int? speciesId) async {
    if (speciesId == null) return const [];

    final species = await (select(
      pokemonSpecies,
    )..where((s) => s.id.equals(speciesId))).getSingleOrNull();

    final chainId = species?.evolutionChainId;

    if (chainId == null) return const [];

    final chain = await (select(
      pokemonSpecies,
    )..where((s) => s.evolutionChainId.equals(chainId))).get();

    if (chain.isEmpty) return const [];

    final speciesById = {for (final s in chain) s.id: s};

    final links = await (select(
      evolutionLinks,
    )..where((link) => link.fromSpeciesId.isIn(speciesById.keys))).get();

    if (links.isEmpty) return const [];

    final speciesIds = <int>{
      ...speciesById.keys,
      for (final link in links) link.toSpeciesId,
    };

    // Pokémon predeterminado de cada especie, con su imagen oficial.
    final defaultRows =
        await (select(pokemons).join([
              leftOuterJoin(
                pokemonImages,
                pokemonImages.pokemonId.equalsExp(pokemons.id) &
                    pokemonImages.kind.equals('official'),
              ),
            ])..where(
              pokemons.speciesId.isIn(speciesIds) &
                  pokemons.isDefault.equals(true),
            ))
            .get();

    final defaultBySpecies = <int, ({PokemonRow pokemon, String? imageUrl})>{};

    for (final row in defaultRows) {
      final pokemon = row.readTable(pokemons);
      final pokemonSpeciesId = pokemon.speciesId;

      if (pokemonSpeciesId == null) continue;

      defaultBySpecies.putIfAbsent(
        pokemonSpeciesId,
        () => (
          pokemon: pokemon,
          imageUrl: row.readTableOrNull(pokemonImages)?.remoteUrl,
        ),
      );
    }

    final evolutions = <String, PokemonEvolutionRecord>{};

    for (final link in links) {
      final source = speciesById[link.fromSpeciesId];
      final evolved = defaultBySpecies[link.toSpeciesId];

      if (source == null || evolved == null) continue;

      evolutions['${link.fromSpeciesId}:${link.toSpeciesId}'] =
          PokemonEvolutionRecord(
            fromSpeciesId: link.fromSpeciesId,
            fromSpeciesName: source.name,
            fromSpeciesImageUrl: defaultBySpecies[link.fromSpeciesId]?.imageUrl,
            toSpeciesId: link.toSpeciesId,
            pokemonId: evolved.pokemon.id,
            pokemonName: evolved.pokemon.name,
            imageUrl: evolved.imageUrl,
            trigger: link.trigger,
            minLevel: link.minLevel,
            itemName: link.itemName,
            minHappiness: link.minHappiness,
            timeOfDay: link.timeOfDay,
            conditions: _decodeConditions(link.conditionsJson),
          );
    }

    return evolutions.values.toList(growable: false);
  }

  Future<PokemonSpeciesInfoRecord?> _loadSpeciesInfo(int? speciesId) async {
    if (speciesId == null) return null;

    final species = await (select(
      pokemonSpecies,
    )..where((row) => row.id.equals(speciesId))).getSingleOrNull();

    if (species == null) return null;

    final query =
        select(speciesEggGroups).join([
            innerJoin(
              eggGroups,
              eggGroups.id.equalsExp(speciesEggGroups.eggGroupId),
            ),
          ])
          ..where(speciesEggGroups.speciesId.equals(speciesId))
          ..orderBy([OrderingTerm.asc(eggGroups.name)]);

    final rows = await query.get();

    return PokemonSpeciesInfoRecord(
      speciesId: species.id,
      generationId: species.generationId,
      isLegendary: species.isLegendary,
      isMythical: species.isMythical,
      genderRate: species.genderRate,
      hasGenderDifferences: species.hasGenderDifferences,
      habitatName: species.habitatName,
      eggGroups: [for (final row in rows) row.readTable(eggGroups).name],
    );
  }

  Future<List<PokemonGameAppearanceRecord>> _loadGameAppearances(
    int pokemonId,
  ) async {
    final rows =
        await (select(pokemonGameAppearances)
              ..where((row) => row.pokemonId.equals(pokemonId))
              ..orderBy([
                (row) => OrderingTerm.asc(row.generationId),
                (row) => OrderingTerm.asc(row.versionGroupName),
                (row) => OrderingTerm.asc(row.versionName),
              ]))
            .get();

    return [
      for (final row in rows)
        PokemonGameAppearanceRecord(
          versionId: row.versionId,
          versionName: row.versionName,
          gameIndex: row.gameIndex,
          generationId: row.generationId,
          generationName: row.generationName,
          versionGroupId: row.versionGroupId,
          versionGroupName: row.versionGroupName,
          regionName: row.regionName,
          flavorTextEs: row.flavorTextEs,
          flavorTextEn: row.flavorTextEn,
        ),
    ];
  }

  static Map<String, dynamic> _decodeConditions(String? raw) {
    if (raw == null || raw.isEmpty) return const {};

    try {
      final decoded = jsonDecode(raw);

      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } on FormatException {
      // Una condición malformada no debe impedir leer el Pokémon.
    }

    return const {};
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

  /// Intervalo mínimo entre recargas del catálogo mientras se sincroniza.
  static const _catalogMinInterval = Duration(milliseconds: 800);

  /// Observa el catálogo junto con sus tipos e imágenes.
  ///
  /// La primera carga es inmediata. Después, los cambios de tablas se agrupan:
  /// como máximo una recarga cada [_catalogMinInterval] (siempre con una
  /// recarga final), de modo que la sincronización inicial de ~27 páginas no
  /// dispare 27 consultas, mapeos y reconstrucciones completas de la lista.
  Stream<List<PokemonCatalogRecord>> watchCatalog() {
    late final StreamController<List<PokemonCatalogRecord>> controller;
    StreamSubscription<Set<TableUpdate>>? subscription;
    Timer? timer;
    DateTime? lastLoadEnd;
    var closed = false;
    var loading = false;
    var dirty = false;

    // `request` y `load` se llaman entre sí; Dart no permite usar una función
    // local antes de declararla, así que `load` se declara primero.
    late final Future<void> Function() load;

    void request() {
      // Ya hay una recarga programada que verá estos cambios.
      if (closed || timer != null) return;

      if (loading) {
        dirty = true;
        return;
      }

      final wait = lastLoadEnd == null
          ? Duration.zero
          : _catalogMinInterval - DateTime.now().difference(lastLoadEnd!);

      if (wait <= Duration.zero) {
        load();
      } else {
        timer = Timer(wait, () {
          timer = null;
          load();
        });
      }
    }

    load = () async {
      loading = true;
      dirty = false;

      try {
        final records = await _loadCatalog();

        if (!closed) controller.add(records);
      } catch (error, stackTrace) {
        if (!closed) controller.addError(error, stackTrace);
      } finally {
        loading = false;
        lastLoadEnd = DateTime.now();

        if (dirty && !closed) request();
      }
    };

    controller = StreamController<List<PokemonCatalogRecord>>(
      onListen: () {
        // Suscribirse antes de la primera carga para no perder cambios.
        subscription = tableUpdates(
            TableUpdateQuery.onAllTables([
              pokemons,
              pokemonTypes,
              types,
              pokemonImages,
              pokemonStats,
              pokemonSpecies,
            ])
        ).listen((_) => request());

        request();
      },
      onCancel: () async {
        closed = true;
        timer?.cancel();
        await subscription?.cancel();
      },
    );

    return controller.stream;
  }


  Future<List<PokemonCatalogRecord>> _loadCatalog() async {
    final query = select(pokemons).join([
      leftOuterJoin(
        pokemonTypes,
        pokemonTypes.pokemonId.equalsExp(pokemons.id),
      ),
      leftOuterJoin(
        types,
        types.id.equalsExp(pokemonTypes.typeId),
      ),
      leftOuterJoin(
        pokemonImages,
        pokemonImages.pokemonId.equalsExp(pokemons.id) &
        pokemonImages.kind.equals('official'),
      ),
    ]);

    query.orderBy([
      OrderingTerm.asc(pokemons.id),
      OrderingTerm.asc(pokemonTypes.slot),
    ]);

    final rows = await query.get();

    final pokemonById = <int, PokemonRow>{};
    final imageByPokemonId = <int, String?>{};
    final typesByPokemonId = <int, List<String>>{};

    for (final row in rows) {
      final pokemon = row.readTable(pokemons);
      final type = row.readTableOrNull(types);
      final image = row.readTableOrNull(pokemonImages);

      pokemonById[pokemon.id] = pokemon;

      if (image != null) {
        imageByPokemonId[pokemon.id] = image.remoteUrl;
      }

      final typeNames =
      typesByPokemonId.putIfAbsent(pokemon.id, () => []);

      if (type != null && !typeNames.contains(type.name)) {
        typeNames.add(type.name);
      }
    }

    if (pokemonById.isEmpty) return const [];

    final pokemonIds = pokemonById.keys.toList(growable: false);

    final speciesIds = pokemonById.values
        .map((pokemon) => pokemon.speciesId)
        .whereType<int>()
        .toSet()
        .toList(growable: false);

    // Estadísticas de todos los Pokémon en una sola consulta.
    final statRows = await (select(pokemonStats)
      ..where((stat) => stat.pokemonId.isIn(pokemonIds)))
        .get();

    final statsByPokemonId = <int, List<PokemonStatRecord>>{};

    for (final stat in statRows) {
      statsByPokemonId
          .putIfAbsent(stat.pokemonId, () => [])
          .add(
        PokemonStatRecord(
          name: stat.statName,
          baseValue: stat.baseValue,
        ),
      );
    }

    // Información de todas las especies en una sola consulta.
    final speciesRows = speciesIds.isEmpty
        ? <PokemonSpecy>[]
        : await (select(pokemonSpecies)
      ..where((species) => species.id.isIn(speciesIds)))
        .get();

    final speciesById = <int, PokemonSpeciesInfoRecord>{};

    for (final species in speciesRows) {
      speciesById[species.id] = PokemonSpeciesInfoRecord(
        speciesId: species.id,
        generationId: species.generationId,
        isLegendary: species.isLegendary,
        isMythical: species.isMythical,
        genderRate: species.genderRate,
        hasGenderDifferences: species.hasGenderDifferences,
        habitatName: species.habitatName,
      );
    }

    return [
      for (final pokemon in pokemonById.values)
        PokemonCatalogRecord(
          pokemon: pokemon,
          imageUrl: imageByPokemonId[pokemon.id],
          types: List.unmodifiable(
            typesByPokemonId[pokemon.id] ?? const [],
          ),
          stats: List.unmodifiable(
            statsByPokemonId[pokemon.id] ?? const [],
          ),
          speciesInfo: pokemon.speciesId == null
              ? null
              : speciesById[pokemon.speciesId],
        ),
    ];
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
