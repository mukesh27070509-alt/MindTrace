import 'package:flutter/material.dart';
import 'package:mindtrace/core/theme/app_colors.dart';

enum SkillType {
  observer(
    label: 'Observer',
    subtitle: 'Notice fine details, cues, and environment shifts',
    icon: Icons.visibility_outlined,
    color: AppColors.electricBlue,
    recommendedActivity: 'Run a 60-second room scan mission',
  ),
  thinker(
    label: 'Thinker',
    subtitle: 'Separate evidence from assumptions with clear logic',
    icon: Icons.psychology_outlined,
    color: AppColors.primaryPurple,
    recommendedActivity: 'Solve a contradictory clues case file',
  ),
  communicator(
    label: 'Communicator',
    subtitle: 'Listen actively and phrase responses with clarity',
    icon: Icons.forum_outlined,
    color: AppColors.emeraldSuccess,
    recommendedActivity: 'Practice a difficult conversation scenario',
  ),
  strategist(
    label: 'Strategist',
    subtitle: 'Plan ahead, read incentives, and stay composed',
    icon: Icons.explore_outlined,
    color: AppColors.amberWarning,
    recommendedActivity: 'Complete a social dynamics decision drill',
  ),
  selfAwareness(
    label: 'Self-Awareness',
    subtitle: 'Track triggers, habits, and personal growth goals',
    icon: Icons.self_improvement_outlined,
    color: Color(0xFFE879F9),
    recommendedActivity: 'Write a 3-line daily reflection in your journal',
  );

  const SkillType({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.recommendedActivity,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String recommendedActivity;

  static SkillType fromKey(String key) {
    return SkillType.values.firstWhere(
      (s) => s.name == key,
      orElse: () => SkillType.observer,
    );
  }
}

class SkillHistoryEntry {
  const SkillHistoryEntry({
    required this.title,
    required this.xpDelta,
    required this.timestamp,
  });

  final String title;
  final int xpDelta;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
        'title': title,
        'xpDelta': xpDelta,
        'timestamp': timestamp.toIso8601String(),
      };

  factory SkillHistoryEntry.fromJson(Map<String, dynamic> json) {
    return SkillHistoryEntry(
      title: json['title'] as String? ?? 'Training session',
      xpDelta: (json['xpDelta'] as num?)?.toInt() ?? 0,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class SkillProfile {
  const SkillProfile({
    required this.type,
    required this.xp,
    required this.completedExercises,
    required this.history,
  });

  final SkillType type;
  final int xp;
  final int completedExercises;
  final List<SkillHistoryEntry> history;

  static const int xpPerLevel = 150;

  int get level => (xp ~/ xpPerLevel) + 1;
  int get xpInLevel => xp % xpPerLevel;
  double get levelProgress => (xpInLevel / xpPerLevel).clamp(0.0, 1.0);

  SkillProfile copyWith({
    int? xp,
    int? completedExercises,
    List<SkillHistoryEntry>? history,
  }) {
    return SkillProfile(
      type: type,
      xp: xp ?? this.xp,
      completedExercises: completedExercises ?? this.completedExercises,
      history: history ?? this.history,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'xp': xp,
        'completedExercises': completedExercises,
        'history': history.map((e) => e.toJson()).toList(),
      };

  factory SkillProfile.fromJson(Map<String, dynamic> json) {
    final rawHistory = (json['history'] as List<dynamic>?) ?? const [];
    return SkillProfile(
      type: SkillType.fromKey(json['type'] as String? ?? 'observer'),
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      completedExercises: (json['completedExercises'] as num?)?.toInt() ?? 0,
      history: rawHistory
          .whereType<Map<String, dynamic>>()
          .map(SkillHistoryEntry.fromJson)
          .toList(),
    );
  }
}
