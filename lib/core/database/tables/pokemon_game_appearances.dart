import 'package:drift/drift.dart';

import 'pokemons.dart';

class PokemonGameAppearances extends Table {
  IntColumn get pokemonId => integer().references(Pokemons, #id)();

  IntColumn get versionId => integer()();

  TextColumn get versionName => text()();

  IntColumn get gameIndex => integer().nullable()();

  IntColumn get generationId => integer().nullable()();

  TextColumn get generationName => text().nullable()();

  IntColumn get versionGroupId => integer().nullable()();

  TextColumn get versionGroupName => text().nullable()();

  TextColumn get regionName => text().nullable()();

  TextColumn get flavorTextEs => text().nullable()();

  TextColumn get flavorTextEn => text().nullable()();

  @override
  Set<Column> get primaryKey => {pokemonId, versionId};
}
