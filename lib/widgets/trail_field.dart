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

class _TrailFieldState extends State<TrailField>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  TrailFeedback? _lastFeedback;

  @override
  void didUpdateWidget(covariant TrailField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.feedback != oldWidget.feedback && widget.feedback != null) {
      _startFeedbackAnimation(widget.feedback!);
    }
  }

  void _startFeedbackAnimation(TrailFeedback feedback) {
    _controller?.dispose();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    setState(() => _lastFeedback = feedback);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pos = widget.total > 1
        ? (widget.step / (widget.total - 1)) * 70 + 12
        : 42.0;

    return Container(
      height: 176,
      margin: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x263B7DD8),
            Color(0x264DBF7A),
          ],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned(left: 8, bottom: 24, child: _Platform()),
          const Positioned(right: 8, bottom: 24, child: _Platform()),
          Positioned(
            left: 48,
            right: 48,
            bottom: 52,
            child: _ObstacleVisual(kind: widget.obstacle),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            left: pos / 100 * (MediaQuery.sizeOf(context).width - 80),
            bottom: 48,
            child: _MascotAnimated(
              controller: _controller,
              feedback: _lastFeedback,
            ),
          ),
          if (widget.feedback == TrailFeedback.great)
            Positioned(
              top: 16,
              left: 0,
              right: 0,
              child: Text(
                '+ Star!',
                textAlign: TextAlign.center,
                style: AppTheme.heading(
                  context,
                  GoogleFonts.baloo2(
                    fontSize: 20,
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

class _MascotAnimated extends StatelessWidget {
  const _MascotAnimated({
    required this.controller,
    required this.feedback,
  });

  final AnimationController? controller;
  final TrailFeedback? feedback;

  @override
  Widget build(BuildContext context) {
    if (controller == null || feedback == null) {
      return const FoxMascot(size: 56);
    }

    return AnimatedBuilder(
      animation: controller!,
      builder: (context, child) {
        double dy = 0;
        double rotation = 0;
        double opacity = 1;

        if (feedback == TrailFeedback.great) {
          dy = -18 * math.sin(controller!.value * math.pi);
        } else if (feedback == TrailFeedback.miss) {
          dy = 40 * controller!.value;
          rotation = 25 * controller!.value * math.pi / 180;
          opacity = 1 - (0.6 * controller!.value);
        }

        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.rotate(
              angle: rotation,
              child: child,
            ),
          ),
        );
      },
      child: const FoxMascot(size: 56),
    );
  }
}

class _Platform extends StatelessWidget {
  const _Platform();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 40,
      child: Column(
        children: [
          Container(
            height: 12,
            decoration: const BoxDecoration(
              color: AppColors.success,
              borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.6),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(6),
                ),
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
          children: List.generate(9, (i) {
            return Expanded(
              child: Transform.translate(
                offset: Offset(0, math.sin(i.toDouble()) * 3),
                child: Container(
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            );
          }),
        );
      case ObstacleKind.rope:
        return CustomPaint(
          size: const Size(double.infinity, 40),
          painter: _RopePainter(),
        );
      case ObstacleKind.zipline:
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Transform.rotate(
              angle: -3 * math.pi / 180,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.foreground.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Positioned(
              right: 8,
              top: -4,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.foreground.withValues(alpha: 0.6),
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
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, 4)
      ..quadraticBezierTo(size.width / 2, 48, size.width, 4);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
