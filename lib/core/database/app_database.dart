import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// Catalogo
import 'tables/pokemon_forms.dart';
import 'tables/pokemon_species.dart';
import 'tables/pokemons.dart';
import 'tables/types.dart';
import 'tables/pokemon_types.dart';
import 'tables/pokemon_stats.dart';

// Habilidades y movimientos
import 'tables/abilities.dart';
import 'tables/pokemon_abilities.dart';
import 'tables/moves.dart';
import 'tables/pokemon_moves.dart';

// Detalles
import 'tables/pokemon_images.dart';
import 'tables/evolution_links.dart';
import 'tables/egg_groups.dart';
import 'tables/species_egg_groups.dart';
import 'tables/type_efficacy.dart';
import 'tables/pokemon_game_appearances.dart';
import 'tables/pokemon_game_sprites.dart';
import 'tables/pokemon_cries.dart';

// Usuario
import 'tables/favorites.dart';
import 'tables/trivia_results.dart';
import 'tables/achievements.dart';
import 'tables/unlocked_achievements.dart';
import 'tables/user_preferences.dart';

// Sincronizacion
import 'tables/sync_metadata.dart';
import 'tables/catalog_pages.dart';

// DAOs
import 'daos/pokemon_dao.dart';
import 'daos/favorite_dao.dart';
import 'daos/sync_metadata_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    PokemonSpecies,
    Pokemons,
    Types,
    PokemonTypes,
    PokemonForms,
    PokemonStats,
    Abilities,
    PokemonAbilities,
    Moves,
    PokemonMoves,
    PokemonImages,
    EvolutionLinks,
    EggGroups,
    SpeciesEggGroups,
    TypeEfficacy,
    PokemonGameAppearances,
    Favorites,
    TriviaResults,
    Achievements,
    UnlockedAchievements,
    UserPreferences,
    SyncMetadata,
    CatalogPages,
    PokemonGameSprites,
    PokemonCries,
  ],
  daos: [PokemonDao, FavoriteDao, SyncMetadataDao],
)
class AppDatabase extends _$AppDatabase {
  // Permite inyectar un executor para pruebas.
  AppDatabase(super.executor);

  // Base persistente en el dispositivo.
  AppDatabase.defaults() : super(driftDatabase(name: 'pokedex_db'));



  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },

    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },

    onUpgrade: (m, from, to) async {
      // Devuelve las columnas que existen actualmente en una tabla.
      Future<Set<String>> getColumns(String tableName) async {
        final rows = await customSelect(
          'PRAGMA table_info("$tableName")',
        ).get();

        return rows
            .map((row) => row.read<String>('name'))
            .toSet();
      }

      // Agrega una columna solamente si todavía no existe.
      Future<void> addColumnIfMissing(
          String tableName,
          String columnName,
          Future<void> Function() addColumn,
          ) async {
        final columns = await getColumns(tableName);

        if (!columns.contains(columnName)) {
          await addColumn();
        }
      }

      // Comprueba si una tabla existe.
      Future<bool> tableExists(String tableName) async {
        return (await getColumns(tableName)).isNotEmpty;
      }

      // Migración histórica: versión 1 -> 2.
      if (from < 2) {
        if (!await tableExists('pokemon_forms')) {
          await m.createTable(pokemonForms);
        }
      }

      // Migración histórica: versión 2 -> 3.
      if (from < 3) {
        await addColumnIfMissing(
          'pokemon_forms',
          'shiny_url',
              () => m.addColumn(
            pokemonForms,
            pokemonForms.shinyUrl,
          ),
        );

        await addColumnIfMissing(
          'pokemon_forms',
          'types_json',
              () => m.addColumn(
            pokemonForms,
            pokemonForms.typesJson,
          ),
        );
      }

      // Migración: versión 3 -> 4.
      if (from < 4) {
        await addColumnIfMissing(
          'pokemon_species',
          'gender_rate',
              () => m.addColumn(
            pokemonSpecies,
            pokemonSpecies.genderRate,
          ),
        );

        await addColumnIfMissing(
          'pokemon_species',
          'has_gender_differences',
              () => m.addColumn(
            pokemonSpecies,
            pokemonSpecies.hasGenderDifferences,
          ),
        );

        await addColumnIfMissing(
          'pokemon_species',
          'habitat_name',
              () => m.addColumn(
            pokemonSpecies,
            pokemonSpecies.habitatName,
          ),
        );
      }

      // Migración: versión 4 -> 5.
      if (from < 5) {
        await addColumnIfMissing(
          'pokemon_game_appearances',
          'game_index',
              () => m.addColumn(
            pokemonGameAppearances,
            pokemonGameAppearances.gameIndex,
          ),
        );

        await addColumnIfMissing(
          'pokemon_game_appearances',
          'generation_id',
              () => m.addColumn(
            pokemonGameAppearances,
            pokemonGameAppearances.generationId,
          ),
        );

        await addColumnIfMissing(
          'pokemon_game_appearances',
          'generation_name',
              () => m.addColumn(
            pokemonGameAppearances,
            pokemonGameAppearances.generationName,
          ),
        );

        await addColumnIfMissing(
          'pokemon_game_appearances',
          'version_group_id',
              () => m.addColumn(
            pokemonGameAppearances,
            pokemonGameAppearances.versionGroupId,
          ),
        );

        await addColumnIfMissing(
          'pokemon_game_appearances',
          'version_group_name',
              () => m.addColumn(
            pokemonGameAppearances,
            pokemonGameAppearances.versionGroupName,
          ),
        );

        await addColumnIfMissing(
          'pokemon_game_appearances',
          'flavor_text_es',
              () => m.addColumn(
            pokemonGameAppearances,
            pokemonGameAppearances.flavorTextEs,
          ),
        );

        await addColumnIfMissing(
          'pokemon_game_appearances',
          'flavor_text_en',
              () => m.addColumn(
            pokemonGameAppearances,
            pokemonGameAppearances.flavorTextEn,
          ),
        );

        if (!await tableExists('pokemon_game_sprites')) {
          await m.createTable(pokemonGameSprites);
        }

        if (!await tableExists('pokemon_cries')) {
          await m.createTable(pokemonCries);
        }
      }
    },
  );
}