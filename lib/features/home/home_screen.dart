import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mindtrace/core/theme/app_colors.dart';
import 'package:mindtrace/core/widgets/academy_card.dart';
import 'package:mindtrace/core/widgets/academy_emblem.dart';
import 'package:mindtrace/core/widgets/section_header.dart';
import 'package:mindtrace/core/widgets/xp_progress_bar.dart';
import 'package:mindtrace/models/academy_rank.dart';
import 'package:mindtrace/providers/academy_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(academyProvider);
    final profile = state.profile;
    final rank = AcademyRank.fromXp(profile.totalXp);
    final level = AcademyRank.levelFromXp(profile.totalXp);
    final rankProgress = AcademyRank.progressInCurrentRank(profile.totalXp);
    final xpRemaining = AcademyRank.xpToNextRank(profile.totalXp);

    final dailyMission =
        state.missions.isNotEmpty ? state.missions.first : null;
    final unlockedAchievements =
        state.achievements.where((a) => a.unlocked).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const AcademyEmblem(size: 28),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting()}, ${profile.name}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  'MINDTRACE ACADEMY',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.electricBlue,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Profile & Settings',
            onPressed: () => context.push('/profile'),
            icon: const CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.surfaceElevated,
              child: Icon(
                Icons.person_outline,
                size: 18,
                color: AppColors.electricBlue,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Rank, level, XP & streak hero card
          AcademyCard(
            gradient: AppColors.heroGradient,
            borderColor: AppColors.borderBlue,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: rank.color.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: rank.color.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            size: 14,
                            color: rank.color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            rank.title.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: rank.color,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.local_fire_department,
                      size: 18,
                      color: AppColors.amberWarning,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${profile.streakDays}d streak',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.amberWarning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'Level $level',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${profile.totalXp} XP total',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                XpProgressBar(progress: rankProgress, height: 9),
                const SizedBox(height: 8),
                Text(
                  rank.nextRank == null
                      ? 'Top academy rank achieved.'
                      : '$xpRemaining XP to ${rank.nextRank!.title}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Daily mission spotlight
          if (dailyMission != null) ...[
            SectionHeader(
              title: 'Daily Mission',
              actionLabel: 'All missions',
              onAction: () => onNavigateTab(1),
            ),
            const SizedBox(height: 10),
            AcademyCard(
              onTap: () => context.push('/mission/${dailyMission.id}'),
              borderColor: AppColors.primaryPurple.withValues(alpha: 0.45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPurple.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          dailyMission.code,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.electricBlue,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${dailyMission.estimatedMinutes} min • +${dailyMission.xpReward} XP',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    dailyMission.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dailyMission.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          context.push('/mission/${dailyMission.id}'),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Continue Training'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // AI Mentor message card
          SectionHeader(
            title: 'MINDTRACE Mentor',
            actionLabel: 'Open Coach',
            onAction: () => onNavigateTab(2),
          ),
          const SizedBox(height: 10),
          AcademyCard(
            onTap: () => onNavigateTab(2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.electricBlue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: AppColors.electricBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notice before concluding',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Today’s habit: wait two full seconds before responding in a tense discussion. Clarity beats speed.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Five skill indicators
          SectionHeader(
            title: 'Core Skill Indicators',
            actionLabel: 'View Skills',
            onAction: () => onNavigateTab(3),
          ),
          const SizedBox(height: 10),
          AcademyCard(
            child: Column(
              children: state.skills.map((skill) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Icon(skill.type.icon, size: 18, color: skill.type.color),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 106,
                        child: Text(
                          skill.type.label,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: XpProgressBar(
                          progress: skill.levelProgress,
                          height: 7,
                          color: skill.type.color,
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 34,
                        child: Text(
                          'Lv.${skill.level}',
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),

          // Recent Achievements
          const SectionHeader(title: 'Recent Achievements'),
          const SizedBox(height: 10),
          if (unlockedAchievements.isEmpty)
            const AcademyCard(
              child: Text(
                'Complete your first mission to unlock your academy badge.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: unlockedAchievements.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = unlockedAchievements[index];
                  return SizedBox(
                    width: 168,
                    child: AcademyCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            item.icon,
                            size: 22,
                            color: AppColors.electricBlue,
                          ),
                          const Spacer(),
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.description,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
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
