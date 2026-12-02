// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pokemon_dao.dart';

// ignore_for_file: type=lint
mixin _$PokemonDaoMixin on DatabaseAccessor<AppDatabase> {
  $PokemonSpeciesTable get pokemonSpecies => attachedDatabase.pokemonSpecies;
  $PokemonsTable get pokemons => attachedDatabase.pokemons;
  $TypesTable get types => attachedDatabase.types;
  $PokemonTypesTable get pokemonTypes => attachedDatabase.pokemonTypes;
  $PokemonImagesTable get pokemonImages => attachedDatabase.pokemonImages;
  $CatalogPagesTable get catalogPages => attachedDatabase.catalogPages;
  $PokemonStatsTable get pokemonStats => attachedDatabase.pokemonStats;
  $AbilitiesTable get abilities => attachedDatabase.abilities;
  $PokemonAbilitiesTable get pokemonAbilities =>
      attachedDatabase.pokemonAbilities;
  $MovesTable get moves => attachedDatabase.moves;
  $PokemonMovesTable get pokemonMoves => attachedDatabase.pokemonMoves;
  $PokemonFormsTable get pokemonForms => attachedDatabase.pokemonForms;
  $EvolutionLinksTable get evolutionLinks => attachedDatabase.evolutionLinks;
  $EggGroupsTable get eggGroups => attachedDatabase.eggGroups;
  $SpeciesEggGroupsTable get speciesEggGroups =>
      attachedDatabase.speciesEggGroups;
  $PokemonGameAppearancesTable get pokemonGameAppearances =>
      attachedDatabase.pokemonGameAppearances;
  $PokemonGameSpritesTable get pokemonGameSprites =>
      attachedDatabase.pokemonGameSprites;
  $PokemonCriesTable get pokemonCries => attachedDatabase.pokemonCries;
  PokemonDaoManager get managers => PokemonDaoManager(this);
}

class PokemonDaoManager {
  final _$PokemonDaoMixin _db;
  PokemonDaoManager(this._db);
  $$PokemonSpeciesTableTableManager get pokemonSpecies =>
      $$PokemonSpeciesTableTableManager(
        _db.attachedDatabase,
        _db.pokemonSpecies,
      );
  $$PokemonsTableTableManager get pokemons =>
      $$PokemonsTableTableManager(_db.attachedDatabase, _db.pokemons);
  $$TypesTableTableManager get types =>
      $$TypesTableTableManager(_db.attachedDatabase, _db.types);
  $$PokemonTypesTableTableManager get pokemonTypes =>
      $$PokemonTypesTableTableManager(_db.attachedDatabase, _db.pokemonTypes);
  $$PokemonImagesTableTableManager get pokemonImages =>
      $$PokemonImagesTableTableManager(_db.attachedDatabase, _db.pokemonImages);
  $$CatalogPagesTableTableManager get catalogPages =>
      $$CatalogPagesTableTableManager(_db.attachedDatabase, _db.catalogPages);
  $$PokemonStatsTableTableManager get pokemonStats =>
      $$PokemonStatsTableTableManager(_db.attachedDatabase, _db.pokemonStats);
  $$AbilitiesTableTableManager get abilities =>
      $$AbilitiesTableTableManager(_db.attachedDatabase, _db.abilities);
  $$PokemonAbilitiesTableTableManager get pokemonAbilities =>
      $$PokemonAbilitiesTableTableManager(
        _db.attachedDatabase,
        _db.pokemonAbilities,
      );
  $$MovesTableTableManager get moves =>
      $$MovesTableTableManager(_db.attachedDatabase, _db.moves);
  $$PokemonMovesTableTableManager get pokemonMoves =>
      $$PokemonMovesTableTableManager(_db.attachedDatabase, _db.pokemonMoves);
  $$PokemonFormsTableTableManager get pokemonForms =>
      $$PokemonFormsTableTableManager(_db.attachedDatabase, _db.pokemonForms);
  $$EvolutionLinksTableTableManager get evolutionLinks =>
      $$EvolutionLinksTableTableManager(
        _db.attachedDatabase,
        _db.evolutionLinks,
      );
  $$EggGroupsTableTableManager get eggGroups =>
      $$EggGroupsTableTableManager(_db.attachedDatabase, _db.eggGroups);
  $$SpeciesEggGroupsTableTableManager get speciesEggGroups =>
      $$SpeciesEggGroupsTableTableManager(
        _db.attachedDatabase,
        _db.speciesEggGroups,
      );
  $$PokemonGameAppearancesTableTableManager get pokemonGameAppearances =>
      $$PokemonGameAppearancesTableTableManager(
        _db.attachedDatabase,
        _db.pokemonGameAppearances,
      );
  $$PokemonGameSpritesTableTableManager get pokemonGameSprites =>
      $$PokemonGameSpritesTableTableManager(
        _db.attachedDatabase,
        _db.pokemonGameSprites,
      );
  $$PokemonCriesTableTableManager get pokemonCries =>
      $$PokemonCriesTableTableManager(_db.attachedDatabase, _db.pokemonCries);
}
