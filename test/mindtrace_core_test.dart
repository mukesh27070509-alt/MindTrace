import 'package:flutter_test/flutter_test.dart';
import 'package:mindtrace/data/sample_missions.dart';
import 'package:mindtrace/models/academy_rank.dart';
import 'package:mindtrace/models/journal_entry.dart';
import 'package:mindtrace/models/mission_model.dart';
import 'package:mindtrace/models/skill_model.dart';
import 'package:mindtrace/models/user_profile.dart';
import 'package:mindtrace/services/ai_coach_service.dart';
import 'package:mindtrace/models/chat_message.dart';

void main() {
  group('AcademyRank progression', () {
    test('maps XP thresholds accurately to ranks', () {
      expect(AcademyRank.fromXp(0), AcademyRank.initiate);
      expect(AcademyRank.fromXp(299), AcademyRank.initiate);
      expect(AcademyRank.fromXp(300), AcademyRank.observer);
      expect(AcademyRank.fromXp(800), AcademyRank.analyst);
      expect(AcademyRank.fromXp(1600), AcademyRank.strategist);
      expect(AcademyRank.fromXp(3200), AcademyRank.masterMind);
    });

    test('computes level and XP remaining safely', () {
      expect(AcademyRank.levelFromXp(0), 1);
      expect(AcademyRank.levelFromXp(200), 2);
      expect(AcademyRank.levelFromXp(450), 3);
      expect(AcademyRank.xpToNextRank(250), 50);
      expect(AcademyRank.xpToNextRank(3500), 0);
    });

    test('handles negative XP gracefully', () {
      expect(AcademyRank.fromXp(-50), AcademyRank.initiate);
      expect(AcademyRank.levelFromXp(-10), 1);
    });
  });

  group('Mission catalog integrity', () {
    test('contains at least 10 playable missions with unique IDs', () {
      expect(kSampleMissions.length, greaterThanOrEqualTo(10));
      final ids = kSampleMissions.map((m) => m.id).toSet();
      expect(ids.length, kSampleMissions.length);
    });

    test('includes at least 3 distinct interaction types', () {
      final types = kSampleMissions.map((m) => m.interactionType).toSet();
      expect(types.length, greaterThanOrEqualTo(3));
    });

    test('every mission has valid questions or sequence items', () {
      for (final mission in kSampleMissions) {
        if (mission.interactionType == MissionInteractionType.sequenceMemory) {
          expect(mission.sequenceItems.length, greaterThanOrEqualTo(3));
        } else {
          expect(mission.questions, isNotEmpty);
          for (final q in mission.questions) {
            expect(q.options.length, greaterThanOrEqualTo(2));
            expect(q.correctIndex, inInclusiveRange(0, q.options.length - 1));
          }
        }
      }
    });
  });

  group('Serialization round-trips', () {
    test('UserProfile round-trips through JSON', () {
      final profile = UserProfile(
        name: 'Elena',
        goals: const ['Observe deeper'],
        interests: const ['Deduction'],
        dailyTargetMinutes: 20,
        totalXp: 420,
        streakDays: 5,
        onboardingCompleted: true,
        lastActiveDate: DateTime(2026, 12, 25),
      );
      final restored = UserProfile.fromJson(profile.toJson());
      expect(restored.name, 'Elena');
      expect(restored.totalXp, 420);
      expect(restored.onboardingCompleted, isTrue);
    });

    test('JournalEntry round-trips through JSON', () {
      final entry = JournalEntry(
        id: 'j-test',
        title: 'Observation note',
        content: 'Paused two seconds before replying.',
        type: JournalEntryType.observation,
        createdAt: DateTime(2026, 12, 25),
        confidenceRating: 4,
      );
      final restored = JournalEntry.fromJson(entry.toJson());
      expect(restored.title, entry.title);
      expect(restored.type, JournalEntryType.observation);
      expect(restored.confidenceRating, 4);
    });
  });

  group('AI Coach offline demo mode', () {
    test('generates a custom mission in missionGenerator mode', () async {
      final coach = MindtraceAiCoachService();
      expect(coach.isDemoMode, isTrue);
      final response = await coach.sendMessage(
        prompt: 'Stay composed under pressure',
        mode: CoachMode.missionGenerator,
        profile: UserProfile.initial(),
        skills: const [
          SkillProfile(
            type: SkillType.communicator,
            xp: 40,
            completedExercises: 1,
            history: [],
          ),
        ],
      );
      expect(response.isDemoMode, isTrue);
      expect(response.generatedMission, isNotNull);
      expect(response.generatedMission!.isGenerated, isTrue);
    });
  });
}
