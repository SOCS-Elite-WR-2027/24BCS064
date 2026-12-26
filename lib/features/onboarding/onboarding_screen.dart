import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_logo.dart';
import '../../state/app_state.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.badge,
    required this.title,
    required this.description,
    required this.highlights,
  });

  final IconData icon;
  final String badge;
  final String title;
  final String description;
  final List<String> highlights;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      icon: Icons.fact_check_outlined,
      badge: 'STEP-BY-STEP INSPECTION',
      title: 'Inspect Every Critical Area',
      description:
          'Follow guided checklists for exterior, interior, engine, mechanical systems, and tyres before you commit to buying.',
      highlights: [
        'Mark each item as Good, Needs Attention, or Damaged',
        'Attach inspection notes and vehicle photographs',
      ],
    ),
    _OnboardingSlide(
      icon: Icons.car_crash_outlined,
      badge: 'HIDDEN DAMAGE CHECKS',
      title: 'Spot Accident & Flood Signs',
      description:
          'Check for repainting, replaced panels, welding marks, moisture, rust, and odometer inconsistencies early.',
      highlights: [
        'Separates automated observations from confirmed checks',
        'Never flags tampering without supporting records',
      ],
    ),
    _OnboardingSlide(
      icon: Icons.description_outlined,
      badge: 'DOCUMENT VERIFICATION',
      title: 'Review Paperwork & History',
      description:
          'Organize RC, Insurance, PUC, VIN, ownership, and service history records in one protected workspace.',
      highlights: [
        'Clearly warns when official registry lookup is unavailable',
        'Helps catch missing or expired documents fast',
      ],
    ),
    _OnboardingSlide(
      icon: Icons.verified_outlined,
      badge: 'CONFIDENT DECISIONS',
      title: 'Score, Estimate & Report',
      description:
          'Get a transparent 0-100 health score, indicative repair cost range, buying verdict, and branded PDF report.',
      highlights: [
        'Missing inspections never count as passed checks',
        'Actionable verdict: Recommended, Repair First, or Avoid',
      ],
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.appState.completeOnboarding();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _controller.previousPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _slides.length - 1;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              Row(
                children: [
                  const BrandLogo(size: 36, showSubtitle: true),
                  const Spacer(),
                  IconButton(
                    tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
                    icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                    onPressed: () {
                      widget.appState.setThemeMode(
                        isDark ? ThemeMode.light : ThemeMode.dark,
                      );
                    },
                  ),
                  TextButton(
                    onPressed: widget.appState.completeOnboarding,
                    child: const Text('Skip'),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 112,
                              height: 112,
                              decoration: BoxDecoration(
                                color: AppColors.navy.withValues(alpha: isDark ? 0.65 : 0.08),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.orange,
                                  width: 2.5,
                                ),
                              ),
                              child: Icon(
                                slide.icon,
                                size: 52,
                                color: AppColors.orange,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.orange.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                slide.badge,
                                style: const TextStyle(
                                  color: AppColors.orangeDark,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: Text(
                                slide.description,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    children: [
                                      for (final point in slide.highlights)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 5),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Icon(
                                                Icons.check_circle_outline,
                                                color: AppColors.good,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  point,
                                                  style: Theme.of(context).textTheme.bodySmall,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.orange : AppColors.uninspected.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (_currentPage > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousPage,
                        child: const Text('Back'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _nextPage,
                      child: Text(isLast ? 'Get Started' : 'Next'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                AppConstants.appTitle,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.uninspected,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
