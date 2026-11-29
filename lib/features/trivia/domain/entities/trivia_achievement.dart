class TriviaAchievement {
  final String id;
  final String spanish;
  final String english;
  final int requiredScore;

  const TriviaAchievement(
    this.id,
    this.spanish,
    this.english,
    this.requiredScore,
  );

  static const all = [
    TriviaAchievement(
      'first-100',
      'Primer acierto',
      'First correct answer',
      100,
    ),
    TriviaAchievement('three-300', 'Buen ojo', 'Sharp eye', 300),
    TriviaAchievement('perfect-500', 'Partida perfecta', 'Perfect game', 500),
  ];
}
