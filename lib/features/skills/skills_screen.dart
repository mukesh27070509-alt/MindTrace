import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mindtrace/core/theme/app_colors.dart';
import 'package:mindtrace/core/widgets/academy_card.dart';
import 'package:mindtrace/core/widgets/xp_progress_bar.dart';
import 'package:mindtrace/models/academy_rank.dart';
import 'package:mindtrace/providers/academy_providers.dart';

class SkillsScreen extends ConsumerWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(academyProvider);
    final totalXp = state.profile.totalXp;
    final currentRank = AcademyRank.fromXp(totalXp);
    final dateFmt = DateFormat('MMM d');

    return Scaffold(
      appBar: AppBar(title: const Text('Skills & Progression')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          AcademyCard(
            gradient: AppColors.heroGradient,
            borderColor: AppColors.borderBlue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Rank: ${currentRank.title}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: currentRank.color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  currentRank.description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: AcademyRank.values.map((r) {
                    final active = r == currentRank;
                    final reached = totalXp >= r.minXp;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? r.color.withValues(alpha: 0.25)
                            : AppColors.surfaceDark,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: reached ? r.color : AppColors.borderSubtle,
                        ),
                      ),
                      child: Text(
                        r.title,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                          color: reached ? r.color : AppColors.textMuted,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Note: Ranks are gamification milestones, not scientific assessments of intelligence.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...state.skills.map((skill) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: AcademyCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: skill.type.color.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            skill.type.icon,
                            color: skill.type.color,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                skill.type.label,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Level ${skill.level} • ${skill.xp} XP • ${skill.completedExercises} exercises',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    XpProgressBar(
                      progress: skill.levelProgress,
                      color: skill.type.color,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Next activity: ${skill.type.recommendedActivity}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.electricBlue,
                      ),
                    ),
                    if (skill.history.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      ...skill.history.take(2).map(
                            (h) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${h.title} (${dateFmt.format(h.timestamp)})',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    '+${h.xpDelta} XP',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: skill.type.color,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
