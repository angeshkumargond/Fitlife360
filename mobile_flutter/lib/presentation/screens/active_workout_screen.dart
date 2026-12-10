import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/fitness_models.dart';
import '../../domain/services/adaptive_planner.dart';
import '../providers/app_providers.dart';

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  final List<Exercise> exercises;

  const ActiveWorkoutScreen({super.key, required this.exercises});

  @override
  ConsumerState<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  int _exerciseIndex = 0;
  int _currentSet = 1;
  int _elapsedSec = 0;
  int _restRemainingSec = 0;
  bool _isPaused = false;
  bool _isResting = false;
  bool _completed = false;
  int _totalLoggedSets = 0;
  int _fatigueScore = 2;
  Timer? _timer;

  final _repsCtrl = TextEditingController(text: '12');
  final _weightCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isPaused || _completed) return;
      setState(() {
        _elapsedSec++;
        if (_isResting && _restRemainingSec > 0) {
          _restRemainingSec--;
          if (_restRemainingSec == 0) {
            _isResting = false;
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _repsCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  void _completeSet() {
    final ex = widget.exercises[_exerciseIndex];
    final reps = int.tryParse(_repsCtrl.text.trim()) ?? 10;
    final weight = double.tryParse(_weightCtrl.text.trim());

    // Check previous logged weight for conservative safety warning
    final previousSets = ref
        .read(appControllerProvider)
        .loggedSets
        .where((s) => s.exerciseId == ex.id && s.weightKg != null)
        .toList();
    final prevWeight = previousSets.isNotEmpty ? previousSets.last.weightKg : null;
    final warning = AdaptivePlanner.checkWeightSafetyWarning(
      previousWeightKg: prevWeight,
      newWeightKg: weight,
    );
    if (warning != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(warning), backgroundColor: AppColors.danger),
      );
    }

    ref.read(appControllerProvider.notifier).logSet(
          LoggedSet(
            exerciseId: ex.id,
            exerciseName: ex.name,
            setNumber: _currentSet,
            repsCompleted: reps,
            weightKg: weight,
            loggedAt: DateTime.now(),
          ),
        );

    setState(() {
      _totalLoggedSets++;
      if (_currentSet < ex.defaultSets) {
        _currentSet++;
        _isResting = true;
        _restRemainingSec = ex.restDurationSec;
      } else if (_exerciseIndex < widget.exercises.length - 1) {
        _exerciseIndex++;
        _currentSet = 1;
        _isResting = true;
        _restRemainingSec = ex.restDurationSec;
      } else {
        _finishSession(stoppedEarly: false);
      }
    });
  }

  void _finishSession({required bool stoppedEarly, String? reason}) {
    final env = ref.read(appControllerProvider).activeEnvironment;
    ref.read(appControllerProvider.notifier).completeWorkoutSession(
          WorkoutHistoryEntry(
            id: 'sess-${DateTime.now().millisecondsSinceEpoch}',
            title: '${env.name.toUpperCase()} Workout Session',
            environment: env,
            durationSec: _elapsedSec,
            totalSets: _totalLoggedSets,
            estimatedCalories: (_elapsedSec / 60) * 6.0,
            stoppedEarly: stoppedEarly,
            stopReason: reason,
            completedAt: DateTime.now(),
          ),
          fatigue: _fatigueScore,
        );
    setState(() => _completed = true);
  }

  void _showEmergencyStopDialog() {
    setState(() => _isPaused = true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Safety Pause — Are You Okay?'),
        content: const Text(
          'If you feel sharp pain, dizziness, chest tightness, or unusual shortness of breath, stop exercising immediately, rest, hydrate, and consult a medical professional if symptoms persist.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _isPaused = false);
            },
            child: const Text('Resume Slowly'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              Navigator.pop(ctx);
              _finishSession(
                stoppedEarly: true,
                reason: 'Stopped via Safety / Discomfort button',
              );
            },
            child: const Text('End Workout Safely'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    final l10n = AppLocalizations(state.user?.preferredLanguage ?? 'en');

    if (widget.exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Active Workout')),
        body: const Center(child: Text('No exercises selected.')),
      );
    }

    if (_completed) {
      return Scaffold(
        appBar: AppBar(title: const Text('Workout Summary')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events_rounded, size: 72, color: AppColors.highlight),
              const SizedBox(height: 16),
              const Text(
                'Session Saved!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text('Duration: ${_elapsedSec ~/ 60}m ${_elapsedSec % 60}s • Sets: $_totalLoggedSets'),
              const SizedBox(height: 20),
              const Text('How fatigued do you feel? (Helps adapt tomorrow\'s plan)'),
              Slider(
                value: _fatigueScore.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: 'Fatigue $_fatigueScore/5',
                onChanged: (v) => setState(() => _fatigueScore = v.round()),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Back to Home Dashboard'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final ex = widget.exercises[_exerciseIndex];
    final prevSets = state.loggedSets.where((s) => s.exerciseId == ex.id).toList();
    final lastSetText = prevSets.isNotEmpty
        ? 'Previous: ${prevSets.last.repsCompleted} reps${prevSets.last.weightKg != null ? " @ ${prevSets.last.weightKg} kg" : ""}'
        : 'First logged session for this movement';

    return Scaffold(
      appBar: AppBar(
        title: Text('Exercise ${_exerciseIndex + 1}/${widget.exercises.length}'),
        actions: [
          IconButton(
            icon: Icon(_isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded),
            onPressed: () => setState(() => _isPaused = !_isPaused),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // Emergency Stop always reachable
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                ),
                onPressed: _showEmergencyStopDialog,
                icon: const Icon(Icons.health_and_safety_rounded),
                label: Text(l10n.t('emergency_stop')),
              ),
            ),
            const SizedBox(height: 14),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Text(
                              ex.name,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Set $_currentSet of ${ex.defaultSets} • Target ${ex.defaultReps}',
                              style: const TextStyle(color: AppColors.primaryAccent),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              lastSetText,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.secondaryText,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              _isResting
                                  ? 'REST TIMER: ${_restRemainingSec}s'
                                  : 'ELAPSED: ${_elapsedSec ~/ 60}:${(_elapsedSec % 60).toString().padLeft(2, "0")}',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: _isResting ? AppColors.highlight : Colors.white,
                              ),
                            ),
                            if (_isResting) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  TextButton(
                                    onPressed: () =>
                                        setState(() => _restRemainingSec += 15),
                                    child: const Text('+15s Rest'),
                                  ),
                                  TextButton(
                                    onPressed: () => setState(() {
                                      _isResting = false;
                                      _restRemainingSec = 0;
                                    }),
                                    child: const Text('Skip Rest'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _repsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Reps Completed'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _weightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'Weight (kg, optional)'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            Row(
              children: [
                if (_exerciseIndex < widget.exercises.length - 1)
                  OutlinedButton(
                    onPressed: () => setState(() {
                      _exerciseIndex++;
                      _currentSet = 1;
                      _isResting = false;
                    }),
                    child: const Text('Skip'),
                  ),
                if (_exerciseIndex < widget.exercises.length - 1)
                  const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _completeSet,
                    child: Text(
                      _currentSet == ex.defaultSets &&
                              _exerciseIndex == widget.exercises.length - 1
                          ? 'Complete Workout'
                          : 'Complete Set $_currentSet',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
