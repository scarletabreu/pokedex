import 'package:drift/drift.dart';

import 'pokemons.dart';

class PokemonForms extends Table {
  IntColumn get id => integer()();

  IntColumn get pokemonId =>
      integer().references(Pokemons, #id, onDelete: KeyAction.cascade)();

  TextColumn get name => text()();

  TextColumn get formName => text().nullable()();

  TextColumn get shinyUrl => text().nullable()();

  TextColumn get typesJson => text().nullable()();

  TextColumn get imageUrl => text().nullable()();

  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  BoolColumn get isMega => boolean().withDefault(const Constant(false))();

  BoolColumn get isBattleOnly => boolean().withDefault(const Constant(false))();

  IntColumn get formOrder => integer().withDefault(const Constant(0))();

  IntColumn get versionGroupId => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {pokemonId, name},
  ];
}
