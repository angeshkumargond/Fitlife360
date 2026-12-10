enum WorkoutEnvironment { home, gym, both, outdoor }

enum FitnessLevel { beginner, intermediate, advanced }

enum MediaStyle { realHuman, character3d, muscleHighlight }

class UserProfile {
  final String id;
  final String fullName;
  final String email;
  final String preferredLanguage;
  final bool isDarkMode;
  final String subscriptionTier; // 'free' | 'premium'
  final bool onboardingCompleted;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    this.preferredLanguage = 'en',
    this.isDarkMode = true,
    this.subscriptionTier = 'free',
    this.onboardingCompleted = false,
  });

  UserProfile copyWith({
    String? fullName,
    String? preferredLanguage,
    bool? isDarkMode,
    String? subscriptionTier,
    bool? onboardingCompleted,
  }) {
    return UserProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      subscriptionTier: subscriptionTier ?? this.subscriptionTier,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}

class FitnessAssessment {
  final int age;
  final String gender;
  final double heightCm;
  final double currentWeightKg;
  final double? targetWeightKg;
  final FitnessLevel fitnessLevel;
  final String primaryGoal;
  final WorkoutEnvironment preferredLocation;
  final List<String> availableEquipment;
  final int workoutDurationMin;
  final List<String> preferredDays;
  final String injuryLimitations;
  final String healthConditions;
  final bool requiresMedicalClearance;
  final bool healthConsentGranted;

  const FitnessAssessment({
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.currentWeightKg,
    this.targetWeightKg,
    required this.fitnessLevel,
    required this.primaryGoal,
    required this.preferredLocation,
    required this.availableEquipment,
    required this.workoutDurationMin,
    required this.preferredDays,
    this.injuryLimitations = '',
    this.healthConditions = '',
    this.requiresMedicalClearance = false,
    this.healthConsentGranted = false,
  });
}

class ExerciseMediaAsset {
  final String id;
  final MediaStyle style;
  final String characterGender; // 'male' | 'female' | 'neutral'
  final String cameraAngle; // 'front' | 'side' | '360'
  final String assetType; // 'mp4' | 'webm' | 'glb' | 'image'
  final String url;
  final bool isVerifiedBiomechanics;

  const ExerciseMediaAsset({
    required this.id,
    required this.style,
    required this.characterGender,
    required this.cameraAngle,
    required this.assetType,
    required this.url,
    required this.isVerifiedBiomechanics,
  });

  bool get isAvailable => url.isNotEmpty && isVerifiedBiomechanics;
}

class Exercise {
  final String id;
  final String slug;
  final String name;
  final String nameHi;
  final String description;
  final String category;
  final WorkoutEnvironment environment;
  final FitnessLevel difficulty;
  final String primaryMuscle;
  final List<String> secondaryMuscles;
  final List<String> equipment;
  final int defaultSets;
  final String defaultReps;
  final int? defaultDurationSec;
  final int restDurationSec;
  final List<String> instructions;
  final List<String> correctFormCues;
  final List<String> commonMistakes;
  final String breathingTechnique;
  final String contraindications;
  final List<String> alternatives;
  final bool isPremium;
  final List<ExerciseMediaAsset> mediaAssets;

  const Exercise({
    required this.id,
    required this.slug,
    required this.name,
    this.nameHi = '',
    required this.description,
    required this.category,
    required this.environment,
    required this.difficulty,
    required this.primaryMuscle,
    this.secondaryMuscles = const [],
    this.equipment = const ['No Equipment'],
    this.defaultSets = 3,
    this.defaultReps = '12',
    this.defaultDurationSec,
    this.restDurationSec = 45,
    this.instructions = const [],
    this.correctFormCues = const [],
    this.commonMistakes = const [],
    this.breathingTechnique = 'Exhale on effort, inhale on return.',
    this.contraindications = '',
    this.alternatives = const [],
    this.isPremium = false,
    this.mediaAssets = const [],
  });
}

class WorkoutProgram {
  final String id;
  final String title;
  final String description;
  final String goal;
  final WorkoutEnvironment environment;
  final FitnessLevel difficulty;
  final int durationDays;
  final int sessionMinutes;
  final bool isPremium;
  final List<String> exerciseIds;

  const WorkoutProgram({
    required this.id,
    required this.title,
    required this.description,
    required this.goal,
    required this.environment,
    required this.difficulty,
    required this.durationDays,
    required this.sessionMinutes,
    this.isPremium = false,
    this.exerciseIds = const [],
  });
}

class LoggedSet {
  final String exerciseId;
  final String exerciseName;
  final int setNumber;
  final int repsCompleted;
  final double? weightKg;
  final DateTime loggedAt;

  const LoggedSet({
    required this.exerciseId,
    required this.exerciseName,
    required this.setNumber,
    required this.repsCompleted,
    this.weightKg,
    required this.loggedAt,
  });
}

class WorkoutHistoryEntry {
  final String id;
  final String title;
  final WorkoutEnvironment environment;
  final int durationSec;
  final int totalSets;
  final double estimatedCalories;
  final bool stoppedEarly;
  final String? stopReason;
  final DateTime completedAt;

  const WorkoutHistoryEntry({
    required this.id,
    required this.title,
    required this.environment,
    required this.durationSec,
    required this.totalSets,
    required this.estimatedCalories,
    this.stoppedEarly = false,
    this.stopReason,
    required this.completedAt,
  });
}

class IndianFoodItem {
  final String id;
  final String name;
  final String nameHi;
  final String category;
  final String servingLabel;
  final double servingGrams;
  final double caloriesKcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final String sourceReference;

  const IndianFoodItem({
    required this.id,
    required this.name,
    required this.nameHi,
    required this.category,
    required this.servingLabel,
    required this.servingGrams,
    required this.caloriesKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.sourceReference,
  });
}

class LoggedMealEntry {
  final String id;
  final String mealType; // breakfast | lunch | evening_snack | dinner
  final String foodName;
  final double servings;
  final double caloriesKcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final bool isEstimated;

  const LoggedMealEntry({
    required this.id,
    required this.mealType,
    required this.foodName,
    required this.servings,
    required this.caloriesKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    this.isEstimated = false,
  });
}

class FitnessChallenge {
  final String id;
  final String title;
  final int durationDays;
  final String badgeName;
  final String taskSummary;
  final int completedDays;
  final bool isJoined;

  const FitnessChallenge({
    required this.id,
    required this.title,
    required this.durationDays,
    required this.badgeName,
    required this.taskSummary,
    this.completedDays = 0,
    this.isJoined = false,
  });
}
