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
                          icon: _AnimatedNavIcon(
                            icon: Icons.home_outlined,
                            selectedIcon: Icons.home_rounded,
                            selected: selectedIndex == 0,
                          ),
                          label: _AnimatedRailLabel(
                            label: l10n.navHome,
                            selected: selectedIndex == 0,
                          ),
                        ),
                        NavigationRailDestination(
                          icon: _AnimatedNavIcon(
                            icon: Icons.menu_book_outlined,
                            selectedIcon: Icons.menu_book_rounded,
                            selected: selectedIndex == 1,
                          ),
                          label: _AnimatedRailLabel(
                            label: l10n.navCourses,
                            selected: selectedIndex == 1,
                          ),
                        ),
                        NavigationRailDestination(
                          icon: _AnimatedNavIcon(
                            icon: Icons.style_outlined,
                            selectedIcon: Icons.style_rounded,
                            selected: selectedIndex == 2,
                          ),
                          label: _AnimatedRailLabel(
                            label: l10n.navCards,
                            selected: selectedIndex == 2,
                          ),
                        ),
                        NavigationRailDestination(
                          icon: _AnimatedNavIcon(
                            icon: Icons.person_outline_rounded,
                            selectedIcon: Icons.person_rounded,
                            selected: selectedIndex == 3,
                          ),
                          label: _AnimatedRailLabel(
                            label: l10n.navProfile,
                            selected: selectedIndex == 3,
                          ),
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
                          icon: _AnimatedNavIcon(
                            icon: Icons.home_outlined,
                            selectedIcon: Icons.home_rounded,
                            selected: selectedIndex == 0,
                          ),
                          label: l10n.navHome,
                        ),
                        NavigationDestination(
                          icon: _AnimatedNavIcon(
                            icon: Icons.menu_book_outlined,
                            selectedIcon: Icons.menu_book_rounded,
                            selected: selectedIndex == 1,
                          ),
                          label: l10n.navCourses,
                        ),
                        NavigationDestination(
                          icon: _AnimatedNavIcon(
                            icon: Icons.style_outlined,
                            selectedIcon: Icons.style_rounded,
                            selected: selectedIndex == 2,
                          ),
                          label: l10n.navCards,
                        ),
                        NavigationDestination(
                          icon: _AnimatedNavIcon(
                            icon: Icons.person_outline_rounded,
                            selectedIcon: Icons.person_rounded,
                            selected: selectedIndex == 3,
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

/// Keeps all tab subtrees permanently mounted inside a [Stack] so BLoCs,
/// state, and scroll positions survive tab switches while animating fade +
/// gentle horizontal slide without rebuilding tabs.
class _AnimatedTabHost extends StatelessWidget {
  const _AnimatedTabHost({
    required this.selectedIndex,
    required this.children,
  });

  final int selectedIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final reduce = AppMotion.reduceMotion(context);
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (var i = 0; i < children.length; i++)
            _AnimatedTabPane(
              key: ValueKey<int>(i),
              isActive: i == selectedIndex,
              slideOffset: reduce
                  ? Offset.zero
                  : Offset(
                      i == selectedIndex
                          ? 0.0
                          : (i < selectedIndex ? -0.025 : 0.025),
                      0,
                    ),
              child: children[i],
            ),
        ],
      ),
    );
  }
}

class _AnimatedTabPane extends StatelessWidget {
  const _AnimatedTabPane({
    super.key,
    required this.isActive,
    required this.slideOffset,
    required this.child,
  });

  final bool isActive;
  final Offset slideOffset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !isActive,
        child: ExcludeSemantics(
          excluding: !isActive,
          child: AnimatedOpacity(
            opacity: isActive ? 1.0 : 0.0,
            duration: AppMotion.resolve(context, AppMotion.stateSwitch),
            curve: AppMotion.curve,
            child: AnimatedSlide(
              offset: slideOffset,
              duration: AppMotion.resolve(context, AppMotion.standard),
              curve: AppMotion.curve,
              child: TickerMode(
                enabled: isActive,
                child: FocusScope(
                  canRequestFocus: isActive,
                  skipTraversal: !isActive,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedNavIcon extends StatelessWidget {
  const _AnimatedNavIcon({
    required this.icon,
    required this.selectedIcon,
    required this.selected,
  });

  final IconData icon;
  final IconData selectedIcon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.08 : 1.0,
      duration: AppMotion.resolve(context, AppMotion.fast),
      curve: AppMotion.curve,
      child: AppAnimatedSwitch(
        duration: AppMotion.quick,
        scaleBegin: 0.85,
        child: Icon(
          selected ? selectedIcon : icon,
          key: ValueKey<bool>(selected),
        ),
      ),
    );
  }
}

class _AnimatedRailLabel extends StatelessWidget {
  const _AnimatedRailLabel({
    required this.label,
    required this.selected,
  });

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedStyle = theme.navigationRailTheme.selectedLabelTextStyle ??
        theme.textTheme.labelMedium;
    final unselectedStyle =
        theme.navigationRailTheme.unselectedLabelTextStyle ??
            theme.textTheme.labelMedium;
    return AnimatedDefaultTextStyle(
      duration: AppMotion.resolve(context, AppMotion.fast),
      curve: AppMotion.curve,
      style: (selected ? selectedStyle : unselectedStyle) ?? const TextStyle(),
      child: Text(label),
    );
  }
}
