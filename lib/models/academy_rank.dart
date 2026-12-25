import 'package:flutter/material.dart';
import 'package:mindtrace/core/theme/app_colors.dart';

/// Gamification rank progression labels.
/// Note: Ranks are motivational progression labels, not scientific assessments.
enum AcademyRank {
  initiate(
    title: 'Initiate',
    minXp: 0,
    maxXp: 299,
    description: 'Stepping into the academy. Building daily awareness.',
    color: AppColors.textSecondary,
  ),
  observer(
    title: 'Observer',
    minXp: 300,
    maxXp: 799,
    description: 'Noticing subtle patterns others routinely overlook.',
    color: AppColors.electricBlue,
  ),
  analyst(
    title: 'Analyst',
    minXp: 800,
    maxXp: 1599,
    description: 'Connecting evidence clearly without jumping to conclusions.',
    color: AppColors.primaryPurple,
  ),
  strategist(
    title: 'Strategist',
    minXp: 1600,
    maxXp: 2999,
    description: 'Anticipating outcomes and communicating with calm precision.',
    color: AppColors.amberWarning,
  ),
  masterMind(
    title: 'Master Mind',
    minXp: 3000,
    maxXp: 999999,
    description: 'Consistent mastery across perception, logic, and empathy.',
    color: AppColors.emeraldSuccess,
  );

  const AcademyRank({
    required this.title,
    required this.minXp,
    required this.maxXp,
    required this.description,
    required this.color,
  });

  final String title;
  final int minXp;
  final int maxXp;
  final String description;
  final Color color;

  static AcademyRank fromXp(int totalXp) {
    final xp = totalXp < 0 ? 0 : totalXp;
    for (final rank in AcademyRank.values.reversed) {
      if (xp >= rank.minXp) {
        return rank;
      }
    }
    return AcademyRank.initiate;
  }

  AcademyRank? get nextRank {
    final idx = AcademyRank.values.indexOf(this);
    if (idx >= AcademyRank.values.length - 1) return null;
    return AcademyRank.values[idx + 1];
  }

  /// Returns level number starting at 1 based on 200 XP increments.
  static int levelFromXp(int totalXp) {
    if (totalXp <= 0) return 1;
    return (totalXp ~/ 200) + 1;
  }

  /// Progress (0.0 - 1.0) toward the next rank.
  static double progressInCurrentRank(int totalXp) {
    final rank = fromXp(totalXp);
    final next = rank.nextRank;
    if (next == null) return 1.0;
    final span = next.minXp - rank.minXp;
    if (span <= 0) return 1.0;
    return ((totalXp - rank.minXp) / span).clamp(0.0, 1.0);
  }

  static int xpToNextRank(int totalXp) {
    final next = fromXp(totalXp).nextRank;
    if (next == null) return 0;
    return (next.minXp - totalXp).clamp(0, next.minXp);
  }
}
