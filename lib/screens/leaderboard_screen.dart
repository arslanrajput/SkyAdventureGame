import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sky_advanture_game/data/game_data.dart';
import 'package:sky_advanture_game/providers/game_provider.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';

enum _LeaderScope { global, friends }

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  _LeaderScope _scope = _LeaderScope.global;

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<GameProvider>().progress;
    final bestTimes = progress.levels.values
        .map((l) => l.bestTime)
        .whereType<int>()
        .toList();
    final bestSeconds = bestTimes.isEmpty ? 0 : bestTimes.reduce((a, b) => a > b ? a : b);

    final playerEntry = LeaderEntry(
      rank: 0,
      name: 'You',
      avatar: 'YOU',
      stars: progress.totalStars,
      bestTime: bestSeconds > 0 ? formatTime(bestSeconds) : '--:--',
      isPlayer: true,
    );

    final pool = _scope == _LeaderScope.friends
        ? leaderboard.take(4).toList()
        : leaderboard;

    final ranked = [...pool, playerEntry]
      ..sort((a, b) => b.stars.compareTo(a.stars));
    final entries = [
      for (var i = 0; i < ranked.length; i++) ranked[i].copyWith(rank: i + 1),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Material(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: widget.onBack,
                  borderRadius: BorderRadius.circular(16),
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(Icons.chevron_left_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Leaderboard',
                      style: AppTheme.heading(
                        context,
                        GoogleFonts.baloo2(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      'Race to the top of the trail',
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
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _ScopeTab(
                  active: _scope == _LeaderScope.global,
                  label: 'Global',
                  icon: Icons.public_rounded,
                  onTap: () => setState(() => _scope = _LeaderScope.global),
                ),
                _ScopeTab(
                  active: _scope == _LeaderScope.friends,
                  label: 'Friends',
                  icon: Icons.people_rounded,
                  onTap: () => setState(() => _scope = _LeaderScope.friends),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemCount: entries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _LeaderRow(entry: entries[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScopeTab extends StatelessWidget {
  const _ScopeTab({
    required this.active,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final bool active;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: active ? AppColors.card : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: active
                      ? AppColors.foreground
                      : AppColors.mutedForeground,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: active
                        ? AppColors.foreground
                        : AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LeaderRow extends StatelessWidget {
  const _LeaderRow({required this.entry});

  final LeaderEntry entry;

  @override
  Widget build(BuildContext context) {
    Color medalBg;
    Color medalFg;

    switch (entry.rank) {
      case 1:
        medalBg = AppColors.star;
        medalFg = AppColors.accentForeground;
      case 2:
        medalBg = AppColors.mutedForeground.withValues(alpha: 0.3);
        medalFg = AppColors.foreground;
      case 3:
        medalBg = AppColors.chart4.withValues(alpha: 0.4);
        medalFg = AppColors.foreground;
      default:
        medalBg = AppColors.secondary;
        medalFg = AppColors.mutedForeground;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: entry.isPlayer
            ? AppColors.primary.withValues(alpha: 0.1)
            : AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: entry.isPlayer ? AppColors.primary : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: medalBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: entry.rank == 1
                ? Icon(Icons.workspace_premium_rounded, size: 20, color: medalFg)
                : Text(
                    '${entry.rank}',
                    style: AppTheme.heading(
                      context,
                      GoogleFonts.baloo2(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: medalFg,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              entry.avatar,
              style: AppTheme.heading(
                context,
                GoogleFonts.baloo2(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.heading(
                    context,
                    GoogleFonts.baloo2(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  'Best run ${entry.bestTime}',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.star.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                const Icon(Icons.star_rounded, size: 16, color: AppColors.star),
                const SizedBox(width: 4),
                Text(
                  '${entry.stars}',
                  style: AppTheme.heading(
                    context,
                    GoogleFonts.baloo2(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.accentForeground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
