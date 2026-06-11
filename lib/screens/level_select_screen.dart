import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sky_advanture_game/data/game_data.dart';
import 'package:sky_advanture_game/providers/game_provider.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({
    super.key,
    required this.onBack,
    required this.onPlay,
  });

  final VoidCallback onBack;
  final ValueChanged<int> onPlay;

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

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
                      'Choose a Trail',
                      style: AppTheme.heading(
                        context,
                        GoogleFonts.baloo2(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      'Clear a level to unlock the next!',
                      style: AppTheme.body(
                        context,
                        GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.separated(
              itemCount: levels.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final level = levels[index];
                final unlocked = game.isLevelUnlocked(level.id);
                final result = game.progress.levels[level.id];

                return Opacity(
                  opacity: unlocked ? 1 : 0.6,
                  child: Material(
                    color: AppColors.card.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(24),
                    child: InkWell(
                      onTap: unlocked ? () => onPlay(level.id) : null,
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Color(level.color),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: unlocked
                                  ? Text(
                                      '${level.id}',
                                      style: AppTheme.heading(
                                        context,
                                        GoogleFonts.baloo2(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryForeground,
                                        ),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.lock_rounded,
                                      color: AppColors.primaryForeground,
                                    ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          level.name,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTheme.heading(
                                            context,
                                            GoogleFonts.baloo2(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      _DifficultyPill(
                                        difficulty: level.difficulty,
                                      ),
                                    ],
                                  ),
                                  Text(
                                    level.theme,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.body(
                                      context,
                                      GoogleFonts.nunito(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.mutedForeground,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 14,
                                        color: AppColors.star,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${result?.bestStars ?? 0}/${level.stars}',
                                        style: AppTheme.body(
                                          context,
                                          GoogleFonts.nunito(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.mutedForeground,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Icon(
                                        Icons.access_time_rounded,
                                        size: 14,
                                        color: AppColors.mutedForeground,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${level.parTime}s',
                                        style: AppTheme.body(
                                          context,
                                          GoogleFonts.nunito(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.mutedForeground,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (unlocked)
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: AppColors.primaryForeground,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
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

class _DifficultyPill extends StatelessWidget {
  const _DifficultyPill({required this.difficulty});

  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    final label = difficultyLabel(difficulty);
    Color bg;
    Color fg;

    switch (difficulty) {
      case Difficulty.easy:
        bg = AppColors.success.withValues(alpha: 0.2);
        fg = AppColors.success;
      case Difficulty.medium:
        bg = AppColors.star.withValues(alpha: 0.3);
        fg = AppColors.foreground;
      case Difficulty.hard:
        bg = AppColors.destructive.withValues(alpha: 0.15);
        fg = AppColors.destructive;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.nunito(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: fg,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
