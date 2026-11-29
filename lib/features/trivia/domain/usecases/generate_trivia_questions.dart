import '../../../pokemon/domain/entities/pokemon.dart';
import '../entities/trivia_question.dart';

class GenerateTriviaQuestions {
  static const questionCount = 5;

  List<TriviaQuestion> call(List<Pokemon> catalog) {
    final pool = {
      for (final pokemon in catalog)
        if (pokemon.isDefault && pokemon.types.isNotEmpty)
          pokemon.name: pokemon,
    }.values.toList()..shuffle();
    if (pool.length < questionCount) return const [];

    return [
      for (final pokemon in pool.take(questionCount))
        TriviaQuestion(
          pokemon,
          [
            pokemon.name,
            ...(pool.where((option) => option.id != pokemon.id).toList()
                  ..shuffle())
                .take(3)
                .map((option) => option.name),
          ]..shuffle(),
        ),
    ];
  }
}
