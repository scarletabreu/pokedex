import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';

void main() {
  test('migra las formas existentes de la versión 2 a la 3', () async {
    final database = AppDatabase(
      NativeDatabase.memory(
        setup: (sqlite) {
          sqlite.execute('''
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
