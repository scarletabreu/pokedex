import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart' show AppDatabase;
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:pokedex/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:pokedex/features/settings/domain/entities/app_settings.dart';
import 'package:pokedex/features/trivia/data/datasources/trivia_local_datasource.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_result.dart'
    as trivia;
import 'package:pokedex/features/trivia/domain/usecases/generate_trivia_questions.dart';

void main() {
  test(
    'genera cinco preguntas con respuestas distintas desde el catálogo local',
    () {
      final generate = GenerateTriviaQuestions();
      final catalog = [
        for (var i = 1; i <= 5; i++)
          Pokemon(
            id: i,
            name: 'pokemon-$i',
            types: const [PokemonType(name: 'grass')],
          ),
      ];

      expect(generate(catalog.take(4).toList()), isEmpty);
      final questions = generate(catalog);
      expect(
        questions.map((question) => question.pokemon.id).toSet(),
        hasLength(5),
      );
      for (final question in questions) {
        expect(question.choices.toSet(), hasLength(4));
        expect(question.choices, contains(question.pokemon.name));
      }
    },
  );

  test(
    'conserva clasificación, logros y apariencia al reabrir SQLite',
    () async {
      final dir = Directory.systemTemp.createTempSync('pokedex-trivia-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/local.db');

      final initial = AppDatabase(NativeDatabase(file));
      trivia.TriviaResult result(int correct, int seconds) =>
          trivia.TriviaResult(
            correctAnswers: correct,
            totalQuestions: 5,
            durationSeconds: seconds,
            playedAt: DateTime(2026, 10, 27),
            english: true,
          );

      try {
        final local = TriviaLocalDataSource(initial);
        await local.save(result(3, 10));
        await local.save(result(5, 20));
        await local.save(result(5, 15));
        await SettingsRepositoryImpl(SettingsLocalDataSource(initial))
            .saveAppearance(AppAppearance.ocean);
      } finally {
        await initial.close();
      }

      final reopened = AppDatabase(NativeDatabase(file));
      try {
        final local = TriviaLocalDataSource(reopened);
        final ranking = await local.watchRanking().first;
        expect(
          ranking.map((result) => (result.score, result.durationSeconds)),
          [(500, 15), (500, 20), (300, 10)],
        );
        expect(await local.watchUnlocked().first, {
          'first-100',
          'three-300',
          'perfect-500',
        });
        expect(
          await SettingsRepositoryImpl(SettingsLocalDataSource(reopened))
              .watchAppearance()
              .first,
          AppAppearance.ocean,
        );
      } finally {
        await reopened.close();
      }
    },
  );
}
