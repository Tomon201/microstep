import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../settings/presentation/bloc/settings_event.dart';

/// 3-slide Onboarding screen styled after the v11 `photo_9` left mockup:
/// - Soft organic corner accents in both Light & Dark themes.
/// - Top bar with MicroStep badge and pill-styled Skip button.
/// - Swipeable PageView with language/microlearning badges & illustration card.
/// - Pill page indicators + full-width rounded Start / Next CTA.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _completeOnboarding() {
    context.read<SettingsBloc>().add(const SettingsOnboardingCompleted());
  }

  void _nextSlide() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    final slides = [
      _OnboardingSlideData(
        icon: Icons.menu_book_rounded,
        accentColor: theme.colorScheme.primary,
        secondaryIcon: Icons.timer_outlined,
        badges: const ['EN', 'KZ', 'RU'],
        title: l10n.onboardingSlide1Title,
        subtitle: l10n.onboardingSlide1Subtitle,
      ),
      _OnboardingSlideData(
        icon: Icons.style_rounded,
        accentColor: colors.warningAmber,
        secondaryIcon: Icons.translate_rounded,
        badges: ['Quizlet', l10n.onboardingModesBadge],
        title: l10n.onboardingSlide2Title,
        subtitle: l10n.onboardingSlide2Subtitle,
      ),
      _OnboardingSlideData(
        icon: Icons.auto_awesome_rounded,
        accentColor: theme.colorScheme.primary,
        secondaryIcon: Icons.local_fire_department_rounded,
        badges: const ['AI', 'Heatmap'],
        title: l10n.onboardingSlide3Title,
        subtitle: l10n.onboardingSlide3Subtitle,
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -50,
            right: -40,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -50,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.menu_book_rounded,
                            size: 24,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            l10n.appTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const Spacer(),
                          FilledButton.tonal(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            onPressed: _completeOnboarding,
                            child: Text(l10n.onboardingSkip),
                          ),
                        ],
                      ),
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: slides.length,
                          onPageChanged: (idx) =>
                              setState(() => _currentPage = idx),
                          itemBuilder: (context, index) =>
                              _OnboardingSlideCard(data: slides[index]),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          slides.length,
                          (index) {
                            final isActive = index == _currentPage;
                            return AnimatedContainer(
                              duration: AppMotion.resolve(
                                context,
                                AppMotion.standard,
                              ),
                              curve: AppMotion.curve,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: isActive ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? theme.colorScheme.primary
                                    : colors.cardBorder,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 22),
                      PressableScale(
                        enableHaptics: true,
                        child: FilledButton(
                          onPressed: _nextSlide,
                          child: AnimatedSwitcher(
                            duration: AppMotion.resolve(context, AppMotion.fast),
                            child: Row(
                              key: ValueKey<bool>(
                                _currentPage == slides.length - 1,
                              ),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _currentPage == slides.length - 1
                                      ? l10n.onboardingStartButton
                                      : l10n.commonNext,
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward_rounded, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.icon,
    required this.accentColor,
    required this.secondaryIcon,
    required this.badges,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color accentColor;
  final IconData secondaryIcon;
  final List<String> badges;
  final String title;
  final String subtitle;
}

class _OnboardingSlideCard extends StatelessWidget {
  const _OnboardingSlideCard({required this.data});

  final _OnboardingSlideData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 28,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        data.accentColor.withValues(alpha: 0.14),
                        colors.surfaceMuted,
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: List.generate(data.badges.length, (idx) {
                          final b = data.badges[idx];
                          final chipColor = idx == 0
                              ? theme.colorScheme.primary
                              : idx == 1
                                  ? theme.colorScheme.surface
                                  : colors.warningAmber;
                          final chipTextColor = idx == 0
                              ? theme.colorScheme.onPrimary
                              : idx == 1
                                  ? theme.colorScheme.onSurface
                                  : theme.colorScheme.onSecondary;

                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: chipColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              b,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: chipTextColor,
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 22),
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              color: data.accentColor.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              data.icon,
                              color: data.accentColor,
                              size: 44,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              data.secondaryIcon,
                              size: 20,
                              color: colors.warningAmber,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  data.subtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
