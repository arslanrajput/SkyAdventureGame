import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sky_advanture_game/data/game_data.dart';
import 'package:sky_advanture_game/models/app_models.dart';
import 'package:sky_advanture_game/providers/game_provider.dart';
import 'package:sky_advanture_game/screens/badges_screen.dart';
import 'package:sky_advanture_game/screens/game_screen.dart';
import 'package:sky_advanture_game/screens/home_screen.dart';
import 'package:sky_advanture_game/screens/leaderboard_screen.dart';
import 'package:sky_advanture_game/screens/level_select_screen.dart';
import 'package:sky_advanture_game/screens/results_screen.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/widgets/bottom_nav.dart';
import 'package:sky_advanture_game/widgets/sky_background.dart';
import 'package:sky_advanture_game/widgets/splash_overlay.dart';

class SkyTrailApp extends StatelessWidget {
  const SkyTrailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameProvider(),
      child: const _SkyTrailRoot(),
    );
  }
}

class _SkyTrailRoot extends StatefulWidget {
  const _SkyTrailRoot();

  @override
  State<_SkyTrailRoot> createState() => _SkyTrailRootState();
}

class _SkyTrailRootState extends State<_SkyTrailRoot> {
  AppScreen _screen = AppScreen.home;
  int? _activeLevel;
  int _gameSession = 0;
  RunSummary? _lastRun;
  Set<String> _badgesBeforeRun = {};
  bool _showSplash = true;

  void _startLevel(int levelId) {
    final progress = context.read<GameProvider>().progress;
    _badgesBeforeRun = badges
        .where((badge) => badge.unlocked(progress))
        .map((badge) => badge.id)
        .toSet();
    setState(() {
      _activeLevel = levelId;
      _gameSession += 1;
      _screen = AppScreen.game;
    });
  }

  void _finishRun(RunSummary summary) {
    setState(() {
      _lastRun = summary;
      _screen = AppScreen.results;
    });
  }

  bool get _showNav =>
      _screen != AppScreen.game && _screen != AppScreen.results;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Stack(
              children: [
                Positioned.fill(
                  child: SkyBackground(
                    showDecorativeSun: _screen != AppScreen.game,
                  ),
                ),
                Positioned.fill(
                  child: Column(
                    children: [
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: _buildScreen(),
                        ),
                      ),
                      if (_showNav)
                        BottomNav(
                          screen: _screen,
                          onNavigate: (screen) => setState(() => _screen = screen),
                        ),
                    ],
                  ),
                ),
                if (_showSplash)
                  Positioned.fill(
                    child: SplashOverlay(
                      onFinished: () => setState(() => _showSplash = false),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScreen() {
    switch (_screen) {
      case AppScreen.home:
        return HomeScreen(
          key: const ValueKey('home'),
          onNavigate: (screen) => setState(() => _screen = screen),
        );
      case AppScreen.levels:
        return LevelSelectScreen(
          key: const ValueKey('levels'),
          onBack: () => setState(() => _screen = AppScreen.home),
          onPlay: _startLevel,
        );
      case AppScreen.game:
        return GameScreen(
          key: ValueKey('game-$_activeLevel-$_gameSession'),
          levelId: _activeLevel!,
          onExit: () => setState(() => _screen = AppScreen.levels),
          onFinish: _finishRun,
        );
      case AppScreen.results:
        return ResultsScreen(
          key: const ValueKey('results'),
          run: _lastRun!,
          badgesBeforeRun: _badgesBeforeRun,
          onReplay: () => _startLevel(_lastRun!.levelId),
          onLevels: () => setState(() => _screen = AppScreen.levels),
          onNext: _startLevel,
        );
      case AppScreen.badges:
        return BadgesScreen(
          key: const ValueKey('badges'),
          onBack: () => setState(() => _screen = AppScreen.home),
        );
      case AppScreen.leaderboard:
        return LeaderboardScreen(
          key: const ValueKey('leaderboard'),
          onBack: () => setState(() => _screen = AppScreen.home),
        );
    }
  }
}
