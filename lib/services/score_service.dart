class ScoreService {
  static const Map<String, int> basePoints = {
    'beginner': 10,
    'easy': 20,
    'medium': 40,
    'hard': 70,
    'expert': 120,
    'master': 200,
    'extreme': 300,
  };

  static int bonusFromDuration(Duration d) {
    final s = d.inSeconds;
    if (s < 60) return 150;
    if (s <= 180) return 80;
    if (s <= 420) return 30;
    return 0;
  }

  static int computeScore(String difficulty, Duration duration) {
    return (basePoints[difficulty] ?? 0) + bonusFromDuration(duration);
  }
}
