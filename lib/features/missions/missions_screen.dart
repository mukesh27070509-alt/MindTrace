import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mindtrace/core/theme/app_colors.dart';
import 'package:mindtrace/core/widgets/academy_card.dart';
import 'package:mindtrace/models/mission_model.dart';
import 'package:mindtrace/providers/academy_providers.dart';

class MissionsScreen extends ConsumerStatefulWidget {
  const MissionsScreen({super.key});

  @override
  ConsumerState<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends ConsumerState<MissionsScreen> {
  MissionCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(academyProvider);
    final completedIds = state.missionHistory.map((h) => h.missionId).toSet();

    final filtered = _selectedCategory == null
        ? state.missions
        : state.missions
            .where((m) => m.category == _selectedCategory)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Missions'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${completedIds.length}/${state.missions.length} done',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.electricBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = null),
                  ),
                ),
                ...MissionCategory.values.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat.label),
                      selected: _selectedCategory == cat,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'No missions in this category yet.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final mission = filtered[index];
                      final isDone = completedIds.contains(mission.id);
                      return _MissionListCard(
                        mission: mission,
                        isCompleted: isDone,
                        onTap: () => context.push('/mission/${mission.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MissionListCard extends StatelessWidget {
  const _MissionListCard({
    required this.mission,
    required this.isCompleted,
    required this.onTap,
  });

  final Mission mission;
  final bool isCompleted;
  final VoidCallback onTap;

  Color _difficultyColor(MissionDifficulty difficulty) {
    switch (difficulty) {
      case MissionDifficulty.rookie:
        return AppColors.emeraldSuccess;
      case MissionDifficulty.analyst:
        return AppColors.electricBlue;
      case MissionDifficulty.advanced:
        return AppColors.amberWarning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final diffColor = _difficultyColor(mission.difficulty);
    return AcademyCard(
      onTap: onTap,
      borderColor: mission.isGenerated
          ? AppColors.electricBlue.withValues(alpha: 0.5)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                mission.category.icon,
                size: 16,
                color: AppColors.electricBlue,
              ),
              const SizedBox(width: 6),
              Text(
                '${mission.code} • ${mission.category.label}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.electricBlue,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              if (isCompleted)
                const Icon(
                  Icons.check_circle,
                  size: 18,
                  color: AppColors.emeraldSuccess,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            mission.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            mission.description,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MetaBadge(
                label: mission.difficulty.label,
                color: diffColor,
              ),
              const SizedBox(width: 8),
              _MetaBadge(
                label: '${mission.estimatedMinutes} min',
                color: AppColors.textSecondary,
              ),
              const Spacer(),
              Text(
                '+${mission.xpReward} XP',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryPurple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
