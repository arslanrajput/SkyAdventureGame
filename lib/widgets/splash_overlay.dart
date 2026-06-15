import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';
import 'package:sky_advanture_game/widgets/app_icon_card.dart';
import 'package:sky_advanture_game/widgets/sky_background.dart';

class SplashOverlay extends StatefulWidget {
  const SplashOverlay({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends State<SplashOverlay>
    with TickerProviderStateMixin {
  static const _holdDuration = Duration(milliseconds: 2700);
  static const _fadeDuration = Duration(milliseconds: 500);

  late final AnimationController _pop;
  late final AnimationController _fade;
  Timer? _fadeTimer;

  @override
  void initState() {
    super.initState();
    _pop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _fade = AnimationController(
      vsync: this,
      duration: _fadeDuration,
    );

    _fadeTimer = Timer(_holdDuration, () {
      if (!mounted) return;
      _fade.forward().whenComplete(() {
        if (mounted) widget.onFinished();
      });
    });
  }

  @override
  void dispose() {
    _fadeTimer?.cancel();
    _pop.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0).animate(
        CurvedAnimation(parent: _fade, curve: Curves.easeOut),
      ),
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            const Positioned.fill(
              child: SkyBackground(showDecorativeSun: true),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: Tween<double>(begin: 0.82, end: 1).animate(
                        CurvedAnimation(
                          parent: _pop,
                          curve: Curves.elasticOut,
                        ),
                      ),
                      child: const AppIconCard(size: 168),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'SkyTrail Adventure',
                      textAlign: TextAlign.center,
                      style: AppTheme.heading(
                        context,
                        GoogleFonts.baloo2(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: AppColors.foreground,
                          height: 1.05,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const _BouncingDots(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BouncingDots extends StatefulWidget {
  const _BouncingDots();

  @override
  State<_BouncingDots> createState() => _BouncingDotsState();
}

class _BouncingDotsState extends State<_BouncingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final phase = (_controller.value + index * 0.2) % 1.0;
              final dy = -6 * (phase < 0.5 ? phase * 2 : (1 - phase) * 2);
              return Transform.translate(
                offset: Offset(0, dy),
                child: child,
              );
            },
            child: Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
            ),
          );
        }),
      ),
    );
  }
}
