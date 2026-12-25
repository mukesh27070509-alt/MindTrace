import 'package:flutter/material.dart';
import 'package:mindtrace/models/skill_model.dart';

enum MissionCategory {
  observation('Observation', Icons.visibility_outlined, SkillType.observer),
  deduction('Deduction', Icons.psychology_outlined, SkillType.thinker),
  memory('Memory', Icons.memory_outlined, SkillType.observer),
  socialIntelligence(
    'Social Intelligence',
    Icons.groups_outlined,
    SkillType.strategist,
  ),
  communication(
    'Communication',
    Icons.forum_outlined,
    SkillType.communicator,
  ),
  confidence(
    'Confidence',
    Icons.bolt_outlined,
    SkillType.selfAwareness,
  );

  const MissionCategory(this.label, this.icon, this.primarySkill);

  final String label;
  final IconData icon;
  final SkillType primarySkill;
}

enum MissionDifficulty {
  rookie('Rookie'),
  analyst('Analyst'),
  advanced('Advanced');

  const MissionDifficulty(this.label);
  final String label;
}

/// Distinct interactive challenge engines supported by the mission player.
enum MissionInteractionType {
  /// Briefly display a custom illustrated scene, hide it, then test recall.
  sceneRecall,

  /// Present case clues and ask the user to deduce the best-supported conclusion.
  clueDeduction,

  /// Present a realistic dialogue scenario with selectable AND written responses.
  conversationBuilder,

  /// Present a short sequence or pattern to memorize and reconstruct in order.
  sequenceMemory,
}

class MissionQuestion {
  const MissionQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class Mission {
  const Mission({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.xpReward,
    required this.interactionType,
    required this.briefing,
    this.sceneKey,
    this.previewSeconds = 8,
    this.clues = const [],
    this.questions = const [],
    this.sequenceItems = const [],
    this.conversationContext,
    this.feedbackRubric = const [],
    this.isGenerated = false,
  });

  final String id;
  final String code;
  final String title;
  final String description;
  final MissionCategory category;
  final MissionDifficulty difficulty;
  final int estimatedMinutes;
  final int xpReward;
  final MissionInteractionType interactionType;
  final String briefing;

  /// Identifier for the `CustomPainter` scene used in `sceneRecall`.
  final String? sceneKey;
  final int previewSeconds;

  /// Evidence cards for `clueDeduction`.
  final List<String> clues;

  /// Questions for `sceneRecall`, `clueDeduction`, and `conversationBuilder`.
  final List<MissionQuestion> questions;

  /// Ordered items for `sequenceMemory`.
  final List<String> sequenceItems;

  /// Scenario setup for `conversationBuilder`.
  final String? conversationContext;

  /// Positive communication keywords used for constructive feedback.
  final List<String> feedbackRubric;

  final bool isGenerated;
}

class MissionCompletionRecord {
  const MissionCompletionRecord({
    required this.missionId,
    required this.title,
    required this.category,
    required this.scorePercent,
    required this.xpEarned,
    required this.completedAt,
    this.userNote,
  });

  final String missionId;
  final String title;
  final String category;
  final int scorePercent;
  final int xpEarned;
  final DateTime completedAt;
  final String? userNote;

  Map<String, dynamic> toJson() => {
        'missionId': missionId,
        'title': title,
        'category': category,
        'scorePercent': scorePercent,
        'xpEarned': xpEarned,
        'completedAt': completedAt.toIso8601String(),
        'userNote': userNote,
      };

  factory MissionCompletionRecord.fromJson(Map<String, dynamic> json) {
    return MissionCompletionRecord(
      missionId: json['missionId'] as String? ?? '',
      title: json['title'] as String? ?? 'Mission',
      category: json['category'] as String? ?? 'Observation',
      scorePercent: (json['scorePercent'] as num?)?.toInt() ?? 0,
      xpEarned: (json['xpEarned'] as num?)?.toInt() ?? 0,
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
      userNote: json['userNote'] as String?,
    );
  }
}
