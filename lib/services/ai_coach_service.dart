import 'package:mindtrace/core/config/app_config.dart';
import 'package:mindtrace/models/chat_message.dart';
import 'package:mindtrace/models/mission_model.dart';
import 'package:mindtrace/models/skill_model.dart';
import 'package:mindtrace/models/user_profile.dart';
import 'package:mindtrace/services/supabase_service.dart';

class AiCoachResponse {
  const AiCoachResponse({
    required this.text,
    required this.isDemoMode,
    this.suggestedMissionId,
    this.generatedMission,
  });

  final String text;
  final bool isDemoMode;
  final String? suggestedMissionId;
  final Mission? generatedMission;
}

/// Provider abstraction for MINDTRACE MENTOR.
/// Never places private AI API keys in Flutter code. Calls a Supabase Edge
/// Function when configured; otherwise runs a structured offline demo engine.
abstract class AiCoachProvider {
  bool get isDemoMode;

  Future<AiCoachResponse> sendMessage({
    required String prompt,
    required CoachMode mode,
    required UserProfile profile,
    required List<SkillProfile> skills,
  });
}

class MindtraceAiCoachService implements AiCoachProvider {
  @override
  bool get isDemoMode => !SupabaseService.isReady;

  @override
  Future<AiCoachResponse> sendMessage({
    required String prompt,
    required CoachMode mode,
    required UserProfile profile,
    required List<SkillProfile> skills,
  }) async {
    final client = SupabaseService.client;
    if (client != null) {
      try {
        final response = await client.functions.invoke(
          AppConfig.aiEdgeFunctionName,
          body: {
            'prompt': prompt,
            'mode': mode.name,
            'userName': profile.name,
            'goals': profile.goals,
            'skills': skills
                .map((s) => {'type': s.type.name, 'xp': s.xp, 'level': s.level})
                .toList(),
          },
        );
        final data = response.data;
        if (data is Map<String, dynamic> && data['reply'] is String) {
          return AiCoachResponse(
            text: data['reply'] as String,
            isDemoMode: false,
            suggestedMissionId: data['suggestedMissionId'] as String?,
          );
        }
      } catch (_) {
        // Fall through to offline demo mode gracefully.
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 350));
    return _offlineDemoReply(
      prompt: prompt,
      mode: mode,
      profile: profile,
      skills: skills,
    );
  }

  AiCoachResponse _offlineDemoReply({
    required String prompt,
    required CoachMode mode,
    required UserProfile profile,
    required List<SkillProfile> skills,
  }) {
    final lower = prompt.toLowerCase();
    final weakest = [...skills]..sort((a, b) => a.xp.compareTo(b.xp));
    final focusSkill =
        weakest.isNotEmpty ? weakest.first.type : SkillType.observer;

    if (mode == CoachMode.missionGenerator) {
      final generated = _buildCustomMission(prompt, focusSkill);
      return AiCoachResponse(
        text:
            'I drafted a custom drill tailored to your request: "${generated.title}". '
            'It targets ${generated.category.label} (+${generated.xpReward} XP) and has '
            'been added to your Mission Deck. Tap the card below when you are ready.',
        isDemoMode: true,
        suggestedMissionId: generated.id,
        generatedMission: generated,
      );
    }

    if (lower.contains('plan') || lower.contains('daily')) {
      return AiCoachResponse(
        text:
            'Daily Plan for ${profile.name} (${profile.dailyTargetMinutes} min):\n'
            '1. Warm-up (3 min): Scan your room and list 5 details you rarely notice.\n'
            '2. Core Mission (5 min): Train ${focusSkill.label} to balance your skill profile.\n'
            '3. Reflection (3 min): Log one moment where you paused before reacting in your Journal.',
        isDemoMode: true,
        suggestedMissionId: focusSkill == SkillType.thinker ? 'm002' : 'm001',
      );
    }

    if (lower.contains('confidence') ||
        lower.contains('speak') ||
        lower.contains('communicat')) {
      return const AiCoachResponse(
        text:
            'Try the 2-second rule today: after someone finishes speaking, pause quietly for two beats before responding. '
            'It slows hurried answers, projects composure, and makes listeners lean in. '
            'Ready to test this in Mission 003 (The Difficult Conversation)?',
        isDemoMode: true,
        suggestedMissionId: 'm003',
      );
    }

    if (lower.contains('observ') || lower.contains('detail')) {
      return const AiCoachResponse(
        text:
            'Observation improves with structure, not effort alone. Enter a space and scan in layers: '
            'exits & layout first, lighting & mood second, small objects third. '
            'Mission 001 (The Missing Detail) is a crisp warm-up.',
        isDemoMode: true,
        suggestedMissionId: 'm001',
      );
    }

    if (lower.contains('reflect') || lower.contains('journal')) {
      return const AiCoachResponse(
        text:
            'Good reflection separates events from stories. Write three short lines in your Journal:\n'
            '• Fact: What actually happened?\n'
            '• Assumption: What story did I attach to it?\n'
            '• Next move: What calmer response works better next time?',
        isDemoMode: true,
      );
    }

    return AiCoachResponse(
      text:
          'You are building steady momentum, ${profile.name}. Your current growth opportunity is '
          '${focusSkill.label}. Would you like a 15-minute daily plan, a communication drill, '
          'or a custom mission generated from your topic?',
      isDemoMode: true,
      suggestedMissionId:
          focusSkill == SkillType.communicator ? 'm003' : 'm002',
    );
  }

  Mission _buildCustomMission(String prompt, SkillType focusSkill) {
    final cleaned = prompt.trim();
    final topic = cleaned.isEmpty
        ? focusSkill.label
        : (cleaned.length > 34 ? cleaned.substring(0, 34) : cleaned);
    final id = 'gen_${DateTime.now().millisecondsSinceEpoch}';

    return Mission(
      id: id,
      code: 'CUSTOM DRILL',
      title: 'Case: $topic',
      description:
          'Mentor-generated scenario focusing on ${focusSkill.label.toLowerCase()} and clear judgment.',
      category: focusSkill == SkillType.communicator
          ? MissionCategory.communication
          : focusSkill == SkillType.thinker
              ? MissionCategory.deduction
              : MissionCategory.socialIntelligence,
      difficulty: MissionDifficulty.analyst,
      estimatedMinutes: 3,
      xpReward: 130,
      interactionType: MissionInteractionType.clueDeduction,
      briefing:
          'Generated from your prompt: "$topic". Read each clue carefully before selecting the best-supported conclusion.',
      clues: [
        'Clue 1: A tense situation involving "$topic" escalated quickly because two people assumed different priorities.',
        'Clue 2: Neither person asked a clarifying question before proposing a solution.',
        'Clue 3: Both share the same underlying goal: completing the task accurately and keeping trust.',
      ],
      questions: const [
        MissionQuestion(
          prompt: 'What is the highest-leverage move in this situation?',
          options: [
            'Argue harder until the other side concedes.',
            'Pause, verify the shared goal, and ask one clarifying question before proposing next steps.',
            'Walk away without setting a follow-up.',
          ],
          correctIndex: 1,
          explanation:
              'Verifying shared intent and asking a focused question removes hidden assumptions and restores clear thinking.',
        ),
      ],
      isGenerated: true,
    );
  }
}
