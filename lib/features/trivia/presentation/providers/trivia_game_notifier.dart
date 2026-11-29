import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/database_providers.dart';
import '../../../pokemon/domain/entities/pokemon.dart';
import '../../data/datasources/trivia_local_datasource.dart';
import '../../data/repositories/trivia_repository_impl.dart';
import '../../domain/entities/trivia_result.dart';
import '../../domain/repositories/trivia_repository.dart';
import '../../domain/usecases/generate_trivia_questions.dart';
import '../../domain/usecases/save_trivia_result.dart';
import '../widgets/trivia_state.dart';

final triviaRepositoryProvider = Provider<TriviaRepository>(
  (ref) => TriviaRepositoryImpl(
    TriviaLocalDataSource(ref.watch(appDatabaseProvider)),
  ),
);
final triviaRankingProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(triviaRepositoryProvider).watchRanking(),
);
final triviaAchievementsProvider = StreamProvider.autoDispose(
  (ref) => ref.watch(triviaRepositoryProvider).watchUnlocked(),
);
final triviaGameProvider =
    NotifierProvider.autoDispose<TriviaGameNotifier, TriviaState>(
      TriviaGameNotifier.new,
    );

class TriviaGameNotifier extends Notifier<TriviaState> {
  static const timeLimit = 60;
  Timer? _timer;
  final _clock = Stopwatch();
  bool _english = false;

  @override
  TriviaState build() {
    ref.onDispose(() => _timer?.cancel());
    return const TriviaState();
  }

  void start(List<Pokemon> catalog, bool english) {
    if (state.saving || state.saveFailed) return;
    final questions = GenerateTriviaQuestions()(catalog);
    if (questions.isEmpty) return;

    _english = english;
    _timer?.cancel();
    _clock
      ..reset()
      ..start();
    state = TriviaState(questions: questions, secondsLeft: timeLimit);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final remaining = timeLimit - _clock.elapsed.inSeconds;
      if (remaining <= 0) {
        _finish(state.correct);
      } else {
        state = state.copyWith(secondsLeft: remaining);
      }
    });
  }

  void answer(int index, String choice) {
    if (state.result != null ||
        state.questions.isEmpty ||
        state.index != index) {
      return;
    }
    if (_clock.elapsed.inSeconds >= timeLimit) {
      _finish(state.correct);
      return;
    }
    final correct =
        state.correct + (state.questions[index].pokemon.name == choice ? 1 : 0);
    if (index + 1 == state.questions.length) {
      _finish(correct);
      return;
    }
    state = state.copyWith(index: index + 1, correct: correct);
  }

  void _finish(int correct) {
    _timer?.cancel();
    _clock.stop();
    state = state.copyWith(
      result: TriviaResult(
        correctAnswers: correct,
        totalQuestions: state.questions.length,
        durationSeconds: _clock.elapsed.inSeconds.clamp(0, timeLimit),
        playedAt: DateTime.now(),
        english: _english,
      ),
    );
    unawaited(_save());
  }

  Future<void> retrySave() async {
    if (state.saveFailed) await _save();
  }

  Future<void> _save() async {
    final result = state.result;
    if (result == null || state.saving) return;

    state = state.copyWith(saving: true, saveFailed: false);
    try {
      await SaveTriviaResult(ref.read(triviaRepositoryProvider))(result);
    } catch (_) {
      if (ref.mounted) state = state.copyWith(saveFailed: true);
    } finally {
      if (ref.mounted) state = state.copyWith(saving: false);
    }
  }
}
