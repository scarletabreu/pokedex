import '../../../pokemon/domain/entities/pokemon.dart';

class TriviaQuestion {
  final Pokemon pokemon;
  final List<String> choices;

  const TriviaQuestion(this.pokemon, this.choices);
}
