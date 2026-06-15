import 'package:flutter/material.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';

class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key, this.showDecorativeSun = true});

  /// Home/level screens show the corner sun; game screen uses only soft clouds.
  final bool showDecorativeSun;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.backgroundTop,
                  AppColors.background,
                  AppColors.backgroundBottom,
                ],
              ),
            ),
            child: SizedBox.expand(),
          ),
          if (showDecorativeSun) ...[
            Positioned(
              right: -20,
              top: 36,
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.star.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.star.withValues(alpha: 0.35),
                      blurRadius: 24,
                      spreadRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 4,
              top: 52,
              child: Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.star,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
          const _DriftingCloud(left: 12, top: 88, scale: 1.0, duration: Duration(seconds: 18)),
          const _DriftingCloud(right: 20, top: 160, scale: 0.75, duration: Duration(seconds: 24)),
          const _DriftingCloud(left: 28, topPercent: 0.58, scale: 0.9, duration: Duration(seconds: 30)),
          const _DriftingCloud(right: 4, topPercent: 0.76, scale: 0.55, duration: Duration(seconds: 22)),
        ],
      ),
    );
  }
}

class _DriftingCloud extends StatefulWidget {
  const _DriftingCloud({
    this.left,
    this.right,
    this.top,
    this.topPercent,
    required this.scale,
    required this.duration,
  });

  final double? left;
  final double? right;
  final double? top;
  final double? topPercent;
  final double scale;
  final Duration duration;

  @override
  State<_DriftingCloud> createState() => _DriftingCloudState();
}

class _DriftingCloudState extends State<_DriftingCloud>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final dx = -18 + (_controller.value * 36);
        return Positioned(
          left: widget.left,
          right: widget.right,
          top: widget.top ??
              (widget.topPercent != null
                  ? MediaQuery.sizeOf(context).height * widget.topPercent!
                  : null),
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: Transform.scale(scale: widget.scale, child: child),
          ),
        );
      },
      child: Opacity(
        opacity: 0.9,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _cloudBubble(30),
            Transform.translate(offset: const Offset(-10, 0), child: _cloudBubble(44)),
            Transform.translate(offset: const Offset(-10, 0), child: _cloudBubble(34)),
          ],
        ),
      ),
    );
  }

  Widget _cloudBubble(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.95),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.8),
            blurRadius: 4,
          ),
        ],
      ),
    );
  }
}
