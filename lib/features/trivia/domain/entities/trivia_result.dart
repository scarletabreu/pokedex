class TriviaResult {
  final int correctAnswers;
  final int totalQuestions;
  final int durationSeconds;
  final DateTime playedAt;
  final bool english;

  const TriviaResult({
    required this.correctAnswers,
    required this.totalQuestions,
    required this.durationSeconds,
    required this.playedAt,
    required this.english,
  });

  int get score => correctAnswers * 100;
}
