import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sky_advanture_game/data/game_data.dart';
import 'package:sky_advanture_game/providers/game_provider.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';
import 'package:sky_advanture_game/widgets/screen_chrome.dart';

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
    final bestSeconds =
        bestTimes.isEmpty ? 0 : bestTimes.reduce((a, b) => a > b ? a : b);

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
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScreenHeader(
            title: 'Leaderboard',
            subtitle: 'Race to the top of the trail',
            onBack: widget.onBack,
          ),
          const SizedBox(height: 18),
          PillTabBar(
            activeIndex: _scope == _LeaderScope.global ? 0 : 1,
            onChanged: (i) => setState(
              () => _scope = i == 0 ? _LeaderScope.global : _LeaderScope.friends,
            ),
            tabs: const [
              ('Global', Icons.public_rounded),
              ('Friends', Icons.people_outline_rounded),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.separated(
              itemCount: entries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _LeaderRow(entry: entries[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderRow extends StatelessWidget {
  const _LeaderRow({required this.entry});

  final LeaderEntry entry;

  @override
  Widget build(BuildContext context) {
    final rankStyle = _rankStyle(entry.rank);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: entry.isPlayer ? AppColors.playerCardBg : AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: entry.isPlayer ? AppColors.primary : AppColors.border,
          width: entry.isPlayer ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: rankStyle.bg,
              shape: BoxShape.circle,
            ),
            child: entry.rank == 1
                ? Icon(Icons.workspace_premium_rounded,
                    size: 20, color: rankStyle.fg)
                : Text(
                    '${entry.rank}',
                    style: AppTheme.heading(
                      context,
                      GoogleFonts.baloo2(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: rankStyle.fg,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              entry.avatar,
              style: AppTheme.heading(
                context,
                GoogleFonts.baloo2(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.foreground,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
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
                      color: AppColors.foreground,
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.scorePill,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 16,
                  color: AppColors.scorePillText,
                ),
                const SizedBox(width: 4),
                Text(
                  '${entry.stars}',
                  style: AppTheme.heading(
                    context,
                    GoogleFonts.baloo2(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.scorePillText,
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

  ({Color bg, Color fg}) _rankStyle(int rank) {
    if (rank == 1) {
      return (bg: AppColors.star, fg: AppColors.scorePillText);
    }
    return (bg: AppColors.secondary, fg: AppColors.foreground);
  }
}
