import 'package:flutter/foundation.dart';
import 'package:sky_advanture_game/data/game_data.dart';

class GameProvider extends ChangeNotifier {
  Progress _progress = const Progress();

  Progress get progress => _progress;

  bool isLevelUnlocked(int levelId) {
    if (levelId == levels.first.id) return true;
    final prevLevel = levels.where((l) => l.id == levelId - 1).firstOrNull;
    if (prevLevel == null) return true;
    return _progress.levels[prevLevel.id]?.completed == true;
  }

  void recordRun({
    required int levelId,
    required int stars,
    required int timeLeft,
    required int lives,
    required int ropesCleared,
    required int ziplinesCleared,
    required bool perfect,
  }) {
    final prevLevel = _progress.levels[levelId];
    final bestStars = (prevLevel?.bestStars ?? 0) > stars
        ? prevLevel!.bestStars
        : stars;
    final prevTime = prevLevel?.bestTime;
    final runTime = timeLeft;
    final bestTime = prevTime == null
        ? runTime
        : (prevTime > runTime ? prevTime : runTime);

    final newLevels = Map<int, LevelResult>.from(_progress.levels);
    newLevels[levelId] = LevelResult(
      completed: true,
      bestStars: bestStars,
      bestTime: bestTime,
    );

    final totalStars = newLevels.values.fold<int>(
      0,
      (sum, level) => sum + level.bestStars,
    );

    _progress = _progress.copyWith(
      totalStars: totalStars,
      levels: newLevels,
      ropesCleared: _progress.ropesCleared + ropesCleared,
      ziplinesCleared: _progress.ziplinesCleared + ziplinesCleared,
      perfectRuns: _progress.perfectRuns + (perfect ? 1 : 0),
    );
    notifyListeners();
  }

  void reset() {
    _progress = const Progress();
    notifyListeners();
  }
}
