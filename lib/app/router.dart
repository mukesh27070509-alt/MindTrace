import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mindtrace/features/missions/mission_play_screen.dart';
import 'package:mindtrace/features/navigation/main_shell.dart';
import 'package:mindtrace/features/onboarding/onboarding_screen.dart';
import 'package:mindtrace/features/profile/profile_screen.dart';
import 'package:mindtrace/providers/academy_providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final onboardingCompleted =
      ref.read(academyProvider).profile.onboardingCompleted;

  return GoRouter(
    initialLocation: onboardingCompleted ? '/' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) {
          final tabParam = state.uri.queryParameters['tab'];
          final initialTab = int.tryParse(tabParam ?? '') ?? 0;
          return MainShell(initialIndex: initialTab);
        },
      ),
      GoRoute(
        path: '/mission/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? 'm001';
          return MissionPlayScreen(missionId: id);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Route not found: ${state.uri}'),
      ),
    ),
  );
});
