import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/fitness_models.dart';
import '../providers/app_providers.dart';

class WorkoutsScreen extends ConsumerStatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  ConsumerState<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends ConsumerState<WorkoutsScreen> {
  String _search = '';
  String _envFilter = 'all'; // all | home | gym
  String _difficultyFilter = 'all';
  String _muscleFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final programs = ref.read(repositoryProvider).fetchPrograms();

    final muscles = {'all', ...state.exercises.map((e) => e.primaryMuscle)};

    final filtered = state.exercises.where((e) {
      final q = _search.trim().toLowerCase();
      final matchSearch = q.isEmpty ||
          e.name.toLowerCase().contains(q) ||
          e.primaryMuscle.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q);
      final matchEnv = _envFilter == 'all' ||
          e.environment.name == _envFilter ||
          e.environment == WorkoutEnvironment.both;
      final matchDiff =
          _difficultyFilter == 'all' || e.difficulty.name == _difficultyFilter;
      final matchMuscle =
          _muscleFilter == 'all' || e.primaryMuscle == _muscleFilter;
      return matchSearch && matchEnv && matchDiff && matchMuscle;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Workouts & Exercise Library')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Search exercises, muscles, or categories...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),

          // Environment + Difficulty Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final env in ['all', 'home', 'gym'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(env.toUpperCase()),
                      selected: _envFilter == env,
                      onSelected: (_) => setState(() => _envFilter = env),
                    ),
                  ),
                const SizedBox(width: 8),
                for (final diff in ['all', 'beginner', 'intermediate', 'advanced'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(diff == 'all' ? 'Any Level' : diff),
                      selected: _difficultyFilter == diff,
                      onSelected: (_) => setState(() => _difficultyFilter = diff),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: muscles
                  .map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(m == 'all' ? 'All Muscles' : m),
                        selected: _muscleFilter == m,
                        onSelected: (_) => setState(() => _muscleFilter = m),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'Featured Programs',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 145,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: programs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, idx) {
                final p = programs[idx];
                return SizedBox(
                  width: 245,
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        final list = state.exercises
                            .where((e) => p.exerciseIds.contains(e.id))
                            .toList();
                        context.push('/active-workout', extra: list);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${p.durationDays}D • ${p.environment.name.toUpperCase()}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryAccent,
                                  ),
                                ),
                                if (p.isPremium)
                                  const Text(
                                    'PRO',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.highlight,
                                    ),
                                  ),
                              ],
                            ),
                            Text(
                              p.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '~${p.sessionMinutes} min • ${p.difficulty.name}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          Text(
            'Exercises (${filtered.length})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (filtered.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No exercises match your current filters. Try clearing one filter.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...filtered.map(
              (ex) => Card(
                child: ListTile(
                  onTap: () => context.push('/exercise/${ex.id}', extra: ex),
                  leading: CircleAvatar(
                    backgroundColor: (ex.environment == WorkoutEnvironment.gym
                            ? AppColors.secondaryAccent
                            : AppColors.primaryAccent)
                        .withValues(alpha: 0.2),
                    child: Icon(
                      ex.environment == WorkoutEnvironment.gym
                          ? Icons.fitness_center_rounded
                          : Icons.accessibility_new_rounded,
                      color: ex.environment == WorkoutEnvironment.gym
                          ? AppColors.secondaryAccent
                          : AppColors.primaryAccent,
                    ),
                  ),
                  title: Text(ex.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${ex.primaryMuscle} • ${ex.defaultSets}×${ex.defaultReps} • ${ex.equipment.join(", ")}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
