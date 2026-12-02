import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/database_providers.dart';
import '../data/datasources/trivia_local_datasource.dart';
import '../data/repositories/trivia_repository_impl.dart';
import '../domain/repositories/trivia_repository.dart';

final triviaRepositoryProvider = Provider<TriviaRepository>(
  (ref) => TriviaRepositoryImpl(
    TriviaLocalDataSource(ref.watch(appDatabaseProvider)),
  ),
);
