import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sky_advanture_game/data/game_data.dart';
import 'package:sky_advanture_game/models/app_models.dart';
import 'package:sky_advanture_game/providers/game_provider.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';
import 'package:sky_advanture_game/widgets/trail_field.dart';

enum _GamePhase { ready, playing, won, lost }

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.levelId,
    required this.onExit,
    required this.onFinish,
  });

  final int levelId;
  final VoidCallback onExit;
  final ValueChanged<RunSummary> onFinish;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  static const _safeHalf = 18.0;
  static const _starHalf = 6.0;

  late final Level _level;
  _GamePhase _phase = _GamePhase.ready;
  int _step = 0;
  int _lives = 3;
  int _stars = 0;
  late int _timeLeft;
  double _marker = 0;
  int _direction = 1;
  TrailFeedback? _feedback;
  bool _shake = false;

  int _ropesCleared = 0;
  int _ziplinesCleared = 0;

  Ticker? _ticker;
  Timer? _countdown;
  late final math.Random _random;

  @override
  void initState() {
    super.initState();
    _level = levelById(widget.levelId);
    _timeLeft = _level.parTime;
    _random = math.Random();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _countdown?.cancel();
    super.dispose();
  }

  double get _speed => 0.9 + _level.id * 0.18 + _step * 0.06;

  void _startPlaying() {
    setState(() => _phase = _GamePhase.playing);
    _startMarkerSweep();
    _startCountdown();
  }

  void _startMarkerSweep() {
    _ticker?.dispose();
    var last = DateTime.now().millisecondsSinceEpoch.toDouble();
    _ticker = createTicker((_) {
      final now = DateTime.now().millisecondsSinceEpoch.toDouble();
      final dt = now - last;
      last = now;
      setState(() {
        var next = _marker + _direction * _speed * (dt / 16);
        if (next >= 100) {
          next = 100;
          _direction = -1;
        } else if (next <= 0) {
          next = 0;
          _direction = 1;
        }
        _marker = next;
      });
    })..start();
  }

  void _startCountdown() {
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft <= 1) {
        timer.cancel();
        _endGame(won: false);
      } else {
        setState(() => _timeLeft -= 1);
      }
    });
  }

  void _endGame({required bool won}) {
    _ticker?.dispose();
    _countdown?.cancel();
    setState(() => _phase = won ? _GamePhase.won : _GamePhase.lost);

    final finalLives = won ? _lives : 0;
    final finalStars = _stars;
    final perfect = won && _lives == 3;
    final timeLeft = won ? _timeLeft : 0;

    context.read<GameProvider>().recordRun(
          levelId: _level.id,
          stars: finalStars,
          timeLeft: timeLeft,
          lives: finalLives,
          ropesCleared: _ropesCleared,
          ziplinesCleared: _ziplinesCleared,
          perfect: perfect,
        );

    final points = pointsForRun(finalStars, timeLeft, finalLives);

    Future.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      widget.onFinish(
        RunSummary(
          levelId: _level.id,
          stars: finalStars,
          maxStars: _level.stars,
          timeLeft: timeLeft,
          lives: finalLives,
          points: points,
          perfect: perfect,
        ),
      );
    });
  }

  void _handleTap() {
    if (_phase == _GamePhase.ready) {
      _startPlaying();
      return;
    }
    if (_phase != _GamePhase.playing) return;

    final dist = (_marker - 50).abs();
    final obstacle = _level.obstacles[_step];

    if (dist <= _starHalf) {
      setState(() {
        _stars += 1;
        _feedback = TrailFeedback.great;
      });
      _advance(obstacle);
    } else if (dist <= _safeHalf) {
      setState(() => _feedback = TrailFeedback.ok);
      _advance(obstacle);
    } else {
      setState(() {
        _feedback = TrailFeedback.miss;
        _shake = true;
      });
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => _shake = false);
      });
      setState(() {
        _lives -= 1;
        if (_lives <= 0) _endGame(won: false);
      });
    }

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _feedback = null);
    });
  }

  void _advance(ObstacleKind obstacle) {
    if (obstacle == ObstacleKind.rope) _ropesCleared += 1;
    if (obstacle == ObstacleKind.zipline) _ziplinesCleared += 1;

    final nextStep = _step + 1;
    if (nextStep >= _level.obstacles.length) {
      _endGame(won: true);
    } else {
      setState(() {
        _step = nextStep;
        _marker = _random.nextBool() ? 0 : 100;
        _direction = _random.nextBool() ? 1 : -1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentObstacle =
        _level.obstacles[math.min(_step, _level.obstacles.length - 1)];
    final progressPct = _step / _level.obstacles.length;

    Widget content = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: Row(
            children: [
              _IconButton(onPressed: widget.onExit, icon: Icons.close_rounded),
              const Spacer(),
              Row(
                children: List.generate(3, (i) {
                  return Icon(
                    Icons.favorite_rounded,
                    size: 20,
                    color: i < _lives
                        ? AppColors.destructive
                        : AppColors.mutedForeground.withValues(alpha: 0.4),
                  );
                }),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _timeLeft <= 5
                      ? AppColors.destructive.withValues(alpha: 0.15)
                      : AppColors.secondary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: _timeLeft <= 5
                          ? AppColors.destructive
                          : AppColors.secondaryForeground,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_timeLeft}s',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: _timeLeft <= 5
                            ? AppColors.destructive
                            : AppColors.secondaryForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.star.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: AppColors.star),
                    const SizedBox(width: 4),
                    Text(
                      '$_stars',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _level.name,
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                  Text(
                    '${math.min(_step + 1, _level.obstacles.length)}/${_level.obstacles.length}',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progressPct,
                  minHeight: 10,
                  backgroundColor: AppColors.secondary,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                TrailField(
                  obstacle: currentObstacle,
                  step: _step,
                  total: _level.obstacles.length,
                  feedback: _feedback,
                ),
                Text(
                  obstacleLabel(currentObstacle),
                  style: AppTheme.heading(
                    context,
                    GoogleFonts.baloo2(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  _phase == _GamePhase.ready
                      ? 'Tap GO when the marker hits the green zone!'
                      : 'Stop in the bright center for a star!',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 16),
                _TimingMeter(marker: _marker),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: SizedBox(
            width: double.infinity,
            height: 64,
            child: FilledButton(
              onPressed: _phase == _GamePhase.won || _phase == _GamePhase.lost
                  ? null
                  : _handleTap,
              style: FilledButton.styleFrom(
                backgroundColor: _buttonColor(),
                foregroundColor: _buttonForeground(),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 4,
              ),
              child: Text(
                _buttonLabel(),
                style: AppTheme.heading(
                  context,
                  GoogleFonts.baloo2(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    if (_shake) {
      content = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 350),
        builder: (context, value, child) {
          final dx = math.sin(value * math.pi * 4) * 8;
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: content,
      );
    }

    return content;
  }

  Color _buttonColor() {
    switch (_feedback) {
      case TrailFeedback.great:
        return AppColors.star;
      case TrailFeedback.miss:
        return AppColors.destructive;
      default:
        return AppColors.primary;
    }
  }

  Color _buttonForeground() {
    if (_feedback == TrailFeedback.miss) {
      return AppColors.primaryForeground;
    }
    return AppColors.foreground;
  }

  String _buttonLabel() {
    switch (_phase) {
      case _GamePhase.ready:
        return 'GO!';
      case _GamePhase.won:
        return 'Trail Cleared!';
      case _GamePhase.lost:
        return 'Oh no!';
      case _GamePhase.playing:
        switch (_feedback) {
          case TrailFeedback.great:
            return 'Star! +';
          case TrailFeedback.ok:
            return 'Nice!';
          case TrailFeedback.miss:
            return 'Missed!';
          case null:
            return 'TAP!';
        }
    }
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({required this.onPressed, required this.icon});

  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.secondary,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 18),
        ),
      ),
    );
  }
}

class _TimingMeter extends StatelessWidget {
  const _TimingMeter({required this.marker});

  final double marker;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return Stack(
            children: [
              Positioned(
                left: width * 0.32,
                width: width * 0.36,
                top: 0,
                bottom: 0,
                child: ColoredBox(
                  color: AppColors.success.withValues(alpha: 0.25),
                ),
              ),
              Positioned(
                left: width * 0.44,
                width: width * 0.12,
                top: 0,
                bottom: 0,
                child: ColoredBox(
                  color: AppColors.star.withValues(alpha: 0.6),
                ),
              ),
              Positioned(
                left: width * marker / 100 - 3,
                top: 4,
                bottom: 4,
                child: Container(
                  width: 6,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
