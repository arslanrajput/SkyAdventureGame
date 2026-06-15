import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sky_advanture_game/data/game_data.dart';
import 'package:sky_advanture_game/providers/game_provider.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';
import 'package:sky_advanture_game/widgets/screen_chrome.dart';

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
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(
            title: 'Choose a Trail',
            subtitle: 'Clear a level to unlock the next!',
            onBack: onBack,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.separated(
              itemCount: levels.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final level = levels[index];
                final unlocked = game.isLevelUnlocked(level.id);
                final result = game.progress.levels[level.id];

                return Opacity(
                  opacity: unlocked ? 1 : 0.58,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: unlocked ? () => onPlay(level.id) : null,
                      borderRadius: BorderRadius.circular(36),
                      child: Ink(
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(36),
                          border: Border.all(
                            color: AppColors.borderLight,
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Color(level.color),
                                  shape: BoxShape.circle,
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
                                        size: 24,
                                      ),
                              ),
                              const SizedBox(width: 14),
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
                                                color: AppColors.foreground,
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
                                    const SizedBox(height: 3),
                                    Text(
                                      level.theme,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.nunito(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.mutedForeground,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 15,
                                          color: AppColors.star,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${result?.bestStars ?? 0}/${level.stars}',
                                          style: GoogleFonts.nunito(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.mutedForeground,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        const Icon(
                                          Icons.access_time_rounded,
                                          size: 15,
                                          color: AppColors.mutedForeground,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${level.parTime}s',
                                          style: GoogleFonts.nunito(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.mutedForeground,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              if (unlocked)
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(0x400091EA),
                                        blurRadius: 8,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow_rounded,
                                    color: AppColors.primaryForeground,
                                    size: 28,
                                  ),
                                ),
                            ],
                          ),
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

class _DifficultyPill extends StatelessWidget {
  const _DifficultyPill({required this.difficulty});

  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    final label = difficultyLabel(difficulty);
    late Color bg;
    late Color fg;

    switch (difficulty) {
      case Difficulty.easy:
        bg = const Color(0xFFDFF5E8);
        fg = const Color(0xFF2E8B57);
      case Difficulty.medium:
        bg = const Color(0xFFFFE8C8);
        fg = const Color(0xFFC76B00);
      case Difficulty.hard:
        bg = const Color(0xFFFDE2E2);
        fg = const Color(0xFFC0392B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.nunito(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: fg,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
