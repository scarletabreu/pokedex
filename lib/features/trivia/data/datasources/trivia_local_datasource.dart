import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart' as db;
import '../../domain/entities/trivia_achievement.dart';
import '../../domain/entities/trivia_result.dart';

class TriviaLocalDataSource {
  final db.AppDatabase database;

  const TriviaLocalDataSource(this.database);

  Future<void> save(TriviaResult result) => database.transaction(() async {
    await database
        .into(database.triviaResults)
        .insert(
          db.TriviaResultsCompanion.insert(
            score: result.score,
            correctAnswers: result.correctAnswers,
            totalQuestions: result.totalQuestions,
            durationSeconds: result.durationSeconds,
            playedAt: result.playedAt,
            language: result.english ? 'en' : 'es',
          ),
        );
    for (final achievement in TriviaAchievement.all) {
      if (result.score < achievement.requiredScore) continue;
      await database
          .into(database.achievements)
          .insertOnConflictUpdate(
            db.AchievementsCompanion.insert(
              id: achievement.id,
              titleKey: achievement.id,
              requiredScore: achievement.requiredScore,
            ),
          );
      await database
          .into(database.unlockedAchievements)
          .insert(
            db.UnlockedAchievementsCompanion.insert(
              achievementId: achievement.id,
              unlockedAt: result.playedAt,
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  });

  Stream<List<TriviaResult>> watchRanking() {
    final query = database.select(database.triviaResults)
      ..orderBy([
        (row) => OrderingTerm.desc(row.score),
        (row) => OrderingTerm.asc(row.durationSeconds),
        (row) => OrderingTerm.desc(row.playedAt),
        (row) => OrderingTerm.desc(row.id),
      ])
      ..limit(20);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          TriviaResult(
            correctAnswers: row.correctAnswers,
            totalQuestions: row.totalQuestions,
            durationSeconds: row.durationSeconds,
            playedAt: row.playedAt,
            english: row.language == 'en',
          ),
      ],
    );
  }

  Stream<Set<String>> watchUnlocked() => database
      .select(database.unlockedAchievements)
      .watch()
      .map((rows) => {for (final row in rows) row.achievementId});
}
