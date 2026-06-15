import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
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
  bool _ended = false;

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
    if (_ended) return;
    _ended = true;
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
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            children: [
              _CloseButton(onPressed: widget.onExit),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    final alive = i < _lives;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Icon(
                        alive
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 24,
                        color: alive
                            ? AppColors.destructive
                            : AppColors.mutedForeground
                                .withValues(alpha: 0.35),
                      ),
                    );
                  }),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 15,
                      color: _timeLeft <= 5
                          ? AppColors.destructive
                          : AppColors.secondaryForeground,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_timeLeft}s',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: _timeLeft <= 5
                            ? AppColors.destructive
                            : AppColors.secondaryForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: AppColors.star,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '$_stars',
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: AppColors.foreground,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _level.name,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 40,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.centerLeft,
                  children: [
                    Positioned(
                      left: 0,
                      right: 48,
                      top: 16,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progressPct.clamp(0.02, 1.0),
                          minHeight: 8,
                          backgroundColor: AppColors.secondary,
                          color: AppColors.primary.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.star,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.star.withValues(alpha: 0.55),
                              blurRadius: 16,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Text(
                          '${math.min(_step + 1, _level.obstacles.length)}/${_level.obstacles.length}',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.foreground,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TrailField(
                        obstacle: currentObstacle,
                        step: _step,
                        total: _level.obstacles.length,
                        feedback: _feedback,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        obstacleLabel(currentObstacle),
                        style: AppTheme.heading(
                          context,
                          GoogleFonts.baloo2(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.foreground,
                            height: 1.1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          _phase == _GamePhase.ready
                              ? 'Tap GO when the marker hits the green zone!'
                              : 'Stop in the bright center for a star!',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedForeground,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _TimingMeter(
                        marker: _marker,
                        ready: _phase == _GamePhase.ready,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: _TapButton(
            enabled: _phase != _GamePhase.won && _phase != _GamePhase.lost,
            backgroundColor: _buttonColor(),
            foregroundColor: _buttonForeground(),
            label: _buttonLabel(),
            onTap: _handleTap,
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
    return AppColors.primaryForeground;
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

class _TapButton extends StatefulWidget {
  const _TapButton({
    required this.enabled,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.label,
    required this.onTap,
  });

  final bool enabled;
  final Color backgroundColor;
  final Color foregroundColor;
  final String label;
  final VoidCallback onTap;

  @override
  State<_TapButton> createState() => _TapButtonState();
}

class _TapButtonState extends State<_TapButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.enabled
          ? (_) {
              setState(() => _pressed = false);
              HapticFeedback.lightImpact();
              widget.onTap();
            }
          : null,
      onTapCancel: widget.enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 100),
        child: AnimatedOpacity(
          opacity: widget.enabled ? 1 : 0.5,
          duration: const Duration(milliseconds: 150),
          child: Container(
            width: double.infinity,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.backgroundColor,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Text(
              widget.label,
              style: AppTheme.heading(
                context,
                GoogleFonts.baloo2(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: widget.foregroundColor,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.secondary,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 38,
          height: 38,
          child: Icon(
            Icons.close_rounded,
            size: 20,
            color: AppColors.secondaryForeground,
          ),
        ),
      ),
    );
  }
}

class _TimingMeter extends StatelessWidget {
  const _TimingMeter({required this.marker, required this.ready});

  final double marker;
  final bool ready;

  static const _safeHalf = 18.0;
  static const _starHalf = 6.0;
  static const _zoneGreen = Color(0xFFC8EBD4);
  static const _zoneYellow = Color(0xFFFFE082);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.borderLight),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final safeLeft = (50 - _safeHalf) / 100 * width;
          final safeWidth = _safeHalf * 2 / 100 * width;
          final starLeft = (50 - _starHalf) / 100 * width;
          final starWidth = _starHalf * 2 / 100 * width;

          return Stack(
            children: [
              if (ready) ...[
                Positioned(
                  left: width * 0.29,
                  width: width * 0.13,
                  top: 0,
                  bottom: 0,
                  child: const ColoredBox(color: _zoneGreen),
                ),
                Positioned(
                  left: width * 0.435,
                  width: width * 0.13,
                  top: 0,
                  bottom: 0,
                  child: const ColoredBox(color: _zoneYellow),
                ),
                Positioned(
                  left: width * 0.58,
                  width: width * 0.13,
                  top: 0,
                  bottom: 0,
                  child: const ColoredBox(color: _zoneGreen),
                ),
              ] else ...[
                Positioned(
                  left: safeLeft,
                  width: safeWidth,
                  top: 0,
                  bottom: 0,
                  child: const ColoredBox(color: _zoneGreen),
                ),
                Positioned(
                  left: starLeft,
                  width: starWidth,
                  top: 0,
                  bottom: 0,
                  child: const ColoredBox(color: _zoneYellow),
                ),
              ],
              Positioned(
                left: (width * marker / 100 - 2).clamp(0, width - 4),
                top: 8,
                bottom: 8,
                child: Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(999),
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
