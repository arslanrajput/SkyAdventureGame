import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sky_advanture_game/models/app_models.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.screen,
    required this.onNavigate,
  });

  final AppScreen screen;
  final ValueChanged<AppScreen> onNavigate;

  static const _items = [
    (AppScreen.home, 'Home', Icons.home_rounded),
    (AppScreen.levels, 'Levels', Icons.map_rounded),
    (AppScreen.badges, 'Badges', Icons.emoji_events_rounded),
    (AppScreen.leaderboard, 'Ranks', Icons.emoji_events_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: _items.map((item) {
          final active = screen == item.$1;
          return Expanded(
            child: Material(
              color: active ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () => onNavigate(item.$1),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.$3,
                        size: 20,
                        color: active
                            ? AppColors.primaryForeground
                            : AppColors.mutedForeground,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$2,
                        style: AppTheme.body(
                          context,
                          GoogleFonts.nunito(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: active
                                ? AppColors.primaryForeground
                                : AppColors.mutedForeground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
