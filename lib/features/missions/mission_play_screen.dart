import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mindtrace/core/theme/app_colors.dart';
import 'package:mindtrace/core/widgets/academy_card.dart';
import 'package:mindtrace/features/missions/widgets/room_scene_painter.dart';
import 'package:mindtrace/models/mission_model.dart';
import 'package:mindtrace/providers/academy_providers.dart';

enum _MissionStage { briefing, preview, active, result }

class MissionPlayScreen extends ConsumerStatefulWidget {
  const MissionPlayScreen({super.key, required this.missionId});

  final String missionId;

  @override
  ConsumerState<MissionPlayScreen> createState() => _MissionPlayScreenState();
}

class _MissionPlayScreenState extends ConsumerState<MissionPlayScreen> {
  _MissionStage _stage = _MissionStage.briefing;
  Timer? _countdownTimer;
  int _secondsLeft = 0;

  // Question-based answers
  final Map<int, int> _selectedAnswers = {};
  final TextEditingController _writtenResponseController =
      TextEditingController();

  // Sequence-memory state
  List<String> _shuffledSequence = [];
  final List<String> _pickedSequence = [];

  // Result state
  int _scorePercent = 0;
  String? _communicationFeedback;
  bool _savedResult = false;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _writtenResponseController.dispose();
    super.dispose();
  }

  void _startMission(Mission mission) {
    if (mission.interactionType == MissionInteractionType.sceneRecall ||
        mission.interactionType == MissionInteractionType.sequenceMemory) {
      if (mission.interactionType == MissionInteractionType.sequenceMemory) {
        _shuffledSequence = List<String>.from(mission.sequenceItems)..shuffle();
        _pickedSequence.clear();
      }
      setState(() {
        _stage = _MissionStage.preview;
        _secondsLeft = mission.previewSeconds;
      });
      _countdownTimer?.cancel();
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_secondsLeft <= 1) {
          timer.cancel();
          setState(() => _stage = _MissionStage.active);
        } else {
          setState(() => _secondsLeft--);
        }
      });
    } else {
      setState(() => _stage = _MissionStage.active);
    }
  }

  Future<void> _submitMission(Mission mission) async {
    int score = 0;
    String? feedback;

    if (mission.interactionType == MissionInteractionType.sequenceMemory) {
      final total = mission.sequenceItems.length;
      var matches = 0;
      for (var i = 0; i < total; i++) {
        if (i < _pickedSequence.length &&
            _pickedSequence[i] == mission.sequenceItems[i]) {
          matches++;
        }
      }
      score = total == 0 ? 100 : ((matches / total) * 100).round();
    } else {
      final total = mission.questions.length;
      var correct = 0;
      for (var i = 0; i < total; i++) {
        if (_selectedAnswers[i] == mission.questions[i].correctIndex) {
          correct++;
        }
      }
      score = total == 0 ? 100 : ((correct / total) * 100).round();

      if (mission.interactionType ==
          MissionInteractionType.conversationBuilder) {
        final written = _writtenResponseController.text.trim().toLowerCase();
        if (written.isNotEmpty) {
          final hits = mission.feedbackRubric
              .where((word) => written.contains(word))
              .length;
          if (hits >= 2) {
            score = (score + 10).clamp(0, 100);
            feedback =
                'Strong written reply: you used constructive framing and invited clarity.';
          } else {
            feedback =
                'Good effort drafting your own reply. Try weaving in acknowledging words ("understand", "clarify", "together") to lower defensiveness.';
          }
        } else {
          feedback =
              'Tip: Next time, draft your own phrasing in the text box to build muscle memory for real conversations.';
        }
      }
    }

    setState(() {
      _scorePercent = score;
      _communicationFeedback = feedback;
      _stage = _MissionStage.result;
    });

    if (!_savedResult) {
      _savedResult = true;
      await ref.read(academyProvider.notifier).completeMission(
            mission: mission,
            scorePercent: score,
            userNote: _writtenResponseController.text.trim().isEmpty
                ? null
                : _writtenResponseController.text.trim(),
          );
    }
  }

  bool _canSubmit(Mission mission) {
    if (mission.interactionType == MissionInteractionType.sequenceMemory) {
      return _pickedSequence.length == mission.sequenceItems.length;
    }
    return _selectedAnswers.length == mission.questions.length;
  }

  @override
  Widget build(BuildContext context) {
    final mission =
        ref.watch(academyProvider.notifier).findMissionById(widget.missionId);

    if (mission == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mission')),
        body: const Center(child: Text('Mission not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(mission.code),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: switch (_stage) {
            _MissionStage.briefing => _buildBriefing(mission),
            _MissionStage.preview => _buildPreview(mission),
            _MissionStage.active => _buildActive(mission),
            _MissionStage.result => _buildResult(mission),
          },
        ),
      ),
    );
  }

  Widget _buildBriefing(Mission mission) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ListView(
            children: [
              Text(
                mission.category.label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.electricBlue,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                mission.title,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              AcademyCard(
                gradient: AppColors.heroGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Briefing',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      mission.briefing,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.45,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AcademyCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _BriefMetric(
                      label: 'Difficulty',
                      value: mission.difficulty.label,
                    ),
                    _BriefMetric(
                      label: 'Time',
                      value: '${mission.estimatedMinutes} min',
                    ),
                    _BriefMetric(
                      label: 'Reward',
                      value: '+${mission.xpReward} XP',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _startMission(mission),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Begin Mission'),
          ),
        ),
      ],
    );
  }

  Widget _buildPreview(Mission mission) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Memorize carefully',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.electricBlue.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_secondsLeft}s',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.electricBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (mission.interactionType == MissionInteractionType.sceneRecall)
          RoomSceneIllustration(sceneKey: mission.sceneKey ?? 'detective_study')
        else
          Expanded(
            child: ListView.separated(
              itemCount: mission.sequenceItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                return AcademyCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor:
                            AppColors.primaryPurple.withValues(alpha: 0.3),
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        mission.sequenceItems[index],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              _countdownTimer?.cancel();
              setState(() => _stage = _MissionStage.active);
            },
            child: const Text('I am ready — hide & answer'),
          ),
        ),
      ],
    );
  }

  Widget _buildActive(Mission mission) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            children: [
              if (mission.clues.isNotEmpty) ...[
                const Text(
                  'Evidence File',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                ...mission.clues.map(
                  (clue) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AcademyCard(
                      padding: const EdgeInsets.all(14),
                      borderColor: AppColors.borderBlue,
                      child: Text(
                        clue,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (mission.conversationContext != null) ...[
                AcademyCard(
                  gradient: AppColors.heroGradient,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Scenario',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.electricBlue,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        mission.conversationContext!,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (mission.interactionType ==
                  MissionInteractionType.sequenceMemory)
                _buildSequenceBuilder(mission)
              else
                ...List.generate(mission.questions.length, (qIdx) {
                  final q = mission.questions[qIdx];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: _buildQuestionCard(qIdx, q),
                  );
                }),
              if (mission.interactionType ==
                  MissionInteractionType.conversationBuilder) ...[
                const SizedBox(height: 4),
                const Text(
                  'Optional: Write your own reply',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _writtenResponseController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText:
                        'Draft how you would respond calmly and clearly...',
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed:
                _canSubmit(mission) ? () => _submitMission(mission) : null,
            child: const Text('Submit Answer'),
          ),
        ),
      ],
    );
  }

  Widget _buildSequenceBuilder(Mission mission) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tap the items in the exact order shown:',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        if (_pickedSequence.isNotEmpty) ...[
          AcademyCard(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_pickedSequence.length, (i) {
                return Chip(
                  label: Text('${i + 1}. ${_pickedSequence[i]}'),
                  onDeleted: () {
                    setState(() => _pickedSequence.removeAt(i));
                  },
                );
              }),
            ),
          ),
          const SizedBox(height: 14),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _shuffledSequence.map((item) {
            final used = _pickedSequence.contains(item);
            return ChoiceChip(
              label: Text(item),
              selected: used,
              onSelected: used
                  ? null
                  : (_) {
                      setState(() => _pickedSequence.add(item));
                    },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(int qIdx, MissionQuestion question) {
    final selected = _selectedAnswers[qIdx];
    return AcademyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q${qIdx + 1}. ${question.prompt}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(question.options.length, (oIdx) {
            final isPicked = selected == oIdx;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _selectedAnswers[qIdx] = oIdx),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isPicked
                        ? AppColors.primaryPurple.withValues(alpha: 0.25)
                        : AppColors.surfaceDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isPicked
                          ? AppColors.electricBlue
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Text(
                    question.options[oIdx],
                    style: TextStyle(
                      fontSize: 13.5,
                      color: isPicked
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildResult(Mission mission) {
    final earnedXp = ((mission.xpReward * _scorePercent) / 100)
        .round()
        .clamp(30, mission.xpReward);

    return Column(
      children: [
        Expanded(
          child: ListView(
            children: [
              AcademyCard(
                gradient: AppColors.heroGradient,
                borderColor: _scorePercent >= 70
                    ? AppColors.emeraldSuccess
                    : AppColors.amberWarning,
                child: Column(
                  children: [
                    Icon(
                      _scorePercent >= 70
                          ? Icons.verified_outlined
                          : Icons.psychology_outlined,
                      size: 46,
                      color: _scorePercent >= 70
                          ? AppColors.emeraldSuccess
                          : AppColors.amberWarning,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$_scorePercent% Accuracy',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '+$earnedXp XP awarded to ${mission.category.primarySkill.label}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.electricBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (_communicationFeedback != null) ...[
                const SizedBox(height: 14),
                AcademyCard(
                  borderColor: AppColors.borderBlue,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Communication Feedback',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.electricBlue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _communicationFeedback!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const Text(
                'Mission Debrief',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              if (mission.interactionType ==
                  MissionInteractionType.sequenceMemory)
                AcademyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Correct Sequence',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        mission.sequenceItems.join(' → '),
                        style: const TextStyle(
                          color: AppColors.electricBlue,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...List.generate(mission.questions.length, (i) {
                  final q = mission.questions[i];
                  final isRight = _selectedAnswers[i] == q.correctIndex;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AcademyCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isRight ? Icons.check_circle : Icons.cancel,
                                size: 18,
                                color: isRight
                                    ? AppColors.emeraldSuccess
                                    : AppColors.crimsonError,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  q.prompt,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            q.explanation,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => context.pop(),
            child: const Text('Return to Academy'),
          ),
        ),
      ],
    );
  }
}

class _BriefMetric extends StatelessWidget {
  const _BriefMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
