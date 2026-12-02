import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';

void main() {
  test('conserva las formas existentes al migrar desde la versión 2', () async {
    final database = AppDatabase(
      NativeDatabase.memory(
        setup: (sqlite) {
          sqlite.execute('''
        CREATE TABLE pokemon_species (
          id INTEGER PRIMARY KEY,
          name TEXT NOT NULL,
          generation_id INTEGER,
          evolution_chain_id INTEGER,
          is_legendary INTEGER NOT NULL DEFAULT 0,
          is_mythical INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE pokemon_game_appearances (
          pokemon_id INTEGER NOT NULL,
          version_id INTEGER NOT NULL,
          version_name TEXT NOT NULL,
          region_name TEXT,
          PRIMARY KEY (pokemon_id, version_id)
        );
        CREATE TABLE pokemon_forms (
          id INTEGER PRIMARY KEY,
          pokemon_id INTEGER NOT NULL,
          name TEXT NOT NULL,
          form_name TEXT,
          image_url TEXT,
          is_default INTEGER NOT NULL DEFAULT 0,
          is_mega INTEGER NOT NULL DEFAULT 0,
          is_battle_only INTEGER NOT NULL DEFAULT 0,
          form_order INTEGER NOT NULL DEFAULT 0,
          version_group_id INTEGER,
          UNIQUE (pokemon_id, name)
        );
        INSERT INTO pokemon_forms (id, pokemon_id, name) VALUES (10041, 493, 'arceus-bug');
        PRAGMA user_version = 2;
      ''');
        },
      ),
    );
    addTearDown(database.close);

    final form = await database.select(database.pokemonForms).getSingle();
    expect(form.name, 'arceus-bug');
    expect(form.shinyUrl, isNull);
    expect(form.typesJson, isNull);
  });
}
