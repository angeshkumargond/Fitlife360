import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/fitness_models.dart';
import '../../presentation/screens/active_workout_screen.dart';
import '../../presentation/screens/ai_coach_screen.dart';
import '../../presentation/screens/assessment_screen.dart';
import '../../presentation/screens/auth_screen.dart';
import '../../presentation/screens/exercise_detail_screen.dart';
import '../../presentation/screens/home_screen.dart';
import '../../presentation/screens/main_shell_screen.dart';
import '../../presentation/screens/profile_screen.dart';
import '../../presentation/screens/progress_nutrition_screens.dart';
import '../../presentation/screens/splash_onboarding_screen.dart';
import '../../presentation/screens/workouts_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/onboarding',
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (_, __) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/auth',
      builder: (_, __) => const AuthScreen(),
    ),
    GoRoute(
      path: '/assessment',
      builder: (_, __) => const AssessmentScreen(),
    ),
    GoRoute(
      path: '/exercise/:id',
      builder: (_, state) {
        final exercise = state.extra as Exercise;
        return ExerciseDetailScreen(exercise: exercise);
      },
    ),
    GoRoute(
      path: '/active-workout',
      builder: (_, state) {
        final list = (state.extra as List<Exercise>?) ?? const [];
        return ActiveWorkoutScreen(exercises: list);
      },
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShellScreen(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/workouts', builder: (_, __) => const WorkoutsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/coach', builder: (_, __) => const AiCoachScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/progress', builder: (_, __) => const ProgressHubScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ]),
      ],
    ),
  ],
);
