import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/fitness_models.dart';
import '../../domain/services/adaptive_planner.dart';
import '../providers/app_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final l10n = AppLocalizations(state.user?.preferredLanguage ?? 'en');
    final isHome = state.activeEnvironment == WorkoutEnvironment.home;

    final recommendation = AdaptivePlanner.recommendForToday(
      catalog: state.exercises,
      activeEnvironment: state.activeEnvironment,
      assessment: state.assessment,
      lastPerceivedFatigue: state.lastPerceivedFatigue,
    );

    final todayCalories = state.todayMeals.fold<double>(0, (s, m) => s + m.caloriesKcal);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primaryAccent,
                  child: Text(
                    (state.user?.fullName.trim().isNotEmpty ?? false)
                        ? state.user!.fullName.trim().substring(0, 1).toUpperCase()
                        : 'F',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${state.user?.fullName ?? "Athlete"}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        l10n.t('tagline'),
                        style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
                Chip(
                  backgroundColor: AppColors.highlight.withValues(alpha: 0.16),
                  side: BorderSide.none,
                  label: Text(
                    '${state.workoutHistory.length} Done',
                    style: const TextStyle(
                      color: AppColors.highlight,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Home / Gym Instant Switcher
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.secondaryBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => ctrl.toggleEnvironment(WorkoutEnvironment.home),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isHome ? AppColors.primaryAccent : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.t('home_mode'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => ctrl.toggleEnvironment(WorkoutEnvironment.gym),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: !isHome ? AppColors.secondaryAccent : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.t('gym_mode'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Today's Workout Hero Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.t('todays_workout'),
                          style: const TextStyle(
                            color: AppColors.primaryAccent,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '${recommendation.exercises.length} exercises',
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      recommendation.headline,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      recommendation.rationale,
                      style: const TextStyle(fontSize: 13, color: AppColors.secondaryText),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          context.push('/active-workout', extra: recommendation.exercises);
                        },
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(l10n.t('start_workout')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Daily Activity, Nutrition & Water Summary
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: l10n.t('steps_today'),
                    value: '${state.stepsToday}',
                    sub: 'Goal ${state.stepGoal} (Est.)',
                    color: AppColors.secondaryAccent,
                    onTap: () => context.go('/progress'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: l10n.t('calories_intake'),
                    value: '${todayCalories.round()} kcal',
                    sub: '${state.todayMeals.length} meals logged',
                    color: AppColors.highlight,
                    onTap: () => context.go('/progress'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.water_drop_rounded, color: AppColors.secondaryAccent),
                title: Text(l10n.t('water_intake')),
                subtitle: Text('${state.waterMlToday} ml / 2500 ml daily target'),
                trailing: FilledButton.tonal(
                  onPressed: () => ctrl.addWater(250),
                  child: const Text('+250 ml'),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Active Challenges
            Text(
              l10n.t('active_challenges'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...state.challenges.take(2).map(
                  (c) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.emoji_events_rounded, color: AppColors.highlight),
                      title: Text(c.title),
                      subtitle: Text('${c.completedDays}/${c.durationDays} days • ${c.badgeName}'),
                      trailing: c.isJoined
                          ? const Text('Active', style: TextStyle(color: AppColors.primaryAccent))
                          : TextButton(
                              onPressed: () => ctrl.joinChallenge(c.id),
                              child: const Text('Join'),
                            ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color color;
  final VoidCallback onTap;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.secondaryText)),
              const SizedBox(height: 4),
              Text(value,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 2),
              Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.secondaryText)),
            ],
          ),
        ),
      ),
    );
  }
}
