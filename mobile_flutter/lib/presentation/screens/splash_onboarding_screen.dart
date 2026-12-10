import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;
  String _selectedLang = 'en';

  final List<({String title, String body, IconData icon, Color color})> _slides = const [
    (
      title: 'Home + Gym in One Ecosystem',
      body:
          'Switch seamlessly between zero-equipment Home workouts and full Gym strength logs in one tap.',
      icon: Icons.fitness_center_rounded,
      color: AppColors.primaryAccent,
    ),
    (
      title: '3D & Trainer Form Guidance',
      body:
          'Watch real trainer views, 3D animated characters, and muscle highlights with clear beginner form cues.',
      icon: Icons.view_in_ar_rounded,
      color: AppColors.secondaryAccent,
    ),
    (
      title: 'AI Coach & Indian Nutrition',
      body:
          'Get safe adaptive workout guidance plus Roti, Dal, Paneer, Poha, and Idli macro tracking.',
      icon: Icons.auto_awesome_rounded,
      color: AppColors.highlight,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations(_selectedLang);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.t('app_name'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryAccent,
                    ),
                  ),
                  DropdownButton<String>(
                    value: _selectedLang,
                    dropdownColor: AppColors.secondaryBg,
                    underline: const SizedBox.shrink(),
                    items: AppLocalizations.supportedLanguages
                        .where((l) => l.isLaunchReady)
                        .map(
                          (l) => DropdownMenuItem(
                            value: l.code,
                            child: Text(l.nativeLabel, style: const TextStyle(fontSize: 13)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedLang = v);
                    },
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, idx) {
                    final s = _slides[idx];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            color: s.color.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(s.icon, size: 54, color: s.color),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          s.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.body,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.secondaryText,
                            height: 1.5,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _page == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _page == i
                          ? AppColors.primaryAccent
                          : Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_page < _slides.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      );
                    } else {
                      context.go('/auth');
                    }
                  },
                  child: Text(_page < _slides.length - 1 ? 'Next' : 'Get Started'),
                ),
              ),
              TextButton(
                onPressed: () => context.go('/auth'),
                child: const Text('Skip to Sign In'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
