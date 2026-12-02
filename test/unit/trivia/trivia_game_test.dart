import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_result.dart';
import 'package:pokedex/features/trivia/domain/repositories/trivia_repository.dart';
import 'package:pokedex/features/trivia/di/trivia_dependencies.dart';
import 'package:pokedex/features/trivia/presentation/providers/trivia_game_notifier.dart';

class _LocalTrivia implements TriviaRepository {
  final results = <TriviaResult>[];

  @override
  Future<void> save(TriviaResult result) async => results.add(result);
  @override
  Stream<List<TriviaResult>> watchRanking() => Stream.value(results);
  @override
  Stream<Set<String>> watchUnlocked() => Stream.value({});
}

void main() {
  test(
    'calcula el resultado y guarda una sola vez al terminar la partida',
    () async {
      final repository = _LocalTrivia();
      final container = ProviderContainer(
        overrides: [triviaRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(triviaGameProvider, (_, _) {});
      addTearDown(subscription.close);

      final game = container.read(triviaGameProvider.notifier);
      game.start([
        for (var index = 0; index < 5; index++)
          Pokemon(
            id: index,
            name: 'pokemon-$index',
            types: const [PokemonType(name: 'fire')],
          ),
      ], true);
      for (var index = 0; index < 5; index++) {
        final question = container.read(triviaGameProvider).questions[index];
        game.answer(index, question.pokemon.name);
        game.answer(index, question.pokemon.name);
      }

      await game.retrySave();
      expect(repository.results.single.score, 500);
      expect(repository.results.single.english, isTrue);
      expect(container.read(triviaGameProvider).result?.correctAnswers, 5);
    },
  );
}
