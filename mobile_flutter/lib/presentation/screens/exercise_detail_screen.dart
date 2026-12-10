import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/fitness_models.dart';
import '../providers/app_providers.dart';

class ExerciseDetailScreen extends ConsumerStatefulWidget {
  final Exercise exercise;

  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  ConsumerState<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends ConsumerState<ExerciseDetailScreen> {
  MediaStyle _style = MediaStyle.character3d;
  String _characterGender = 'male';
  String _angle = 'front';
  bool _slowMotion = false;

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    final state = ref.watch(appControllerProvider);
    final isFav = state.favoriteExerciseIds.contains(ex.id);

    final matchingMedia = ex.mediaAssets.where((m) => m.style == _style).toList();
    final hasVerifiedAsset = matchingMedia.any((m) => m.isAvailable);

    return Scaffold(
      appBar: AppBar(
        title: Text(ex.name),
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isFav ? AppColors.highlight : null,
            ),
            onPressed: () =>
                ref.read(appControllerProvider.notifier).toggleFavorite(ex.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 3-Style Demonstration Stage
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<MediaStyle>(
                    segments: const [
                      ButtonSegment(value: MediaStyle.realHuman, label: Text('Human Video')),
                      ButtonSegment(value: MediaStyle.character3d, label: Text('3D Character')),
                      ButtonSegment(value: MediaStyle.muscleHighlight, label: Text('Muscles')),
                    ],
                    selected: {_style},
                    onSelectionChanged: (s) => setState(() => _style = s.first),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 190,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.primaryBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                    ),
                    child: hasVerifiedAsset
                        ? Center(
                            child: Text(
                              'Ready to stream verified ${_style.name} asset ($_characterGender • $_angle)',
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _style == MediaStyle.character3d
                                      ? Icons.view_in_ar_rounded
                                      : _style == MediaStyle.muscleHighlight
                                          ? Icons.accessibility_new_rounded
                                          : Icons.ondemand_video_rounded,
                                  size: 42,
                                  color: AppColors.primaryAccent,
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Approved Demonstration Pending',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Anatomical/3D asset not yet uploaded by Admin. Follow the verified step-by-step form cues below.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        label: const Text('Male 3D'),
                        selected: _characterGender == 'male',
                        onSelected: (_) => setState(() => _characterGender = 'male'),
                      ),
                      ChoiceChip(
                        label: const Text('Female 3D'),
                        selected: _characterGender == 'female',
                        onSelected: (_) => setState(() => _characterGender = 'female'),
                      ),
                      ChoiceChip(
                        label: const Text('Front'),
                        selected: _angle == 'front',
                        onSelected: (_) => setState(() => _angle = 'front'),
                      ),
                      ChoiceChip(
                        label: const Text('Side'),
                        selected: _angle == 'side',
                        onSelected: (_) => setState(() => _angle = 'side'),
                      ),
                      FilterChip(
                        label: const Text('0.5x Slow-Mo'),
                        selected: _slowMotion,
                        onSelected: (v) => setState(() => _slowMotion = v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Summary Stats
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ex.description),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Chip(label: Text('Target: ${ex.primaryMuscle}')),
                      Chip(label: Text('${ex.defaultSets} sets × ${ex.defaultReps}')),
                      Chip(label: Text('Rest: ${ex.restDurationSec}s')),
                      Chip(label: Text('Level: ${ex.difficulty.name}')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          _SectionCard(title: 'Step-by-Step Instructions', items: ex.instructions),
          _SectionCard(title: 'Correct Form & Breathing', items: [
            ...ex.correctFormCues,
            'Breathing: ${ex.breathingTechnique}',
          ]),
          _SectionCard(title: 'Common Mistakes to Avoid', items: ex.commonMistakes),
          if (ex.contraindications.isNotEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.health_and_safety_rounded, color: AppColors.highlight),
                title: const Text('Safety & Cautions'),
                subtitle: Text(ex.contraindications),
              ),
            ),
          if (ex.alternatives.isNotEmpty)
            _SectionCard(title: 'Alternative Exercises', items: ex.alternatives),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => context.push('/active-workout', extra: [ex]),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start This Exercise'),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<String> items;

  const _SectionCard({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            ...items.asMap().entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• ${e.value}', style: const TextStyle(fontSize: 13)),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
