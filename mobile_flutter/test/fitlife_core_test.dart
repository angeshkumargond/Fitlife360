import 'package:flutter_test/flutter_test.dart';
import 'package:fitlife360/core/l10n/app_localizations.dart';
import 'package:fitlife360/data/repositories/fitlife_repository.dart';
import 'package:fitlife360/domain/models/fitness_models.dart';
import 'package:fitlife360/domain/services/adaptive_planner.dart';

void main() {
  group('FITLIFE 360 Core Safety & Personalization', () {
    test('Detects medical clearance risk keywords', () {
      expect(
        AdaptivePlanner.needsMedicalClearance(
          healthConditions: 'Mild hypertension',
          injuryLimitations: '',
        ),
        isTrue,
      );
      expect(
        AdaptivePlanner.needsMedicalClearance(
          healthConditions: '',
          injuryLimitations: '',
        ),
        isFalse,
      );
    });

    test('Switches to recovery session when fatigue is high', () {
      final rec = AdaptivePlanner.recommendForToday(
        catalog: FitLifeRepository.demoExercises,
        activeEnvironment: WorkoutEnvironment.home,
        lastPerceivedFatigue: 5,
      );
      expect(rec.isRecoverySession, isTrue);
      expect(rec.exercises, isNotEmpty);
    });

    test('Flags unsafe weight jump above 20 percent', () {
      expect(
        AdaptivePlanner.checkWeightSafetyWarning(
          previousWeightKg: 40,
          newWeightKg: 55,
        ),
        isNotNull,
      );
      expect(
        AdaptivePlanner.checkWeightSafetyWarning(
          previousWeightKg: 40,
          newWeightKg: 42.5,
        ),
        isNull,
      );
    });

    test('Supports EN, HI, and Hinglish localization keys', () {
      expect(const AppLocalizations('en').t('tab_home'), 'Home');
      expect(const AppLocalizations('hi').t('tab_home'), 'होम');
      expect(const AppLocalizations('hinglish').t('todays_workout'), 'Aaj Ka Workout');
    });
  });
}
