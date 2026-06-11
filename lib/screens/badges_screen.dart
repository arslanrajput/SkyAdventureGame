import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sky_advanture_game/data/game_data.dart' as game;
import 'package:sky_advanture_game/providers/game_provider.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<GameProvider>().progress;
    final unlockedCount =
        game.badges.where((b) => b.unlocked(progress)).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _BackButton(onPressed: onBack),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Achievement Badges',
                      style: AppTheme.heading(
                        context,
                        GoogleFonts.baloo2(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '$unlockedCount of ${game.badges.length} unlocked',
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: game.badges.length,
              itemBuilder: (context, index) {
                final badge = game.badges[index];
                final unlocked = badge.unlocked(progress);
                return _BadgeCard(badge: badge, unlocked: unlocked);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.secondary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(Icons.chevron_left_rounded),
        ),
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge, required this.unlocked});

  final game.Badge badge;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: unlocked
            ? AppColors.card
            : AppColors.secondary.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: unlocked
                  ? AppColors.star.withValues(alpha: 0.3)
                  : AppColors.muted,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              unlocked ? _iconFor(badge.icon) : Icons.lock_rounded,
              size: 32,
              color: unlocked
                  ? AppColors.accentForeground
                  : AppColors.mutedForeground.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            badge.name,
            textAlign: TextAlign.center,
            style: AppTheme.heading(
              context,
              GoogleFonts.baloo2(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: unlocked ? AppColors.foreground : AppColors.mutedForeground,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            badge.description,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedForeground,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(game.BadgeIcon icon) {
    switch (icon) {
      case game.BadgeIcon.rope:
        return Icons.cable_rounded;
      case game.BadgeIcon.trophy:
        return Icons.emoji_events_rounded;
      case game.BadgeIcon.zap:
        return Icons.bolt_rounded;
      case game.BadgeIcon.star:
        return Icons.star_rounded;
      case game.BadgeIcon.flame:
        return Icons.local_fire_department_rounded;
      case game.BadgeIcon.crown:
        return Icons.workspace_premium_rounded;
    }
  }
}
