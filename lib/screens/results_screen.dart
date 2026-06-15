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
    required this.badgesBeforeRun,
    required this.onReplay,
    required this.onLevels,
    required this.onNext,
  });

  final RunSummary run;
  final Set<String> badgesBeforeRun;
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
    final newBadges = badges
        .where(
          (badge) =>
              badge.unlocked(progress) &&
              !widget.badgesBeforeRun.contains(badge.id),
        )
        .toList();
    final unlockedBadges = badges.where((b) => b.unlocked(progress)).length;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(48),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                cleared ? 'Trail Cleared!' : 'You Fell!',
                textAlign: TextAlign.center,
                style: AppTheme.heading(
                  context,
                  GoogleFonts.baloo2(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: AppColors.foreground,
                    height: 1.1,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                cleared
                    ? widget.run.perfect
                        ? 'Flawless run — not a single fall!'
                        : 'Great climbing, explorer!'
                    : "Don't worry, try the trail again!",
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.run.maxStars, (i) {
                  final filled = i < _shownStars;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: AnimatedScale(
                      scale: filled ? 1.08 : 1,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        filled
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 40,
                        color: filled
                            ? AppColors.star
                            : AppColors.mutedForeground
                                .withValues(alpha: 0.35),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                decoration: BoxDecoration(
                  color: AppColors.resultsScoreBg,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Text(
                      'SCORE',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.foreground,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatPoints(widget.run.points),
                      style: AppTheme.heading(
                        context,
                        GoogleFonts.baloo2(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          color: AppColors.scoreValue,
                          height: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${widget.run.stars} stars', style: _statStyle()),
                        _statDot(),
                        Text('${widget.run.timeLeft}s left', style: _statStyle()),
                        _statDot(),
                        Text('${widget.run.lives} lives', style: _statStyle()),
                      ],
                    ),
                  ],
                ),
              ),
              if (newBadges.isNotEmpty) ...[
                const SizedBox(height: 20),
                _BadgeBar(
                  text:
                      'New badge${newBadges.length > 1 ? 's' : ''} unlocked!',
                  subtitle: newBadges.map((b) => b.name).join(', '),
                ),
              ] else if (unlockedBadges > 0) ...[
                const SizedBox(height: 20),
                _BadgeBar(
                  text:
                      '$unlockedBadges badge${unlockedBadges > 1 ? 's' : ''} earned so far!',
                ),
              ],
              const SizedBox(height: 24),
              if (cleared && nextLevel != null) ...[
                _PrimaryButton(
                  label: 'Next Trail',
                  onPressed: () => widget.onNext(nextLevel.id),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: _SecondaryButton(
                      icon: Icons.refresh_rounded,
                      label: 'Replay',
                      onPressed: widget.onReplay,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SecondaryButton(
                      icon: Icons.map_rounded,
                      label: 'Levels',
                      onPressed: widget.onLevels,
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

  Widget _statDot() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          '·',
          style: GoogleFonts.nunito(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.mutedForeground,
          ),
        ),
      );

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

class _BadgeBar extends StatelessWidget {
  const _BadgeBar({required this.text, this.subtitle});

  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.resultsBadgeBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.emoji_events_rounded,
                size: 18,
                color: AppColors.accentForeground,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: AppColors.foreground,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: AppColors.mutedForeground,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.scoreValue,
      borderRadius: BorderRadius.circular(999),
      elevation: 0,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: double.infinity,
          height: 52,
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTheme.heading(
                  context,
                  GoogleFonts.baloo2(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryForeground,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primaryForeground,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.resultsScoreBg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: AppColors.scoreValue),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: AppColors.scoreValue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
