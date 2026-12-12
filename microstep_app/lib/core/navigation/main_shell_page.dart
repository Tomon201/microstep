import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/courses/presentation/pages/courses_feed_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/quizlet/presentation/pages/folders_page.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/adaptive_scaffold.dart';
import 'navigation_cubit.dart';

/// Adaptive root shell (Plan v9 section 2):
/// - Mobile: `BottomNavigationBar` with 3 tabs («Курсы» — «Профиль» — «Папки»),
///   with Profile visually highlighted in the center.
/// - Web / Desktop (`>= 800px`): `NavigationRail` with the same 3 destinations.
class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  static const List<Widget> _pages = [
    CoursesFeedPage(),
    ProfilePage(),
    FoldersPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isWide = AdaptiveBreakpoints.isWide(context);

    return BlocBuilder<NavigationCubit, NavigationState>(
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
                    onDestinationSelected: (idx) =>
                        context.read<NavigationCubit>().selectIndex(idx),
                    destinations: [
                      NavigationRailDestination(
                        icon: const Icon(Icons.menu_book_outlined),
                        selectedIcon: const Icon(Icons.menu_book_rounded),
                        label: Text(l10n.navCourses),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.person_outline_rounded),
                        selectedIcon: const Icon(Icons.person_rounded),
                        label: Text(l10n.navProfile),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.folder_outlined),
                        selectedIcon: const Icon(Icons.folder_rounded),
                        label: Text(l10n.navFolders),
                      ),
                    ],
                  ),
                  const VerticalDivider(width: 1, thickness: 1),
                ],
                Expanded(
                  child: IndexedStack(
                    index: selectedIndex,
                    children: _pages,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: IndexedStack(
            index: selectedIndex,
            children: _pages,
          ),
          bottomNavigationBar: navState.isShellNavigationVisible
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: context.microstepColors.cardBorder,
                      ),
                    ),
                  ),
                  child: BottomNavigationBar(
                    currentIndex: selectedIndex,
                    onTap: (idx) =>
                        context.read<NavigationCubit>().selectIndex(idx),
                    items: [
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.menu_book_outlined),
                        activeIcon: const Icon(Icons.menu_book_rounded),
                        label: l10n.navCourses,
                      ),
                      BottomNavigationBarItem(
                        icon: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.person_outline_rounded),
                        ),
                        activeIcon: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.person_rounded,
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                        label: l10n.navProfile,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(Icons.folder_outlined),
                        activeIcon: const Icon(Icons.folder_rounded),
                        label: l10n.navFolders,
                      ),
                    ],
                  ),
                )
              : null,
        );
      },
    );
  }
}
