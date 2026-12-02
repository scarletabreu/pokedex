import 'package:drift/drift.dart';

import 'pokemons.dart';

class PokemonGameSprites extends Table {
  IntColumn get pokemonId =>
      integer().references(Pokemons, #id, onDelete: KeyAction.cascade)();

  TextColumn get generationKey => text()();

  TextColumn get generationName => text()();

  TextColumn get gameKey => text()();

  TextColumn get gameName => text()();

  TextColumn get frontDefault => text().nullable()();

  TextColumn get backDefault => text().nullable()();

  TextColumn get frontShiny => text().nullable()();

  TextColumn get backShiny => text().nullable()();

  TextColumn get frontFemale => text().nullable()();

  TextColumn get backFemale => text().nullable()();

  TextColumn get frontShinyFemale => text().nullable()();

  TextColumn get backShinyFemale => text().nullable()();

  @override
  Set<Column> get primaryKey => {pokemonId, generationKey, gameKey};
}
