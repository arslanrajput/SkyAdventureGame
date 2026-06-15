import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sky_advanture_game/data/game_data.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';
import 'package:sky_advanture_game/widgets/fox_mascot.dart';

enum TrailFeedback { great, ok, miss }

class TrailField extends StatefulWidget {
  const TrailField({
    super.key,
    required this.obstacle,
    required this.step,
    required this.total,
    required this.feedback,
  });

  final ObstacleKind obstacle;
  final int step;
  final int total;
  final TrailFeedback? feedback;

  @override
  State<TrailField> createState() => _TrailFieldState();
}

class _TrailFieldState extends State<TrailField> with TickerProviderStateMixin {
  late final AnimationController _controller;
  TrailFeedback? _lastFeedback;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void didUpdateWidget(covariant TrailField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.feedback != oldWidget.feedback && widget.feedback != null) {
      _playFeedback(widget.feedback!);
    }
  }

  void _playFeedback(TrailFeedback feedback) {
    setState(() => _lastFeedback = feedback);
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pos = widget.total > 1
        ? (widget.step / (widget.total - 1)) * 68 + 14
        : 42.0;

    return Container(
      height: 190,
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.trailBox,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.borderLight, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned(left: 20, top: 16, child: _MiniCloud(size: 30)),
          const Positioned(right: 24, top: 24, child: _MiniCloud(size: 24)),
          const Positioned(left: 10, bottom: 16, child: _Platform()),
          const Positioned(right: 10, bottom: 16, child: _Platform()),
          Positioned(
            left: 40,
            right: 40,
            bottom: 42,
            child: _ObstacleVisual(kind: widget.obstacle),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            left: pos / 100 * (MediaQuery.sizeOf(context).width - 72),
            bottom: 30,
            child: _MascotAnimated(
              controller: _controller,
              feedback: _lastFeedback,
            ),
          ),
          if (widget.feedback == TrailFeedback.great)
            Positioned(
              top: 10,
              left: 0,
              right: 0,
              child: Text(
                '+ Star!',
                textAlign: TextAlign.center,
                style: AppTheme.heading(
                  context,
                  GoogleFonts.baloo2(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.star,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniCloud extends StatelessWidget {
  const _MiniCloud({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.9,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _bubble(size * 0.55),
          Transform.translate(
            offset: Offset(-size * 0.18, 0),
            child: _bubble(size * 0.8),
          ),
        ],
      ),
    );
  }

  Widget _bubble(double s) {
    return Container(
      width: s,
      height: s,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _MascotAnimated extends StatelessWidget {
  const _MascotAnimated({
    required this.controller,
    required this.feedback,
  });

  final AnimationController controller;
  final TrailFeedback? feedback;

  @override
  Widget build(BuildContext context) {
    if (feedback == null) {
      return const FoxMascot(size: 52);
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        double dy = 0;
        double rotation = 0;
        double opacity = 1;

        if (feedback == TrailFeedback.great) {
          dy = -14 * math.sin(controller.value * math.pi);
        } else if (feedback == TrailFeedback.miss) {
          dy = 28 * controller.value;
          rotation = 22 * controller.value * math.pi / 180;
          opacity = 1 - (0.55 * controller.value);
        }

        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.rotate(angle: rotation, child: child),
          ),
        );
      },
      child: const FoxMascot(size: 52),
    );
  }
}

class _Platform extends StatelessWidget {
  const _Platform();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 34,
      child: Column(
        children: [
          Container(
            height: 10,
            decoration: BoxDecoration(
              color: AppColors.success,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ObstacleVisual extends StatelessWidget {
  const _ObstacleVisual({required this.kind});

  final ObstacleKind kind;

  @override
  Widget build(BuildContext context) {
    switch (kind) {
      case ObstacleKind.bridge:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(15, (i) {
            if (i.isOdd) {
              return const SizedBox(width: 5);
            }
            return Container(
              width: 14,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.bridgeOrange,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      case ObstacleKind.rope:
        return CustomPaint(
          size: const Size(double.infinity, 34),
          painter: _RopePainter(),
        );
      case ObstacleKind.zipline:
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Transform.rotate(
              angle: -3 * math.pi / 180,
              child: Container(
                height: 3,
                decoration: BoxDecoration(
                  color: AppColors.foreground.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Positioned(
              right: 6,
              top: -5,
              child: Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.foreground.withValues(alpha: 0.55),
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        );
    }
  }
}

class _RopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.bridgeOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, 4)
      ..quadraticBezierTo(size.width / 2, 36, size.width, 4);

    _drawDashedPath(canvas, path, paint, const [3, 6]);
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint,
    List<double> dashPattern,
  ) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      var draw = true;
      var patternIndex = 0;
      while (distance < metric.length) {
        final segment = dashPattern[patternIndex % dashPattern.length];
        if (draw) {
          canvas.drawPath(
            metric.extractPath(distance, distance + segment),
            paint,
          );
        }
        distance += segment;
        draw = !draw;
        patternIndex += 1;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
