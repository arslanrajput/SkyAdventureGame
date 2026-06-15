import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sky_advanture_game/data/game_data.dart' as game;

const _progressKey = 'skytrail_progress';

class GameProvider extends ChangeNotifier {
  GameProvider() {
    _restoreProgress();
  }

  game.Progress _progress = const game.Progress();
  bool _loaded = false;
  Set<String> _badgeSnapshot = {};

  game.Progress get progress => _progress;
  bool get isLoaded => _loaded;
  bool get loaded => _loaded;

  void snapshotBadges() {
    _badgeSnapshot = game.badges
        .where((badge) => badge.unlocked(_progress))
        .map((badge) => badge.id)
        .toSet();
  }

  List<game.GameBadge> badgesUnlockedThisRun() {
    return game.badges
        .where(
          (badge) =>
              badge.unlocked(_progress) && !_badgeSnapshot.contains(badge.id),
        )
        .toList();
  }

  bool isLevelUnlocked(int levelId) {
    if (levelId == game.levels.first.id) return true;
    final prevLevel =
        game.levels.where((l) => l.id == levelId - 1).firstOrNull;
    if (prevLevel == null) return true;
    return _progress.levels[prevLevel.id]?.completed == true;
  }

  Future<void> _restoreProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_progressKey);
      if (raw != null) {
        _progress = _decodeProgress(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {
      _progress = const game.Progress();
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> _persistProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _progressKey,
        jsonEncode(_encodeProgress(_progress)),
      );
    } catch (_) {
      // Ignore persistence errors; gameplay remains in memory.
    }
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
    final bestStars = _mathMax(prevLevel?.bestStars ?? 0, stars);
    final prevTime = prevLevel?.bestTime;
    final runTime = timeLeft;
    final bestTime =
        prevTime == null ? runTime : _mathMax(prevTime, runTime);

    final newLevels = Map<int, game.LevelResult>.from(_progress.levels);
    newLevels[levelId] = game.LevelResult(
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
    _persistProgress();
  }

  void reset() {
    _progress = const game.Progress();
    notifyListeners();
    _persistProgress();
  }

  Map<String, dynamic> _encodeProgress(game.Progress progress) {
    return {
      'totalStars': progress.totalStars,
      'ropesCleared': progress.ropesCleared,
      'ziplinesCleared': progress.ziplinesCleared,
      'perfectRuns': progress.perfectRuns,
      'levels': progress.levels.map(
        (key, value) => MapEntry(
          key.toString(),
          {
            'completed': value.completed,
            'bestStars': value.bestStars,
            'bestTime': value.bestTime,
          },
        ),
      ),
    };
  }

  game.Progress _decodeProgress(Map<String, dynamic> json) {
    final levelsJson = json['levels'] as Map<String, dynamic>? ?? {};
    final decodedLevels = <int, game.LevelResult>{};
    levelsJson.forEach((key, value) {
      final map = value as Map<String, dynamic>;
      decodedLevels[int.parse(key)] = game.LevelResult(
        completed: map['completed'] as bool? ?? false,
        bestStars: map['bestStars'] as int? ?? 0,
        bestTime: map['bestTime'] as int?,
      );
    });

    return game.Progress(
      totalStars: json['totalStars'] as int? ?? 0,
      levels: decodedLevels,
      ziplinesCleared: json['ziplinesCleared'] as int? ?? 0,
      ropesCleared: json['ropesCleared'] as int? ?? 0,
      perfectRuns: json['perfectRuns'] as int? ?? 0,
    );
  }
}

int _mathMax(int a, int b) => a > b ? a : b;
