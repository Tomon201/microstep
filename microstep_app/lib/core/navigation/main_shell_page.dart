import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/courses/presentation/pages/courses_feed_page.dart';
import '../../features/courses/presentation/pages/home_dashboard_page.dart';
import '../../features/profile/presentation/bloc/profile/profile_bloc.dart';
import '../../features/profile/presentation/bloc/profile/profile_event.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/quizlet/presentation/pages/folders_page.dart';
import '../../l10n/app_localizations.dart';
import '../di/injection_container.dart';
import '../theme/app_colors.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/app_motion.dart';
import 'navigation_cubit.dart';

/// Adaptive 4-tab root shell:
/// - Mobile (`< 800px`): Material 3 `NavigationBar` (Главная, Курсы, Карточки, Профиль).
/// - Web / Desktop (`>= 800px`): `NavigationRail` with the same 4 destinations.
class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  static const List<Widget> _pages = [
    HomeDashboardPage(),
    CoursesFeedPage(),
    FoldersPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isWide = AdaptiveBreakpoints.isWide(context);

    return BlocProvider<ProfileBloc>(
      create: (_) => sl<ProfileBloc>()..add(const ProfileDashboardRequested()),
      child: BlocBuilder<NavigationCubit, NavigationState>(
        builder: (context, navState) {
          final selectedIndex = navState.selectedIndex;

          if (isWide) {
            return Scaffold(
              body: Row(
                children: [
                  if (navState.isShellNavigationVisible) ...[
                    NavigationRail(
                      selectedIndex: selectedIndex,
                      labelType: NavigationRailLabelType.all,
                      onDestinationSelected: (idx) {
                        if (idx != selectedIndex) {
                          HapticFeedback.selectionClick();
                        }
                        context.read<NavigationCubit>().selectIndex(idx);
                      },
                      destinations: [
                        NavigationRailDestination(
                          icon: const Icon(Icons.home_outlined),
                          selectedIcon: const _AnimatedSelectedNavIcon(
                            icon: Icons.home_rounded,
                          ),
                          label: Text(l10n.navHome),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.menu_book_outlined),
                          selectedIcon: const _AnimatedSelectedNavIcon(
                            icon: Icons.menu_book_rounded,
                          ),
                          label: Text(l10n.navCourses),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.style_outlined),
                          selectedIcon: const _AnimatedSelectedNavIcon(
                            icon: Icons.style_rounded,
                          ),
                          label: Text(l10n.navCards),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.person_outline_rounded),
                          selectedIcon: const _AnimatedSelectedNavIcon(
                            icon: Icons.person_rounded,
                          ),
                          label: Text(l10n.navProfile),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1, thickness: 1),
                  ],
                  Expanded(
                    child: _AnimatedTabHost(
                      selectedIndex: selectedIndex,
                      children: _pages,
                    ),
                  ),
                ],
              ),
            );
          }

          return Scaffold(
            body: _AnimatedTabHost(
              selectedIndex: selectedIndex,
              children: _pages,
            ),
            bottomNavigationBar: navState.isShellNavigationVisible
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: context.microstepColors.cardBorder
                              .withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                    child: NavigationBar(
                      selectedIndex: selectedIndex,
                      onDestinationSelected: (idx) {
                        if (idx != selectedIndex) {
                          HapticFeedback.selectionClick();
                        }
                        context.read<NavigationCubit>().selectIndex(idx);
                      },
                      destinations: [
                        NavigationDestination(
                          icon: const Icon(Icons.home_outlined),
                          selectedIcon: const _AnimatedSelectedNavIcon(
                            icon: Icons.home_rounded,
                          ),
                          label: l10n.navHome,
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.menu_book_outlined),
                          selectedIcon: const _AnimatedSelectedNavIcon(
                            icon: Icons.menu_book_rounded,
                          ),
                          label: l10n.navCourses,
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.style_outlined),
                          selectedIcon: const _AnimatedSelectedNavIcon(
                            icon: Icons.style_rounded,
                          ),
                          label: l10n.navCards,
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.person_outline_rounded),
                          selectedIcon: const _AnimatedSelectedNavIcon(
                            icon: Icons.person_rounded,
                          ),
                          label: l10n.navProfile,
                        ),
                      ],
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }
}

class _AnimatedTabHost extends StatelessWidget {
  const _AnimatedTabHost({
    required this.selectedIndex,
    required this.children,
  });

  final int selectedIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(selectedIndex),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: AppMotion.resolve(context, AppMotion.pageTransition),
      curve: AppMotion.curve,
      child: IndexedStack(index: selectedIndex, children: children),
      builder: (context, t, child) {
        final dy = (1.0 - t) * 14.0;
        final scale = 0.985 + (0.015 * t);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.topCenter,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedSelectedNavIcon extends StatelessWidget {
  const _AnimatedSelectedNavIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.76, end: 1.0),
      duration: AppMotion.resolve(context, AppMotion.standard),
      curve: AppMotion.curve,
      child: Icon(icon),
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
    );
  }
}
