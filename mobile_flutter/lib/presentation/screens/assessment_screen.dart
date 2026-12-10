import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/fitness_models.dart';
import '../../domain/services/adaptive_planner.dart';
import '../providers/app_providers.dart';

class AssessmentScreen extends ConsumerStatefulWidget {
  const AssessmentScreen({super.key});

  @override
  ConsumerState<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends ConsumerState<AssessmentScreen> {
  int _step = 0;
  int _age = 26;
  String _gender = 'male';
  double _heightCm = 172;
  double _weightKg = 74;
  double _targetWeightKg = 70;
  FitnessLevel _level = FitnessLevel.beginner;
  String _goal = 'General Fitness';
  WorkoutEnvironment _location = WorkoutEnvironment.home;
  final Set<String> _equipment = {'No Equipment'};
  int _durationMin = 20;
  final Set<String> _days = {'Mon', 'Wed', 'Fri'};
  final _injuryCtrl = TextEditingController();
  final _healthCtrl = TextEditingController();
  bool _consentGranted = false;
  bool _clearanceAcknowledged = false;

  static const _goals = [
    'Weight Management',
    'Muscle Building',
    'Strength Development',
    'General Fitness',
    'Improve Stamina',
    'Flexibility & Mobility',
    'Cardiovascular Fitness',
    'Maintain Healthy Lifestyle',
  ];

  static const _equipmentOptions = [
    'No Equipment',
    'Dumbbells',
    'Resistance Bands',
    'Kettlebells',
    'Barbell',
    'Bench',
    'Treadmill',
    'Gym Machines',
  ];

  @override
  void dispose() {
    _injuryCtrl.dispose();
    _healthCtrl.dispose();
    super.dispose();
  }

  void _complete() {
    final needsClearance = AdaptivePlanner.needsMedicalClearance(
      healthConditions: _healthCtrl.text,
      injuryLimitations: _injuryCtrl.text,
    );
    if (!_consentGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please review and accept health data consent to proceed.'),
        ),
      );
      return;
    }
    if (needsClearance && !_clearanceAcknowledged) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please acknowledge the medical clearance recommendation before starting.',
          ),
        ),
      );
      return;
    }

    ref.read(appControllerProvider.notifier).saveAssessment(
          FitnessAssessment(
            age: _age,
            gender: _gender,
            heightCm: _heightCm,
            currentWeightKg: _weightKg,
            targetWeightKg: _targetWeightKg,
            fitnessLevel: _level,
            primaryGoal: _goal,
            preferredLocation: _location,
            availableEquipment: _equipment.toList(),
            workoutDurationMin: _durationMin,
            preferredDays: _days.toList(),
            injuryLimitations: _injuryCtrl.text.trim(),
            healthConditions: _healthCtrl.text.trim(),
            requiresMedicalClearance: needsClearance,
            healthConsentGranted: _consentGranted,
          ),
        );
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final needsClearance = AdaptivePlanner.needsMedicalClearance(
      healthConditions: _healthCtrl.text,
      injuryLimitations: _injuryCtrl.text,
    );

    return Scaffold(
      appBar: AppBar(title: Text('Fitness Assessment (${_step + 1}/6)')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: (_step + 1) / 6,
                backgroundColor: AppColors.secondaryBg,
                color: AppColors.primaryAccent,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: _buildStepBody(needsClearance),
                ),
              ),
              Row(
                children: [
                  if (_step > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _step--),
                        child: const Text('Back'),
                      ),
                    ),
                  if (_step > 0) const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_step < 5) {
                          setState(() => _step++);
                        } else {
                          _complete();
                        }
                      },
                      child: Text(_step < 5 ? 'Continue' : 'Generate My Plan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepBody(bool needsClearance) {
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal Body Metrics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Used solely to estimate calorie expenditure and safe baseline targets. Never shared publicly.',
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 16),
            _sliderTile('Age', '$_age yrs', _age.toDouble(), 14, 80,
                (v) => setState(() => _age = v.round())),
            _sliderTile('Height', '${_heightCm.round()} cm', _heightCm, 130, 215,
                (v) => setState(() => _heightCm = v)),
            _sliderTile('Current Weight', '${_weightKg.toStringAsFixed(1)} kg', _weightKg,
                35, 180, (v) => setState(() => _weightKg = v)),
            _sliderTile('Target Weight (Optional)', '${_targetWeightKg.toStringAsFixed(1)} kg',
                _targetWeightKg, 35, 160, (v) => setState(() => _targetWeightKg = v)),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _gender,
              decoration: const InputDecoration(labelText: 'Gender (for BMR calculation)'),
              items: const [
                DropdownMenuItem(value: 'male', child: Text('Male')),
                DropdownMenuItem(value: 'female', child: Text('Female')),
                DropdownMenuItem(value: 'prefer_not_to_say', child: Text('Prefer not to say')),
              ],
              onChanged: (v) => setState(() => _gender = v ?? 'male'),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Current Fitness Level',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...FitnessLevel.values.map(
              (lvl) => RadioListTile<FitnessLevel>(
                value: lvl,
                groupValue: _level,
                title: Text(lvl.name.toUpperCase()),
                subtitle: Text(
                  lvl == FitnessLevel.beginner
                      ? 'New to regular workouts or returning after a break'
                      : lvl == FitnessLevel.intermediate
                          ? 'Consistent training 2-4x per week'
                          : 'Experienced with structured strength/cardio splits',
                ),
                onChanged: (v) => setState(() => _level = v!),
              ),
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Primary Fitness Goal',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _goals
                  .map(
                    (g) => ChoiceChip(
                      label: Text(g),
                      selected: _goal == g,
                      onSelected: (_) => setState(() => _goal = g),
                    ),
                  )
                  .toList(),
            ),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Workout Location & Equipment',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: WorkoutEnvironment.values
                  .map(
                    (e) => ChoiceChip(
                      label: Text(e.name.toUpperCase()),
                      selected: _location == e,
                      onSelected: (_) => setState(() => _location = e),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            const Text('Available Equipment', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _equipmentOptions
                  .map(
                    (eq) => FilterChip(
                      label: Text(eq),
                      selected: _equipment.contains(eq),
                      onSelected: (sel) {
                        setState(() {
                          if (sel) {
                            _equipment.add(eq);
                          } else if (_equipment.length > 1) {
                            _equipment.remove(eq);
                          }
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
          ],
        );
      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Schedule & Workout Time',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _sliderTile('Time per Session', '$_durationMin min', _durationMin.toDouble(),
                10, 90, (v) => setState(() => _durationMin = v.round())),
            const SizedBox(height: 12),
            const Text('Preferred Training Days', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                  .map(
                    (d) => FilterChip(
                      label: Text(d),
                      selected: _days.contains(d),
                      onSelected: (sel) {
                        setState(() {
                          if (sel) {
                            _days.add(d);
                          } else if (_days.length > 1) {
                            _days.remove(d);
                          }
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Health & Safety Consent',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Optional: Share injuries or restrictions so we avoid recommending unsuitable movements. FITLIFE 360 never diagnoses medical conditions.',
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _injuryCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Injury Limitations (e.g. knee discomfort, wrist soreness)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _healthCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Relevant Health Conditions (Optional)',
              ),
            ),
            if (needsClearance) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.danger.withValues(alpha: 0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Medical Clearance Recommended',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.highlight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Because you noted a health condition or risk factor, please consult a qualified doctor before intense exercise.',
                      style: TextStyle(fontSize: 12),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _clearanceAcknowledged,
                      onChanged: (v) =>
                          setState(() => _clearanceAcknowledged = v ?? false),
                      title: const Text(
                        'I confirm I have or will seek medical clearance before strenuous exercise.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _consentGranted,
              onChanged: (v) => setState(() => _consentGranted = v ?? false),
              title: const Text(
                'I consent to FITLIFE 360 storing my fitness assessment privately to personalize workouts.',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
        );
    }
  }

  Widget _sliderTile(
    String label,
    String valueLabel,
    double val,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(valueLabel, style: const TextStyle(color: AppColors.primaryAccent)),
          ],
        ),
        Slider(value: val.clamp(min, max), min: min, max: max, onChanged: onChanged),
      ],
    );
  }
}
