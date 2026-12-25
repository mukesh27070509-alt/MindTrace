import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mindtrace/core/theme/app_colors.dart';
import 'package:mindtrace/core/widgets/academy_card.dart';
import 'package:mindtrace/models/chat_message.dart';
import 'package:mindtrace/providers/academy_providers.dart';

class AiCoachScreen extends ConsumerStatefulWidget {
  const AiCoachScreen({super.key});

  @override
  ConsumerState<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends ConsumerState<AiCoachScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  CoachMode _mode = CoachMode.personalCoach;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    _controller.clear();
    await ref.read(academyProvider.notifier).sendCoachMessage(
          prompt: text,
          mode: _mode,
        );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(academyProvider);
    final isDemoMode = ref.watch(aiCoachServiceProvider).isDemoMode;

    final quickPrompts = _mode == CoachMode.personalCoach
        ? [
            'Build my daily plan',
            'Improve my observation skills',
            'Confidence tip for meetings',
            'Help me reflect on today',
          ]
        : [
            'Handling a tough negotiation',
            'Spotting hidden assumptions',
            'Leading a quiet team member',
          ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('MINDTRACE Mentor'),
      ),
      body: Column(
        children: [
          if (isDemoMode)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.amberWarning.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.amberWarning.withValues(alpha: 0.4),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.offline_bolt_outlined,
                    size: 16,
                    color: AppColors.amberWarning,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Offline Demo Mode active — configure Supabase Edge Function for live AI.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.amberWarning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SegmentedButton<CoachMode>(
              segments: const [
                ButtonSegment(
                  value: CoachMode.personalCoach,
                  label: Text('Personal Coach'),
                  icon: Icon(Icons.forum_outlined, size: 16),
                ),
                ButtonSegment(
                  value: CoachMode.missionGenerator,
                  label: Text('Mission Generator'),
                  icon: Icon(Icons.auto_fix_high_outlined, size: 16),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (selection) {
                setState(() => _mode = selection.first);
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              itemCount: state.chatMessages.length,
              itemBuilder: (context, index) {
                final msg = state.chatMessages[index];
                final mission = msg.suggestedMissionId == null
                    ? null
                    : ref
                        .read(academyProvider.notifier)
                        .findMissionById(msg.suggestedMissionId!);

                return Align(
                  alignment: msg.isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.82,
                    ),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: msg.isUser
                          ? AppColors.primaryPurple.withValues(alpha: 0.3)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: msg.isUser
                            ? AppColors.primaryPurple
                            : AppColors.borderSubtle,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg.text,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.4,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (mission != null) ...[
                          const SizedBox(height: 10),
                          AcademyCard(
                            padding: const EdgeInsets.all(10),
                            borderColor: AppColors.borderBlue,
                            onTap: () => context.push('/mission/${mission.id}'),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.play_circle_outline,
                                  color: AppColors.electricBlue,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Launch: ${mission.title}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.electricBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (state.isCoachThinking)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'Mentor is reflecting...',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: quickPrompts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return ActionChip(
                  label: Text(
                    quickPrompts[index],
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  onPressed: () => _send(quickPrompts[index]),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: _mode == CoachMode.personalCoach
                          ? 'Ask about goals, habits, or communication...'
                          : 'Describe a topic to generate a mission...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: state.isCoachThinking ? null : _send,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    foregroundColor: AppColors.textPrimary,
                  ),
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
