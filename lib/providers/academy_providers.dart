import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:mindtrace/data/sample_data.dart';
import 'package:mindtrace/data/sample_missions.dart';
import 'package:mindtrace/models/achievement.dart';
import 'package:mindtrace/models/chat_message.dart';
import 'package:mindtrace/models/journal_entry.dart';
import 'package:mindtrace/models/mission_model.dart';
import 'package:mindtrace/models/skill_model.dart';
import 'package:mindtrace/models/user_profile.dart';
import 'package:mindtrace/services/ai_coach_service.dart';
import 'package:mindtrace/services/local_storage_service.dart';

const _uuid = Uuid();

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main()');
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService(ref.watch(sharedPreferencesProvider));
});

final aiCoachServiceProvider = Provider<AiCoachProvider>((ref) {
  return MindtraceAiCoachService();
});

class AcademyState {
  const AcademyState({
    required this.profile,
    required this.skills,
    required this.missions,
    required this.missionHistory,
    required this.journalEntries,
    required this.chatMessages,
    this.isCoachThinking = false,
  });

  final UserProfile profile;
  final List<SkillProfile> skills;
  final List<Mission> missions;
  final List<MissionCompletionRecord> missionHistory;
  final List<JournalEntry> journalEntries;
  final List<ChatMessage> chatMessages;
  final bool isCoachThinking;

  List<Achievement> get achievements => createAchievementCatalog(
        completedMissions: missionHistory.length,
        journalCount: journalEntries.length,
        streakDays: profile.streakDays,
        totalXp: profile.totalXp,
      );

  AcademyState copyWith({
    UserProfile? profile,
    List<SkillProfile>? skills,
    List<Mission>? missions,
    List<MissionCompletionRecord>? missionHistory,
    List<JournalEntry>? journalEntries,
    List<ChatMessage>? chatMessages,
    bool? isCoachThinking,
  }) {
    return AcademyState(
      profile: profile ?? this.profile,
      skills: skills ?? this.skills,
      missions: missions ?? this.missions,
      missionHistory: missionHistory ?? this.missionHistory,
      journalEntries: journalEntries ?? this.journalEntries,
      chatMessages: chatMessages ?? this.chatMessages,
      isCoachThinking: isCoachThinking ?? this.isCoachThinking,
    );
  }
}

class AcademyNotifier extends StateNotifier<AcademyState> {
  AcademyNotifier(this._storage, this._aiService)
      : super(
          AcademyState(
            profile: _storage.loadProfile() ?? UserProfile.initial(),
            skills: _storage.loadSkills() ?? createInitialSkills(),
            missions: List<Mission>.from(kSampleMissions),
            missionHistory:
                _storage.loadMissionHistory() ?? createInitialMissionHistory(),
            journalEntries:
                _storage.loadJournalEntries() ?? createInitialJournalEntries(),
            chatMessages:
                _storage.loadChatMessages() ?? createInitialChatMessages(),
          ),
        );

  final LocalStorageService _storage;
  final AiCoachProvider _aiService;

  Future<void> completeOnboarding({
    required String name,
    required List<String> goals,
    required List<String> interests,
    required int dailyTargetMinutes,
  }) async {
    final trimmed = name.trim();
    final updated = state.profile.copyWith(
      name: trimmed.isEmpty ? 'Agent' : trimmed,
      goals: goals.isEmpty ? state.profile.goals : goals,
      interests: interests.isEmpty ? state.profile.interests : interests,
      dailyTargetMinutes: dailyTargetMinutes,
      onboardingCompleted: true,
      lastActiveDate: DateTime.now(),
    );
    state = state.copyWith(profile: updated);
    await _storage.saveProfile(updated);
  }

  Future<void> updateProfile({
    required String name,
    required int dailyTargetMinutes,
  }) async {
    final updated = state.profile.copyWith(
      name: name.trim().isEmpty ? state.profile.name : name.trim(),
      dailyTargetMinutes: dailyTargetMinutes,
    );
    state = state.copyWith(profile: updated);
    await _storage.saveProfile(updated);
  }

  Future<void> completeMission({
    required Mission mission,
    required int scorePercent,
    String? userNote,
  }) async {
    final clampedScore = scorePercent.clamp(0, 100);
    final earnedXp = ((mission.xpReward * clampedScore) / 100)
        .round()
        .clamp(30, mission.xpReward);

    final updatedProfile = state.profile.copyWith(
      totalXp: state.profile.totalXp + earnedXp,
      lastActiveDate: DateTime.now(),
    );

    final targetSkill = mission.category.primarySkill;
    final updatedSkills = state.skills.map((skill) {
      if (skill.type != targetSkill) return skill;
      final newHistory = [
        SkillHistoryEntry(
          title: mission.title,
          xpDelta: earnedXp,
          timestamp: DateTime.now(),
        ),
        ...skill.history,
      ].take(12).toList();
      return skill.copyWith(
        xp: skill.xp + earnedXp,
        completedExercises: skill.completedExercises + 1,
        history: newHistory,
      );
    }).toList();

    final record = MissionCompletionRecord(
      missionId: mission.id,
      title: mission.title,
      category: mission.category.label,
      scorePercent: clampedScore,
      xpEarned: earnedXp,
      completedAt: DateTime.now(),
      userNote: userNote,
    );
    final updatedHistory = [record, ...state.missionHistory];

    state = state.copyWith(
      profile: updatedProfile,
      skills: updatedSkills,
      missionHistory: updatedHistory,
    );

    await _storage.saveProfile(updatedProfile);
    await _storage.saveSkills(updatedSkills);
    await _storage.saveMissionHistory(updatedHistory);
  }

  Future<void> addJournalEntry({
    required String title,
    required String content,
    required JournalEntryType type,
    required int confidenceRating,
    List<String> tags = const [],
  }) async {
    final entry = JournalEntry(
      id: _uuid.v4(),
      title: title.trim(),
      content: content.trim(),
      type: type,
      confidenceRating: confidenceRating.clamp(1, 5),
      tags: tags,
      createdAt: DateTime.now(),
    );
    final updatedEntries = [entry, ...state.journalEntries];

    // Small XP reward for consistent self-awareness practice
    final updatedProfile = state.profile.copyWith(
      totalXp: state.profile.totalXp + 15,
      lastActiveDate: DateTime.now(),
    );
    final updatedSkills = state.skills.map((skill) {
      if (skill.type != SkillType.selfAwareness) return skill;
      return skill.copyWith(
        xp: skill.xp + 15,
        completedExercises: skill.completedExercises + 1,
        history: [
          SkillHistoryEntry(
            title: 'Journal: ${entry.title}',
            xpDelta: 15,
            timestamp: DateTime.now(),
          ),
          ...skill.history,
        ].take(12).toList(),
      );
    }).toList();

    state = state.copyWith(
      journalEntries: updatedEntries,
      profile: updatedProfile,
      skills: updatedSkills,
    );
    await _storage.saveJournalEntries(updatedEntries);
    await _storage.saveProfile(updatedProfile);
    await _storage.saveSkills(updatedSkills);
  }

  Future<void> deleteJournalEntry(String id) async {
    final updated = state.journalEntries.where((e) => e.id != id).toList();
    state = state.copyWith(journalEntries: updated);
    await _storage.saveJournalEntries(updated);
  }

  Future<void> sendCoachMessage({
    required String prompt,
    required CoachMode mode,
  }) async {
    final text = prompt.trim();
    if (text.isEmpty || state.isCoachThinking) return;

    final userMsg = ChatMessage(
      id: _uuid.v4(),
      text: text,
      isUser: true,
      mode: mode,
      timestamp: DateTime.now(),
    );
    final withUser = [...state.chatMessages, userMsg];
    state = state.copyWith(chatMessages: withUser, isCoachThinking: true);
    await _storage.saveChatMessages(withUser);

    final reply = await _aiService.sendMessage(
      prompt: text,
      mode: mode,
      profile: state.profile,
      skills: state.skills,
    );

    final updatedMissions = reply.generatedMission != null
        ? [reply.generatedMission!, ...state.missions]
        : state.missions;

    final botMsg = ChatMessage(
      id: _uuid.v4(),
      text: reply.text,
      isUser: false,
      mode: mode,
      timestamp: DateTime.now(),
      suggestedMissionId: reply.suggestedMissionId,
    );

    final withBot = [...state.chatMessages, botMsg];
    state = state.copyWith(
      chatMessages: withBot,
      missions: updatedMissions,
      isCoachThinking: false,
    );
    await _storage.saveChatMessages(withBot);
  }

  Future<void> resetAllProgress() async {
    await _storage.clearAll();
    state = AcademyState(
      profile: UserProfile.initial(),
      skills: createInitialSkills(),
      missions: List<Mission>.from(kSampleMissions),
      missionHistory: createInitialMissionHistory(),
      journalEntries: createInitialJournalEntries(),
      chatMessages: createInitialChatMessages(),
    );
  }

  Mission? findMissionById(String id) {
    for (final mission in state.missions) {
      if (mission.id == id) return mission;
    }
    return null;
  }
}

final academyProvider =
    StateNotifierProvider<AcademyNotifier, AcademyState>((ref) {
  return AcademyNotifier(
    ref.watch(localStorageServiceProvider),
    ref.watch(aiCoachServiceProvider),
  );
});
