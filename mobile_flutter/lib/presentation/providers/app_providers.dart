import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/fitlife_repository.dart';
import '../../domain/models/fitness_models.dart';

final repositoryProvider = Provider<FitLifeRepository>((ref) => FitLifeRepository());

class AppState {
  final UserProfile? user;
  final FitnessAssessment? assessment;
  final WorkoutEnvironment activeEnvironment;
  final List<Exercise> exercises;
  final Set<String> favoriteExerciseIds;
  final List<LoggedSet> loggedSets;
  final List<WorkoutHistoryEntry> workoutHistory;
  final List<LoggedMealEntry> todayMeals;
  final int waterMlToday;
  final int stepsToday;
  final int stepGoal;
  final List<double> weightHistoryKg;
  final List<FitnessChallenge> challenges;
  final int lastPerceivedFatigue;

  const AppState({
    this.user,
    this.assessment,
    this.activeEnvironment = WorkoutEnvironment.home,
    this.exercises = const [],
    this.favoriteExerciseIds = const {},
    this.loggedSets = const [],
    this.workoutHistory = const [],
    this.todayMeals = const [],
    this.waterMlToday = 1250,
    this.stepsToday = 4250,
    this.stepGoal = 6000,
    this.weightHistoryKg = const [74.5, 74.1, 73.8, 73.4],
    this.challenges = const [],
    this.lastPerceivedFatigue = 2,
  });

  AppState copyWith({
    UserProfile? user,
    bool clearUser = false,
    FitnessAssessment? assessment,
    WorkoutEnvironment? activeEnvironment,
    List<Exercise>? exercises,
    Set<String>? favoriteExerciseIds,
    List<LoggedSet>? loggedSets,
    List<WorkoutHistoryEntry>? workoutHistory,
    List<LoggedMealEntry>? todayMeals,
    int? waterMlToday,
    int? stepsToday,
    int? stepGoal,
    List<double>? weightHistoryKg,
    List<FitnessChallenge>? challenges,
    int? lastPerceivedFatigue,
  }) {
    return AppState(
      user: clearUser ? null : (user ?? this.user),
      assessment: assessment ?? this.assessment,
      activeEnvironment: activeEnvironment ?? this.activeEnvironment,
      exercises: exercises ?? this.exercises,
      favoriteExerciseIds: favoriteExerciseIds ?? this.favoriteExerciseIds,
      loggedSets: loggedSets ?? this.loggedSets,
      workoutHistory: workoutHistory ?? this.workoutHistory,
      todayMeals: todayMeals ?? this.todayMeals,
      waterMlToday: waterMlToday ?? this.waterMlToday,
      stepsToday: stepsToday ?? this.stepsToday,
      stepGoal: stepGoal ?? this.stepGoal,
      weightHistoryKg: weightHistoryKg ?? this.weightHistoryKg,
      challenges: challenges ?? this.challenges,
      lastPerceivedFatigue: lastPerceivedFatigue ?? this.lastPerceivedFatigue,
    );
  }
}

class AppController extends StateNotifier<AppState> {
  final FitLifeRepository _repo;

  AppController(this._repo)
      : super(
          AppState(
            exercises: FitLifeRepository.demoExercises,
            challenges: FitLifeRepository.demoChallenges,
            workoutHistory: [
              WorkoutHistoryEntry(
                id: 'hist-1',
                title: 'Starter Home Full Body (Demo)',
                environment: WorkoutEnvironment.home,
                durationSec: 920,
                totalSets: 9,
                estimatedCalories: 112,
                completedAt: DateTime.now().subtract(const Duration(days: 1)),
              ),
            ],
            todayMeals: const [
              LoggedMealEntry(
                id: 'ml-1',
                mealType: 'breakfast',
                foodName: 'Vegetable Poha',
                servings: 1,
                caloriesKcal: 250,
                proteinG: 5.2,
                carbsG: 45,
                fatG: 5.5,
                fiberG: 3,
              ),
            ],
          ),
        );

  Future<void> refreshCatalog() async {
    final loaded = await _repo.fetchExercises();
    state = state.copyWith(exercises: loaded);
  }

  void signInDemo({required String name, required String email, bool completedOnboarding = false}) {
    state = state.copyWith(
      user: UserProfile(
        id: 'local-demo-user',
        fullName: name,
        email: email,
        onboardingCompleted: completedOnboarding,
      ),
    );
  }

  void signOut() {
    state = state.copyWith(clearUser: true);
  }

  void saveAssessment(FitnessAssessment assessment) {
    final env = assessment.preferredLocation == WorkoutEnvironment.gym
        ? WorkoutEnvironment.gym
        : WorkoutEnvironment.home;
    state = state.copyWith(
      assessment: assessment,
      activeEnvironment: env,
      user: state.user?.copyWith(onboardingCompleted: true),
      weightHistoryKg: [...state.weightHistoryKg, assessment.currentWeightKg],
    );
  }

  void toggleEnvironment(WorkoutEnvironment env) {
    state = state.copyWith(activeEnvironment: env);
  }

  void setLanguage(String code) {
    if (state.user == null) return;
    state = state.copyWith(user: state.user!.copyWith(preferredLanguage: code));
  }

  void toggleTheme() {
    if (state.user == null) return;
    state = state.copyWith(
      user: state.user!.copyWith(isDarkMode: !state.user!.isDarkMode),
    );
  }

  void toggleFavorite(String exerciseId) {
    final next = {...state.favoriteExerciseIds};
    if (next.contains(exerciseId)) {
      next.remove(exerciseId);
    } else {
      next.add(exerciseId);
    }
    state = state.copyWith(favoriteExerciseIds: next);
  }

  void addWater(int ml) {
    state = state.copyWith(waterMlToday: state.waterMlToday + ml);
  }

  void updateSteps(int steps) {
    state = state.copyWith(stepsToday: steps);
  }

  void setStepGoal(int goal) {
    state = state.copyWith(stepGoal: goal);
  }

  void logWeight(double kg) {
    state = state.copyWith(weightHistoryKg: [...state.weightHistoryKg, kg]);
  }

  void addMealEntry(LoggedMealEntry entry) {
    state = state.copyWith(todayMeals: [...state.todayMeals, entry]);
  }

  void logSet(LoggedSet set) {
    state = state.copyWith(loggedSets: [...state.loggedSets, set]);
  }

  void completeWorkoutSession(WorkoutHistoryEntry entry, {int fatigue = 2}) {
    state = state.copyWith(
      workoutHistory: [entry, ...state.workoutHistory],
      lastPerceivedFatigue: fatigue,
    );
  }

  void joinChallenge(String challengeId) {
    state = state.copyWith(
      challenges: state.challenges
          .map((c) => c.id == challengeId
              ? FitnessChallenge(
                  id: c.id,
                  title: c.title,
                  durationDays: c.durationDays,
                  badgeName: c.badgeName,
                  taskSummary: c.taskSummary,
                  completedDays: c.completedDays,
                  isJoined: true,
                )
              : c)
          .toList(),
    );
  }
}

final appControllerProvider = StateNotifierProvider<AppController, AppState>((ref) {
  return AppController(ref.read(repositoryProvider));
});
