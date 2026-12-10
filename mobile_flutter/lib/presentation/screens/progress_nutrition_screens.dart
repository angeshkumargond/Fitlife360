import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/fitness_models.dart';
import '../providers/app_providers.dart';

class ProgressHubScreen extends ConsumerStatefulWidget {
  const ProgressHubScreen({super.key});

  @override
  ConsumerState<ProgressHubScreen> createState() => _ProgressHubScreenState();
}

class _ProgressHubScreenState extends ConsumerState<ProgressHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _foodSearch = '';
  String _selectedMealType = 'lunch';
  bool _healthConnectLinked = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress, Nutrition & Steps'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryAccent,
          tabs: const [
            Tab(text: 'Progress'),
            Tab(text: 'Indian Diet'),
            Tab(text: 'Steps & Activity'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProgressTab(),
          _buildNutritionTab(),
          _buildStepsTab(),
        ],
      ),
    );
  }

  Widget _buildProgressTab() {
    final state = ref.watch(appControllerProvider);
    final weights = state.weightHistoryKg;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Weight Trend (kg)',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {
                        final latest = weights.isNotEmpty ? weights.last : 70.0;
                        ref
                            .read(appControllerProvider.notifier)
                            .logWeight(double.parse((latest - 0.2).toStringAsFixed(1)));
                      },
                      child: const Text('+ Log Weight'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 170,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          isCurved: true,
                          color: AppColors.primaryAccent,
                          barWidth: 3,
                          spots: weights
                              .asMap()
                              .entries
                              .map((e) => FlSpot(e.key.toDouble(), e.value))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Note: Daily weight fluctuates naturally due to hydration. Calorie and weight projections are estimates.',
                  style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Workout History',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...state.workoutHistory.map(
          (h) => Card(
            child: ListTile(
              leading: Icon(
                h.stoppedEarly ? Icons.pause_circle_outline : Icons.check_circle_rounded,
                color: h.stoppedEarly ? AppColors.highlight : AppColors.primaryAccent,
              ),
              title: Text(h.title),
              subtitle: Text(
                '${h.totalSets} sets • ${h.durationSec ~/ 60}m • ~${h.estimatedCalories.round()} kcal (est.)',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNutritionTab() {
    final state = ref.watch(appControllerProvider);
    final foods = ref.read(repositoryProvider).fetchIndianFoods().where(
          (f) =>
              _foodSearch.isEmpty ||
              f.name.toLowerCase().contains(_foodSearch.toLowerCase()) ||
              f.nameHi.contains(_foodSearch),
        );

    final totalCal = state.todayMeals.fold<double>(0, (s, m) => s + m.caloriesKcal);
    final totalProtein = state.todayMeals.fold<double>(0, (s, m) => s + m.proteinG);
    final totalCarbs = state.todayMeals.fold<double>(0, (s, m) => s + m.carbsG);
    final totalFat = state.todayMeals.fold<double>(0, (s, m) => s + m.fatG);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today: ${totalCal.round()} kcal (Ref. Estimate)',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.highlight,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Protein: ${totalProtein.toStringAsFixed(1)}g • Carbs: ${totalCarbs.toStringAsFixed(1)}g • Fat: ${totalFat.toStringAsFixed(1)}g',
                  style: const TextStyle(fontSize: 13, color: AppColors.secondaryText),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('AI Food Photo Analysis'),
                        content: const Text(
                          'Upload a meal photo to Supabase Edge Function /ai-food-estimate. Results are always flagged as AI estimates so you can review and edit portions before logging.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Analyze Food Photo (Est.)'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: _selectedMealType,
          decoration: const InputDecoration(labelText: 'Log To Meal'),
          items: const [
            DropdownMenuItem(value: 'breakfast', child: Text('Breakfast')),
            DropdownMenuItem(value: 'lunch', child: Text('Lunch')),
            DropdownMenuItem(value: 'evening_snack', child: Text('Evening Snacks')),
            DropdownMenuItem(value: 'dinner', child: Text('Dinner')),
          ],
          onChanged: (v) => setState(() => _selectedMealType = v ?? 'lunch'),
        ),
        const SizedBox(height: 10),
        TextField(
          onChanged: (v) => setState(() => _foodSearch = v),
          decoration: const InputDecoration(
            hintText: 'Search Indian foods (Roti, Dal, Paneer, Poha, Idli...)',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        ...foods.map(
          (f) => Card(
            child: ListTile(
              title: Text('${f.name} (${f.nameHi})'),
              subtitle: Text(
                '${f.servingLabel} • ${f.caloriesKcal.round()} kcal • P ${f.proteinG}g / C ${f.carbsG}g / F ${f.fatG}g',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.add_circle_rounded, color: AppColors.primaryAccent),
                onPressed: () {
                  ref.read(appControllerProvider.notifier).addMealEntry(
                        LoggedMealEntry(
                          id: 'ml-${DateTime.now().millisecondsSinceEpoch}',
                          mealType: _selectedMealType,
                          foodName: f.name,
                          servings: 1,
                          caloriesKcal: f.caloriesKcal,
                          proteinG: f.proteinG,
                          carbsG: f.carbsG,
                          fatG: f.fatG,
                          fiberG: f.fiberG,
                        ),
                      );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Added ${f.name} to $_selectedMealType')),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepsTab() {
    final state = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);
    final pct = (state.stepsToday / state.stepGoal).clamp(0.0, 1.0);
    final distKm = (state.stepsToday * 0.00075).toStringAsFixed(2);
    final estCal = (state.stepsToday * 0.04).round();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Daily Steps',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Chip(
                      label: Text(_healthConnectLinked ? 'Health Connect' : 'Estimated'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${state.stepsToday} / ${state.stepGoal}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondaryAccent,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: pct, minHeight: 10),
                const SizedBox(height: 10),
                Text('Distance: ~$distKm km • Est. Burn: ~$estCal kcal'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [3000, 5000, 8000, 10000]
                      .map(
                        (g) => ChoiceChip(
                          label: Text('${g ~/ 1000}k goal'),
                          selected: state.stepGoal == g,
                          onSelected: (_) => ctrl.setStepGoal(g),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => ctrl.updateSteps(state.stepsToday + 500),
                  child: const Text('+ Log 500 Walking Steps'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: SwitchListTile(
            title: const Text('Android Health Connect / Apple HealthKit'),
            subtitle: const Text(
              'Request explicit OS permission before reading or writing step and activity data.',
            ),
            value: _healthConnectLinked,
            onChanged: (v) => setState(() => _healthConnectLinked = v),
          ),
        ),
      ],
    );
  }
}
