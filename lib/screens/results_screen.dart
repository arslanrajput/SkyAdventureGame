import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:sky_advanture_game/data/game_data.dart';
import 'package:sky_advanture_game/models/app_models.dart';
import 'package:sky_advanture_game/providers/game_provider.dart';
import 'package:sky_advanture_game/theme/app_colors.dart';
import 'package:sky_advanture_game/theme/app_theme.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    required this.run,
    required this.onReplay,
    required this.onLevels,
    required this.onNext,
  });

  final RunSummary run;
  final VoidCallback onReplay;
  final VoidCallback onLevels;
  final ValueChanged<int> onNext;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  int _shownStars = 0;
  Timer? _starTimer;

  @override
  void initState() {
    super.initState();
    if (widget.run.lives > 0) {
      var i = 0;
      _starTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
        i += 1;
        setState(() => _shownStars = i);
        if (i >= widget.run.stars) timer.cancel();
      });
    }
  }

  @override
  void dispose() {
    _starTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<GameProvider>().progress;
    final cleared = widget.run.lives > 0;
    final nextLevel = levels
        .where((l) => l.id == widget.run.levelId + 1)
        .firstOrNull;
    final unlockedBadges = badges.where((b) => b.unlocked(progress)).length;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                cleared ? 'Trail Cleared!' : 'You Fell!',
                style: AppTheme.heading(
                  context,
                  GoogleFonts.baloo2(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                cleared
                    ? widget.run.perfect
                        ? 'Flawless run — not a single fall!'
                        : 'Great climbing, explorer!'
                    : "Don't worry, try the trail again!",
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.run.maxStars, (i) {
                  final filled = i < _shownStars;
                  return AnimatedScale(
                    scale: filled ? 1.1 : 1,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      Icons.star_rounded,
                      size: 36,
                      color: filled
                          ? AppColors.star
                          : AppColors.mutedForeground.withValues(alpha: 0.3),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Text(
                      'SCORE',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.mutedForeground,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      _formatPoints(widget.run.points),
                      style: AppTheme.heading(
                        context,
                        GoogleFonts.baloo2(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${widget.run.stars} stars',
                          style: _statStyle(),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          '${widget.run.timeLeft}s left',
                          style: _statStyle(),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          '${widget.run.lives} lives',
                          style: _statStyle(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (unlockedBadges > 0) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.star.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.emoji_events_rounded, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '$unlockedBadges badge${unlockedBadges > 1 ? 's' : ''} earned so far!',
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              if (cleared && nextLevel != null)
                FilledButton.icon(
                  onPressed: () => widget.onNext(nextLevel.id),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: Text(
                    'Next Trail',
                    style: AppTheme.heading(
                      context,
                      GoogleFonts.baloo2(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              if (cleared && nextLevel != null) const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onReplay,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        backgroundColor: AppColors.secondary,
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(
                        'Replay',
                        style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onLevels,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        backgroundColor: AppColors.secondary,
                      ),
                      icon: const Icon(Icons.map_rounded, size: 18),
                      label: Text(
                        'Levels',
                        style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _statStyle() => GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColors.mutedForeground,
      );

  String _formatPoints(int points) {
    final s = points.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buffer.write(',');
      buffer.write(s[i]);
    }
    return buffer.toString();
  }
}
