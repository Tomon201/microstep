import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/navigation_cubit.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../profile/domain/entities/profile_entities.dart';
import '../../../profile/presentation/bloc/profile/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile/profile_event.dart';
import '../../../profile/presentation/bloc/profile/profile_state.dart';
import '../../../profile/presentation/pages/activity_calendar_page.dart';
import '../../../profile/presentation/widgets/profile_v11_widgets.dart';
import '../../../quizlet/presentation/pages/module_detail_page.dart';
import '../../domain/entities/course_entities.dart';
import '../bloc/courses_feed/courses_feed_bloc.dart';
import '../bloc/courses_feed/courses_feed_event.dart';
import '../bloc/courses_feed/courses_feed_state.dart';
import '../widgets/course_card_widget.dart';
import '../widgets/courses_feed_header.dart';
import 'course_detail_page.dart';
import 'lesson_player_page.dart';

/// Tab 1 («Главная»): minimalist return-to-study hub with:
/// 1. Calm header (greeting + unified notifications & settings icons).
/// 2. «Продолжить последний» card (shown only when study history exists).
/// 3. Chart-first study statistics (tap opens detailed stats).
/// 4. Read-only courses list (or honest minimalist empty state).
class HomeDashboardPage extends StatelessWidget {
  const HomeDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CoursesFeedBloc>(
      create: (_) => sl<CoursesFeedBloc>()..add(const CoursesFeedRequested()),
      child: const _HomeDashboardView(),
    );
  }
}

class _HomeDashboardView extends StatefulWidget {
  const _HomeDashboardView();

  @override
  State<_HomeDashboardView> createState() => _HomeDashboardViewState();
}

class _HomeDashboardViewState extends State<_HomeDashboardView> {
  void _reloadAll() {
    context.read<CoursesFeedBloc>().add(const CoursesFeedRequested());
    context
        .read<ProfileBloc>()
        .add(const ProfileDashboardRequested(silent: true));
  }

  Future<void> _openContinueItem(ContinueLearningEntity item) async {
    if (item.isCourse) {
      if (item.nextLessonId != null && item.nextLessonId!.isNotEmpty) {
        await Navigator.of(context).push(
          AppPageRoute(
            builder: (_) => LessonPlayerPage(
              courseId: item.id,
              lessonId: item.nextLessonId!,
            ),
          ),
        );
      } else {
        await Navigator.of(context).push(
          AppPageRoute(
            builder: (_) => CourseDetailPage(courseId: item.id),
          ),
        );
      }
    } else {
      await Navigator.of(context).push(
        AppPageRoute(
          builder: (_) => ModuleDetailPage(moduleId: item.id),
        ),
      );
    }
    if (mounted) _reloadAll();
  }

  Future<void> _openCourseDetail(String courseId, {String? heroTag}) async {
    await Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => CourseDetailPage(courseId: courseId, heroTag: heroTag),
      ),
    );
    if (mounted) _reloadAll();
  }

  void _openDetailedStats() {
    final profileBloc = context.read<ProfileBloc>();
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => ActivityCalendarPage(
          profileBloc: profileBloc,
          initialTab: 1,
        ),
      ),
    );
  }

  void _goToCoursesTab() {
    context.read<NavigationCubit>().selectTab(MainNavTab.courses);
  }

  List<CourseCardEntity> _pickPreviewCourses(CoursesFeedEntity feed) {
    final seen = <String>{};
    final result = <CourseCardEntity>[];
    for (final c in [
      ...feed.items.where((c) => c.isEnrolled || c.progressPercent > 0),
      ...feed.topCourses,
      ...feed.items,
    ]) {
      if (seen.add(c.id)) {
        result.add(c);
        if (result.length >= 4) break;
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<NavigationCubit, NavigationState>(
          listenWhen: (prev, curr) =>
              prev.selectedTab != curr.selectedTab &&
              curr.selectedTab == MainNavTab.home,
          listener: (context, _) {
            context
                .read<ProfileBloc>()
                .add(const ProfileDashboardRequested(silent: true));
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              prev.user?.coinsBalance != curr.user?.coinsBalance ||
              prev.user?.currentStreak != curr.user?.currentStreak ||
              prev.user?.xpTotal != curr.user?.xpTotal,
          listener: (context, authState) {
            if (authState.isAuthenticated) {
              context
                  .read<ProfileBloc>()
                  .add(const ProfileDashboardRequested(silent: true));
            }
          },
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: BlocConsumer<CoursesFeedBloc, CoursesFeedState>(
            listener: (context, state) {
              if (state is CoursesFeedLoaded && state.actionError != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.actionError!)),
                );
              }
            },
            builder: (context, feedState) {
              final authUser = context.watch<AuthBloc>().state.user;
              final continueItem = feedState is CoursesFeedLoaded
                  ? feedState.feed.continueItem
                  : (feedState is CoursesFeedEmpty
                      ? feedState.continueItem
                      : null);

              return RefreshIndicator(
                onRefresh: () async => _reloadAll(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: AdaptiveContentContainer(
                    child: StaggeredColumn(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CoursesFeedHeader(
                          displayName: authUser?.displayName ?? l10n.appTitle,
                        ),
                        if (continueItem != null) ...[
                          const SizedBox(height: 16),
                          ContinueLearningCard(
                            item: continueItem,
                            streakDays: authUser?.currentStreak,
                            onContinuePressed: () =>
                                _openContinueItem(continueItem),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _HomeDailySummaryCard(
                          onTap: _openDetailedStats,
                        ),
                        const SizedBox(height: 22),
                        SectionHeaderRow(
                          title: l10n.homeRecommendedCoursesTitle,
                          actionLabel: l10n.homeAllCoursesAction,
                          onActionTap: _goToCoursesTab,
                        ),
                        const SizedBox(height: 10),
                        if (feedState is CoursesFeedLoading)
                          const SkeletonListView(itemCount: 2)
                        else if (feedState is CoursesFeedError)
                          ErrorStateView(
                            message: feedState.message,
                            onRetry: _reloadAll,
                          )
                        else if (feedState is CoursesFeedEmpty)
                          _HomeEmptyCoursesNotice(
                            onOpenCoursesTab: _goToCoursesTab,
                          )
                        else if (feedState is CoursesFeedLoaded)
                          Builder(
                            builder: (context) {
                              final preview =
                                  _pickPreviewCourses(feedState.feed);
                              if (preview.isEmpty) {
                                return _HomeEmptyCoursesNotice(
                                  onOpenCoursesTab: _goToCoursesTab,
                                );
                              }
                              return LayoutBuilder(
                                builder: (context, constraints) {
                                  final cols =
                                      AdaptiveBreakpoints.gridColumnsForWidth(
                                    constraints.maxWidth,
                                  );
                                  if (cols == 1) {
                                    return ListView.separated(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: preview.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 10),
                                      itemBuilder: (_, i) {
                                        final c = preview[i];
                                        final heroTag = 'home_course_${c.id}';
                                        return CourseCardWidget(
                                          course: c,
                                          heroTag: heroTag,
                                          onTap: () => _openCourseDetail(
                                            c.id,
                                            heroTag: heroTag,
                                          ),
                                          onBookmarkTap: () => context
                                              .read<CoursesFeedBloc>()
                                              .add(
                                                CoursesFeedBookmarkToggled(
                                                  courseId: c.id,
                                                  bookmark: !c.isBookmarked,
                                                ),
                                              ),
                                        );
                                      },
                                    );
                                  }
                                  return GridView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: preview.length,
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: cols,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      mainAxisExtent: 112,
                                    ),
                                    itemBuilder: (_, i) {
                                      final c = preview[i];
                                      final heroTag = 'home_course_${c.id}';
                                      return CourseCardWidget(
                                        course: c,
                                        heroTag: heroTag,
                                        onTap: () => _openCourseDetail(
                                          c.id,
                                          heroTag: heroTag,
                                        ),
                                        onBookmarkTap: () => context
                                            .read<CoursesFeedBloc>()
                                            .add(
                                              CoursesFeedBookmarkToggled(
                                                courseId: c.id,
                                                bookmark: !c.isBookmarked,
                                              ),
                                            ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HomeEmptyCoursesNotice extends StatelessWidget {
  const _HomeEmptyCoursesNotice({required this.onOpenCoursesTab});

  final VoidCallback onOpenCoursesTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 32,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.42),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.homeCoursesEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.homeCoursesEmptySubtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onOpenCoursesTab,
            child: Text(l10n.homeAllCoursesAction),
          ),
        ],
      ),
    );
  }
}

class _HomeDailySummaryCard extends StatelessWidget {
  const _HomeDailySummaryCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final authUser = context.watch<AuthBloc>().state.user;

    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, profileState) {
        final loaded = profileState is ProfileLoaded ? profileState : null;
        final streak =
            loaded?.dashboard.currentStreak ?? authUser?.currentStreak ?? 0;
        final xp =
            loaded?.dashboard.levelInfo.xpTotal ?? authUser?.xpTotal ?? 0;
        final level = loaded?.dashboard.levelInfo.level ?? 1;
        final bars = loaded?.detailedStats?.bars ?? const <StatsBarEntity>[];

        return PressableScale(
          child: Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.homeDailySummaryTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        AnimatedStatValue(
                          value: xp.toDouble(),
                          builder: (context, animatedXp) => Text(
                            '${l10n.profileStreakDays(streak)} · ${l10n.homeXpTotalLabel(animatedXp.round())} · ${l10n.commonLevelShort(level)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.65),
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ActivityBarChartWidget(bars: bars, compact: true),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.homeActivityChartHint,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.58),
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.45),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
