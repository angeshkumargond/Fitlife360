import '../models/fitness_models.dart';

class AdaptiveRecommendation {
  final String headline;
  final String rationale;
  final List<Exercise> exercises;
  final bool isRecoverySession;

  const AdaptiveRecommendation({
    required this.headline,
    required this.rationale,
    required this.exercises,
    this.isRecoverySession = false,
  });
}

/// Intelligent workout adaptation & safety validation engine.
/// Never auto-recommends unsafe weight jumps or ignores injury/fatigue signals.
class AdaptivePlanner {
  static bool needsMedicalClearance({
    required String healthConditions,
    required String injuryLimitations,
  }) {
    final combined = '${healthConditions.trim()} ${injuryLimitations.trim()}'.toLowerCase();
    if (combined.trim().isEmpty) return false;
    const riskKeywords = [
      'chest pain',
      'heart',
      'cardiac',
      'hypertension',
      'blood pressure',
      'dizziness',
      'asthma',
      'surgery',
      'disc',
      'hernia',
      'fracture',
      'pregnancy',
    ];
    return riskKeywords.any(combined.contains);
  }

  static AdaptiveRecommendation recommendForToday({
    required List<Exercise> catalog,
    required WorkoutEnvironment activeEnvironment,
    FitnessAssessment? assessment,
    int lastPerceivedFatigue = 2,
    bool missedLastSession = false,
  }) {
    // Filter by active Home/Gym toggle and user's equipment
    final filtered = catalog.where((ex) {
      final envMatch = ex.environment == WorkoutEnvironment.both ||
          ex.environment == activeEnvironment;
      if (!envMatch) return false;
      if (activeEnvironment == WorkoutEnvironment.home && assessment != null) {
        final hasNoEquip = ex.equipment.contains('No Equipment');
        final hasUserEquip = ex.equipment.every(
          (eq) => eq == 'No Equipment' || assessment.availableEquipment.contains(eq),
        );
        return hasNoEquip || hasUserEquip;
      }
      return true;
    }).toList();

    // High fatigue (4-5) triggers gentle recovery suggestion
    if (lastPerceivedFatigue >= 4) {
      final gentle = filtered
          .where((e) => e.difficulty == FitnessLevel.beginner)
          .take(3)
          .toList();
      return AdaptiveRecommendation(
        headline: 'Light Recovery & Mobility Session',
        rationale:
            'You reported high fatigue in your last session. Switching to lighter beginner movements supports safe recovery.',
        exercises: gentle.isNotEmpty ? gentle : filtered.take(2).toList(),
        isRecoverySession: true,
      );
    }

    // Missed workout offers a shorter 15-min catch-up
    if (missedLastSession) {
      return AdaptiveRecommendation(
        headline: 'Quick 15-Minute Catch-Up Plan',
        rationale:
            'Missed a day? No guilt — this shorter session keeps your habit alive without overtraining.',
        exercises: filtered.take(3).toList(),
      );
    }

    final level = assessment?.fitnessLevel ?? FitnessLevel.beginner;
    final matched = filtered.where((e) => e.difficulty == level).toList();
    final chosen = (matched.length >= 3 ? matched : filtered).take(4).toList();

    return AdaptiveRecommendation(
      headline: activeEnvironment == WorkoutEnvironment.home
          ? 'Personalized Home Session'
          : 'Personalized Gym Session',
      rationale:
          'Tailored to your ${level.name} level and ${activeEnvironment.name} setup.',
      exercises: chosen,
    );
  }

  /// Validates whether a user-entered weight increase is within conservative bounds.
  static String? checkWeightSafetyWarning({
    required double? previousWeightKg,
    required double? newWeightKg,
  }) {
    if (previousWeightKg == null || previousWeightKg <= 0 || newWeightKg == null) {
      return null;
    }
    final jumpRatio = (newWeightKg - previousWeightKg) / previousWeightKg;
    if (jumpRatio > 0.20) {
      return 'That is more than a 20% jump from your previous ${previousWeightKg.toStringAsFixed(1)} kg. Increase weight gradually to protect joints and form.';
    }
    return null;
  }
}
