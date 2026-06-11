import 'package:flutter/material.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';

class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x663B7DD8),
                  AppColors.background,
                  Color(0x264DBF7A),
                ],
              ),
            ),
          ),
          Positioned(
            right: -24,
            top: 40,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.star.withValues(alpha: 0.7),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.star.withValues(alpha: 0.3),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: -8,
            top: 56,
            child: Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.star,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const _DriftingCloud(left: 16, top: 96, scale: 1.0, duration: Duration(seconds: 18)),
          const _DriftingCloud(right: 24, top: 176, scale: 0.7, duration: Duration(seconds: 24)),
          const _DriftingCloud(left: 40, topPercent: 0.6, scale: 0.9, duration: Duration(seconds: 30)),
          const _DriftingCloud(right: 8, topPercent: 0.78, scale: 0.6, duration: Duration(seconds: 22)),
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
        final dx = -20 + (_controller.value * 40);
        return Positioned(
          left: widget.left,
          right: widget.right,
          top: widget.top ??
              (widget.topPercent != null
                  ? MediaQuery.sizeOf(context).height * widget.topPercent!
                  : null),
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: Transform.scale(
              scale: widget.scale,
              child: child,
            ),
          ),
        );
      },
      child: Opacity(
        opacity: 0.8,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _cloudBubble(32),
            Transform.translate(offset: const Offset(-12, 0), child: _cloudBubble(48)),
            Transform.translate(offset: const Offset(-12, 0), child: _cloudBubble(36)),
          ],
        ),
      ),
    );
  }

  Widget _cloudBubble(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.card,
        shape: BoxShape.circle,
      ),
    );
  }
}
