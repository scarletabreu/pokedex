import '../entities/trivia_result.dart';

abstract interface class TriviaRepository {
  Future<void> save(TriviaResult result);
  Stream<List<TriviaResult>> watchRanking();
  Stream<Set<String>> watchUnlocked();
}
