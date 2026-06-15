import 'package:flutter/material.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/widgets/fox_mascot.dart';

/// Pip peeking over a rope bridge — used on the splash screen app-icon card.
class AppIconCard extends StatelessWidget {
  const AppIconCard({super.key, this.size = 168});

  final double size;

  static const _asset = 'assets/images/app-icon.png';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.035),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(size * 0.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: size * 0.14,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.17),
        child: Image.asset(
          _asset,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _ComposedIcon(size: size),
        ),
      ),
    );
  }
}

class _ComposedIcon extends StatelessWidget {
  const _ComposedIcon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.16),
            AppColors.success.withValues(alpha: 0.12),
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: size * 0.12,
            right: size * 0.12,
            bottom: size * 0.22,
            child: Row(
              children: List.generate(7, (i) {
                return Expanded(
                  child: Container(
                    height: size * 0.04,
                    margin: EdgeInsets.symmetric(horizontal: size * 0.012),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                );
              }),
            ),
          ),
          Positioned(
            bottom: 0,
            child: FoxMascot(size: size * 0.72),
          ),
          Positioned(
            top: size * 0.1,
            right: size * 0.22,
            child: Icon(
              Icons.star_rounded,
              size: size * 0.1,
              color: AppColors.star,
            ),
          ),
        ],
      ),
    );
  }
}
