import 'package:drift/drift.dart';

import 'pokemons.dart';

class PokemonCries extends Table {
  IntColumn get pokemonId =>
      integer().references(Pokemons, #id, onDelete: KeyAction.cascade)();

  TextColumn get latestUrl => text().nullable()();

  TextColumn get legacyUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {pokemonId};
}
