import '../../domain/entities/trivia_question.dart';
import '../../domain/entities/trivia_result.dart';

class TriviaState {
  final List<TriviaQuestion> questions;
  final int index;
  final int correct;
  final int secondsLeft;
  final TriviaResult? result;
  final bool saving;
  final bool saveFailed;

  const TriviaState({
    this.questions = const [],
    this.index = 0,
    this.correct = 0,
    this.secondsLeft = 60,
    this.result,
    this.saving = false,
    this.saveFailed = false,
  });

  TriviaState copyWith({
    int? index,
    int? correct,
    int? secondsLeft,
    TriviaResult? result,
    bool? saving,
    bool? saveFailed,
  }) => TriviaState(
    questions: questions,
    index: index ?? this.index,
    correct: correct ?? this.correct,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    result: result ?? this.result,
    saving: saving ?? this.saving,
    saveFailed: saveFailed ?? this.saveFailed,
  );
}
