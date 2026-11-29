import '../entities/trivia_result.dart';
import '../repositories/trivia_repository.dart';

class SaveTriviaResult {
  final TriviaRepository repository;

  const SaveTriviaResult(this.repository);

  Future<void> call(TriviaResult result) => repository.save(result);
}
