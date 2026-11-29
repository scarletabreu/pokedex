import '../../domain/entities/trivia_result.dart';
import '../../domain/repositories/trivia_repository.dart';
import '../datasources/trivia_local_datasource.dart';

class TriviaRepositoryImpl implements TriviaRepository {
  final TriviaLocalDataSource local;

  const TriviaRepositoryImpl(this.local);

  @override
  Future<void> save(TriviaResult result) => local.save(result);
  @override
  Stream<List<TriviaResult>> watchRanking() => local.watchRanking();
  @override
  Stream<Set<String>> watchUnlocked() => local.watchUnlocked();
}
