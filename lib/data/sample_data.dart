import 'package:flutter/material.dart';
import 'package:mindtrace/models/achievement.dart';
import 'package:mindtrace/models/chat_message.dart';
import 'package:mindtrace/models/journal_entry.dart';
import 'package:mindtrace/models/mission_model.dart';
import 'package:mindtrace/models/skill_model.dart';

List<SkillProfile> createInitialSkills() {
  final now = DateTime.now();
  return [
    SkillProfile(
      type: SkillType.observer,
      xp: 120,
      completedExercises: 3,
      history: [
        SkillHistoryEntry(
          title: 'Baseline perception check',
          xpDelta: 60,
          timestamp: now.subtract(const Duration(days: 2)),
        ),
        SkillHistoryEntry(
          title: 'Environment detail drill',
          xpDelta: 60,
          timestamp: now.subtract(const Duration(days: 1)),
        ),
      ],
    ),
    SkillProfile(
      type: SkillType.thinker,
      xp: 90,
      completedExercises: 2,
      history: [
        SkillHistoryEntry(
          title: 'Assumption vs. fact drill',
          xpDelta: 90,
          timestamp: now.subtract(const Duration(days: 2)),
        ),
      ],
    ),
    SkillProfile(
      type: SkillType.communicator,
      xp: 60,
      completedExercises: 1,
      history: [
        SkillHistoryEntry(
          title: 'Active listening reflection',
          xpDelta: 60,
          timestamp: now.subtract(const Duration(days: 1)),
        ),
      ],
    ),
    const SkillProfile(
      type: SkillType.strategist,
      xp: 35,
      completedExercises: 1,
      history: [],
    ),
    const SkillProfile(
      type: SkillType.selfAwareness,
      xp: 35,
      completedExercises: 1,
      history: [],
    ),
  ];
}

List<JournalEntry> createInitialJournalEntries() {
  final now = DateTime.now();
  return [
    JournalEntry(
      id: 'j1',
      title: 'Noticed tension before anyone spoke',
      content:
          'During today’s stand-up, I paused for two seconds and watched posture instead of planning my reply. A teammate seemed rushed, so I asked if they wanted to review blockers after the call.',
      type: JournalEntryType.observation,
      confidenceRating: 4,
      tags: const ['observation', 'teamwork'],
      createdAt: now.subtract(const Duration(days: 1)),
    ),
    JournalEntry(
      id: 'j2',
      title: 'Weekly clarity goal',
      content:
          'Keep answers concise when asked unexpected questions. It is completely fine to pause and say "Let me verify that and follow up."',
      type: JournalEntryType.goal,
      confidenceRating: 3,
      tags: const ['confidence', 'communication'],
      createdAt: now.subtract(const Duration(hours: 6)),
    ),
  ];
}

List<Achievement> createAchievementCatalog({
  required int completedMissions,
  required int journalCount,
  required int streakDays,
  required int totalXp,
}) {
  return [
    Achievement(
      id: 'first_trace',
      title: 'First Trace',
      description: 'Complete your first academy mission.',
      icon: Icons.radar_outlined,
      unlocked: completedMissions >= 1,
    ),
    Achievement(
      id: 'sharp_eye',
      title: 'Sharp Eye',
      description: 'Complete 3 missions across any discipline.',
      icon: Icons.visibility_outlined,
      unlocked: completedMissions >= 3,
    ),
    Achievement(
      id: 'field_notes',
      title: 'Field Notes',
      description: 'Record 3 entries in your personal journal.',
      icon: Icons.edit_note_outlined,
      unlocked: journalCount >= 3,
    ),
    Achievement(
      id: 'steady_mind',
      title: 'Steady Mind',
      description: 'Reach a 4-day training streak.',
      icon: Icons.local_fire_department_outlined,
      unlocked: streakDays >= 4,
    ),
    Achievement(
      id: 'observer_rank',
      title: 'Rank: Observer',
      description: 'Accumulate 300 total XP.',
      icon: Icons.military_tech_outlined,
      unlocked: totalXp >= 300,
    ),
  ];
}

List<MissionCompletionRecord> createInitialMissionHistory() {
  return [
    MissionCompletionRecord(
      missionId: 'm001',
      title: 'Baseline Room Scan',
      category: 'Observation',
      scorePercent: 100,
      xpEarned: 60,
      completedAt: DateTime.now().subtract(const Duration(days: 2)),
      userNote: 'Focused on left-to-right scanning.',
    ),
  ];
}

List<ChatMessage> createInitialChatMessages() {
  return [
    ChatMessage(
      id: 'mentor_welcome',
      text:
          'Welcome to MINDTRACE. I am your academy mentor. Notice small details, slow your conclusions, and practice speaking with calm clarity. Ask me for a daily plan, a reflection check, or switch to Mission Generator for a custom drill.',
      isUser: false,
      mode: CoachMode.personalCoach,
      timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
      suggestedMissionId: 'm001',
    ),
  ];
}
