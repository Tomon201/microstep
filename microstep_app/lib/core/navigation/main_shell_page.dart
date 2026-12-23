import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

/// Adaptive 3-tab root shell:
/// - Mobile (`< 800px`): floating rounded pill bar with elevated circular
///   centered Profile button (`Курсы` — `Профиль` — `Карточки`).
/// - Web / Desktop (`>= 800px`): `NavigationRail` with the same 3 destinations.
class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  static const List<Widget> _pages = [
    HomeDashboardPage(),
    ProfilePage(),
    FoldersPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isWide = AdaptiveBreakpoints.isWide(context);

    return BlocProvider<ProfileBloc>(
      create: (_) => sl<ProfileBloc>()..add(const ProfileDashboardRequested()),
      child: BlocBuilder<NavigationCubit, NavigationState>(
        builder: (context, navState) {
          final selectedIndex = navState.selectedIndex.clamp(0, _pages.length - 1);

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
                          icon: const Icon(Icons.menu_book_outlined),
                          selectedIcon: const _AnimatedSelectedNavIcon(
                            icon: Icons.menu_book_rounded,
                          ),
                          label: Text(l10n.navCourses),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.person_outline_rounded),
                          selectedIcon: const _AnimatedSelectedNavIcon(
                            icon: Icons.person_rounded,
                          ),
                          label: Text(l10n.navProfile),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.style_outlined),
                          selectedIcon: const _AnimatedSelectedNavIcon(
                            icon: Icons.style_rounded,
                          ),
                          label: Text(l10n.navCards),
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
            extendBody: true,
            body: _AnimatedTabHost(
              selectedIndex: selectedIndex,
              children: _pages,
            ),
            bottomNavigationBar: navState.isShellNavigationVisible
                ? _FloatingPillBottomBar(
                    selectedIndex: selectedIndex,
                    onSelectIndex: (idx) {
                      if (idx != selectedIndex) {
                        HapticFeedback.selectionClick();
                      }
                      context.read<NavigationCubit>().selectIndex(idx);
                    },
                  )
                : null,
          );
        },
      ),
    );
  }
}

class _FloatingPillBottomBar extends StatelessWidget {
  const _FloatingPillBottomBar({
    required this.selectedIndex,
    required this.onSelectIndex,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final isDark = theme.brightness == Brightness.dark;
    final profileSelected = selectedIndex == 1;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: SizedBox(
          height: 76,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Container(
                height: 64,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: colors.cardBorder, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _NavBarItem(
                        icon: selectedIndex == 0
                            ? Icons.menu_book_rounded
                            : Icons.menu_book_outlined,
                        label: l10n.navCourses,
                        selected: selectedIndex == 0,
                        onTap: () => onSelectIndex(0),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => onSelectIndex(1),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 7),
                              child: Text(
                                l10n.navProfile,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 11,
                                  fontWeight: profileSelected
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: profileSelected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.onSurface
                                          .withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: _NavBarItem(
                        icon: selectedIndex == 2
                            ? Icons.style_rounded
                            : Icons.style_outlined,
                        label: l10n.navCards,
                        selected: selectedIndex == 2,
                        onTap: () => onSelectIndex(2),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                child: PressableScale(
                  pressedScale: 0.92,
                  enableHaptics: true,
                  child: GestureDetector(
                    onTap: () => onSelectIndex(1),
                    child: AnimatedContainer(
                      duration: AppMotion.resolve(context, AppMotion.standard),
                      curve: AppMotion.curve,
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.scaffoldBackgroundColor,
                          width: 3.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withValues(
                              alpha: profileSelected ? 0.42 : 0.28,
                            ),
                            blurRadius: profileSelected ? 16 : 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        profileSelected
                            ? Icons.person_rounded
                            : Icons.person_outline_rounded,
                        size: 26,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            scale: selected ? 1.08 : 1.0,
            duration: AppMotion.resolve(context, AppMotion.fast),
            curve: AppMotion.curve,
            child: Icon(icon, size: 23, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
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
