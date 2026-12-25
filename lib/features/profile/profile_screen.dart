import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindtrace/core/config/app_config.dart';
import 'package:mindtrace/core/theme/app_colors.dart';
import 'package:mindtrace/core/widgets/academy_card.dart';
import 'package:mindtrace/models/academy_rank.dart';
import 'package:mindtrace/providers/academy_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _nameController;
  late int _dailyMinutes;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(academyProvider).profile;
    _nameController = TextEditingController(text: profile.name);
    _dailyMinutes = profile.dailyTargetMinutes;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showExportDialog() {
    final state = ref.read(academyProvider);
    final payload = const JsonEncoder.withIndent('  ').convert({
      'profile': state.profile.toJson(),
      'journalCount': state.journalEntries.length,
      'completedMissions': state.missionHistory.length,
      'skills': state.skills.map((s) => s.toJson()).toList(),
    });

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Local Data Export Preview'),
        content: SingleChildScrollView(
          child: SelectableText(
            payload,
            style: const TextStyle(fontSize: 11.5, fontFamily: 'monospace'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Reset Local Progress?'),
        content: const Text(
          'This clears your local profile, mission history, journal entries, and chat history on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.crimsonError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(academyProvider.notifier).resetAllProgress();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Local academy data reset.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(academyProvider);
    final rank = AcademyRank.fromXp(state.profile.totalXp);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AcademyCard(
            gradient: AppColors.heroGradient,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.profile.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${rank.title} • Level ${AcademyRank.levelFromXp(state.profile.totalXp)} • ${state.profile.totalXp} XP',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.electricBlue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AcademyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Display Name',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(controller: _nameController),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daily Training Target',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '$_dailyMinutes min',
                      style: const TextStyle(
                        color: AppColors.electricBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _dailyMinutes.toDouble(),
                  min: 5,
                  max: 45,
                  divisions: 8,
                  onChanged: (v) => setState(() => _dailyMinutes = v.round()),
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await ref.read(academyProvider.notifier).updateProfile(
                            name: _nameController.text,
                            dailyTargetMinutes: _dailyMinutes,
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profile saved.')),
                        );
                      }
                    },
                    child: const Text('Save Changes'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AcademyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Backend Status',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  AppConfig.isSupabaseConfigured
                      ? 'Supabase credentials detected via --dart-define.'
                      : 'Running in Local Offline Demo Mode. Configure SUPABASE_URL and SUPABASE_ANON_KEY to enable cloud sync and live AI.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _showExportDialog,
            icon: const Icon(Icons.download_outlined),
            label: const Text('Preview Local Data Export (JSON)'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _confirmReset,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.crimsonError,
              side: BorderSide(
                color: AppColors.crimsonError.withValues(alpha: 0.5),
              ),
            ),
            icon: const Icon(Icons.delete_forever_outlined),
            label: const Text('Reset Local Academy Data'),
          ),
        ],
      ),
    );
  }
}
