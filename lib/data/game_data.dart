enum ObstacleKind { bridge, rope, zipline }

enum Difficulty { easy, medium, hard }

class Level {
  const Level({
    required this.id,
    required this.name,
    required this.theme,
    required this.difficulty,
    required this.obstacles,
    required this.stars,
    required this.parTime,
    required this.color,
  });

  final int id;
  final String name;
  final String theme;
  final Difficulty difficulty;
  final List<ObstacleKind> obstacles;
  final int stars;
  final int parTime;
  final int color;
}

class LevelResult {
  const LevelResult({
    required this.completed,
    required this.bestStars,
    required this.bestTime,
  });

  final bool completed;
  final int bestStars;
  final int? bestTime;
}

class Progress {
  const Progress({
    this.totalStars = 0,
    this.levels = const {},
    this.ziplinesCleared = 0,
    this.ropesCleared = 0,
    this.perfectRuns = 0,
  });

  final int totalStars;
  final Map<int, LevelResult> levels;
  final int ziplinesCleared;
  final int ropesCleared;
  final int perfectRuns;

  Progress copyWith({
    int? totalStars,
    Map<int, LevelResult>? levels,
    int? ziplinesCleared,
    int? ropesCleared,
    int? perfectRuns,
  }) {
    return Progress(
      totalStars: totalStars ?? this.totalStars,
      levels: levels ?? this.levels,
      ziplinesCleared: ziplinesCleared ?? this.ziplinesCleared,
      ropesCleared: ropesCleared ?? this.ropesCleared,
      perfectRuns: perfectRuns ?? this.perfectRuns,
    );
  }
}

class GameBadge {
  const GameBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.unlocked,
  });

  final String id;
  final String name;
  final String description;
  final BadgeIcon icon;
  final bool Function(Progress progress) unlocked;
}

enum BadgeIcon { rope, trophy, zap, star, flame, crown }

class LeaderEntry {
  const LeaderEntry({
    required this.rank,
    required this.name,
    required this.avatar,
    required this.stars,
    required this.bestTime,
    this.isPlayer = false,
  });

  final int rank;
  final String name;
  final String avatar;
  final int stars;
  final String bestTime;
  final bool isPlayer;

  LeaderEntry copyWith({int? rank}) {
    return LeaderEntry(
      rank: rank ?? this.rank,
      name: name,
      avatar: avatar,
      stars: stars,
      bestTime: bestTime,
      isPlayer: isPlayer,
    );
  }
}

const levels = <Level>[
  Level(
    id: 1,
    name: 'Mossy Bridge',
    theme: 'Forest Canopy',
    difficulty: Difficulty.easy,
    obstacles: [ObstacleKind.bridge, ObstacleKind.bridge, ObstacleKind.rope],
    stars: 3,
    parTime: 30,
    color: 0xFF5CB85C,
  ),
  Level(
    id: 2,
    name: 'Rope Tangle',
    theme: 'Jungle Heights',
    difficulty: Difficulty.easy,
    obstacles: [
      ObstacleKind.rope,
      ObstacleKind.bridge,
      ObstacleKind.rope,
      ObstacleKind.bridge,
    ],
    stars: 4,
    parTime: 38,
    color: 0xFF0091EA,
  ),
  Level(
    id: 3,
    name: 'Zip & Soar',
    theme: 'Cloud Valley',
    difficulty: Difficulty.medium,
    obstacles: [
      ObstacleKind.zipline,
      ObstacleKind.bridge,
      ObstacleKind.rope,
      ObstacleKind.zipline,
    ],
    stars: 5,
    parTime: 42,
    color: 0xFFFF9F6B,
  ),
  Level(
    id: 4,
    name: 'Windy Crossing',
    theme: 'Mountain Peaks',
    difficulty: Difficulty.medium,
    obstacles: [
      ObstacleKind.bridge,
      ObstacleKind.zipline,
      ObstacleKind.rope,
      ObstacleKind.bridge,
      ObstacleKind.rope,
    ],
    stars: 5,
    parTime: 48,
    color: 0xFFFFD54F,
  ),
  Level(
    id: 5,
    name: 'Sky Summit',
    theme: 'Starlit Heights',
    difficulty: Difficulty.hard,
    obstacles: [
      ObstacleKind.zipline,
      ObstacleKind.rope,
      ObstacleKind.bridge,
      ObstacleKind.zipline,
      ObstacleKind.rope,
      ObstacleKind.bridge,
    ],
    stars: 6,
    parTime: 55,
    color: 0xFFE57373,
  ),
];

final badges = <GameBadge>[
  GameBadge(
    id: 'first-steps',
    name: 'First Steps',
    description: 'Complete your very first level.',
    icon: BadgeIcon.star,
    unlocked: (p) => p.levels.values.any((l) => l.completed),
  ),
  GameBadge(
    id: 'rope-master',
    name: 'Rope Master',
    description: 'Cross 6 rope obstacles without falling.',
    icon: BadgeIcon.rope,
    unlocked: (p) => p.ropesCleared >= 6,
  ),
  GameBadge(
    id: 'zip-zoom',
    name: 'Zip Zoom',
    description: 'Ride 4 zip lines across the trail.',
    icon: BadgeIcon.zap,
    unlocked: (p) => p.ziplinesCleared >= 4,
  ),
  GameBadge(
    id: 'trail-champ',
    name: 'Trail Champ',
    description: 'Collect 15 stars in total.',
    icon: BadgeIcon.trophy,
    unlocked: (p) => p.totalStars >= 15,
  ),
  GameBadge(
    id: 'no-falls',
    name: 'Flawless Flyer',
    description: 'Finish a level without losing a single life.',
    icon: BadgeIcon.flame,
    unlocked: (p) => p.perfectRuns >= 1,
  ),
  GameBadge(
    id: 'summit-king',
    name: 'Summit Royalty',
    description: 'Complete every level in the adventure.',
    icon: BadgeIcon.crown,
    unlocked: (p) => levels.every((lv) => p.levels[lv.id]?.completed == true),
  ),
];

const leaderboard = <LeaderEntry>[
  LeaderEntry(rank: 1, name: 'PixelPanda', avatar: 'PP', stars: 28, bestTime: '2:41'),
  LeaderEntry(rank: 2, name: 'SkyHopper', avatar: 'SH', stars: 26, bestTime: '2:58'),
  LeaderEntry(rank: 3, name: 'ZoomZara', avatar: 'ZZ', stars: 24, bestTime: '3:05'),
  LeaderEntry(rank: 4, name: 'RopeRiley', avatar: 'RR', stars: 21, bestTime: '3:22'),
  LeaderEntry(rank: 5, name: 'CloudCleo', avatar: 'CC', stars: 19, bestTime: '3:40'),
  LeaderEntry(rank: 6, name: 'BridgeBo', avatar: 'BB', stars: 17, bestTime: '3:51'),
];

int pointsForRun(int stars, int timeLeft, int lives) {
  return stars * 100 + (timeLeft > 0 ? timeLeft : 0) * 10 + lives * 50;
}

String difficultyLabel(Difficulty difficulty) {
  switch (difficulty) {
    case Difficulty.easy:
      return 'Easy';
    case Difficulty.medium:
      return 'Medium';
    case Difficulty.hard:
      return 'Hard';
  }
}

String obstacleLabel(ObstacleKind kind) {
  switch (kind) {
    case ObstacleKind.bridge:
      return 'Wobbly Bridge';
    case ObstacleKind.rope:
      return 'Swinging Rope';
    case ObstacleKind.zipline:
      return 'Zip Line';
  }
}

String formatTime(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

Level levelById(int id) => levels.firstWhere((l) => l.id == id);
