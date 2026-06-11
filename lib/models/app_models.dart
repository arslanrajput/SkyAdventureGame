enum AppScreen { home, levels, game, results, badges, leaderboard }

class RunSummary {
  const RunSummary({
    required this.levelId,
    required this.stars,
    required this.maxStars,
    required this.timeLeft,
    required this.lives,
    required this.points,
    required this.perfect,
  });

  final int levelId;
  final int stars;
  final int maxStars;
  final int timeLeft;
  final int lives;
  final int points;
  final bool perfect;
}
