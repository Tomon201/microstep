import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/navigation_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ai_generation/presentation/pages/ai_course_generator_page.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../mistakes/presentation/pages/mistakes_workout_page.dart';
import '../../../profile/domain/entities/profile_entities.dart';
import '../../../profile/presentation/bloc/profile/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile/profile_event.dart';
import '../../../profile/presentation/bloc/profile/profile_state.dart';
import '../../../profile/presentation/pages/activity_calendar_page.dart';
import '../../../profile/presentation/pages/wallet_page.dart';
import '../../../profile/presentation/widgets/profile_v11_widgets.dart';
import '../../../quizlet/presentation/pages/module_detail_page.dart';
import '../../domain/entities/course_entities.dart';
import '../bloc/courses_feed/courses_feed_bloc.dart';
import '../bloc/courses_feed/courses_feed_event.dart';
import '../bloc/courses_feed/courses_feed_state.dart';
import '../widgets/course_card_widget.dart';
import '../widgets/courses_feed_header.dart';
import '../widgets/courses_quick_actions.dart';
import 'course_builder_page.dart';
import 'course_detail_page.dart';
import 'lesson_player_page.dart';

/// Tab 1 («Главная»): greeting + unified header actions, Continue Learning hero,
/// daily summary (streak, XP, interactive activity chart), compact 3-button
/// quick actions (Create AI, Create Course, Mistakes Workout), and a 2-3 card
/// preview of courses linking to the full Courses tab.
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
          MaterialPageRoute(
            builder: (_) => LessonPlayerPage(
              courseId: item.id,
              lessonId: item.nextLessonId!,
            ),
          ),
        );
      } else {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CourseDetailPage(courseId: item.id),
          ),
        );
      }
    } else {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ModuleDetailPage(moduleId: item.id),
        ),
      );
    }
    if (mounted) _reloadAll();
  }

  Future<void> _openCourseDetail(String courseId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CourseDetailPage(courseId: courseId)),
    );
    if (mounted) _reloadAll();
  }

  Future<void> _openCreateManual() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CourseBuilderPage()),
    );
    if (created == true && mounted) _reloadAll();
  }

  Future<void> _openCreateAi() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AiCourseGeneratorPage()),
    );
    if (created == true && mounted) _reloadAll();
  }

  Future<void> _openMistakes() async {
    final remaining = await Navigator.of(context).push<int>(
      MaterialPageRoute(builder: (_) => const MistakesWorkoutPage()),
    );
    if (!mounted) return;
    if (remaining != null) {
      context
          .read<CoursesFeedBloc>()
          .add(CoursesFeedPendingMistakesUpdated(remaining));
    }
    _reloadAll();
  }

  void _openDetailedStats() {
    final profileBloc = context.read<ProfileBloc>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActivityCalendarPage(
          profileBloc: profileBloc,
          initialTab: 1,
        ),
      ),
    );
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
        if (result.length >= 3) break;
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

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
              final pendingMistakes = feedState is CoursesFeedLoaded
                  ? feedState.feed.pendingMistakesCount
                  : (feedState is CoursesFeedEmpty
                      ? feedState.pendingMistakesCount
                      : 0);

              return RefreshIndicator(
                onRefresh: () async => _reloadAll(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: AdaptiveContentContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CoursesFeedHeader(
                          displayName: authUser?.displayName ?? l10n.appTitle,
                          coinsBalance: authUser?.coinsBalance ?? 0,
                          streakDays: authUser?.currentStreak ?? 0,
                          onWalletTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const WalletPage(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (continueItem != null)
                          ContinueLearningCard(
                            item: continueItem,
                            streakDays: authUser?.currentStreak,
                            onContinuePressed: () =>
                                _openContinueItem(continueItem),
                          )
                        else
                          _ContinueStarterCard(
                            onBrowseCourses: () => context
                                .read<NavigationCubit>()
                                .selectTab(MainNavTab.courses),
                          ),
                        const SizedBox(height: 14),
                        _HomeDailySummaryCard(
                          onTap: _openDetailedStats,
                        ),
                        const SizedBox(height: 14),
                        CoursesQuickActionsGrid(
                          onCreateAiTap: _openCreateAi,
                          onCreateCourseTap: _openCreateManual,
                          onMistakesTap: _openMistakes,
                          pendingMistakesCount: pendingMistakes,
                        ),
                        const SizedBox(height: 22),
                        SectionHeaderRow(
                          title: l10n.homeRecommendedCoursesTitle,
                          actionLabel: l10n.homeAllCoursesAction,
                          onActionTap: () => context
                              .read<NavigationCubit>()
                              .selectTab(MainNavTab.courses),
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
                          EmptyStateView(
                            icon: Icons.menu_book_outlined,
                            title: l10n.coursesEmptyTitle,
                            ctaLabel: l10n.coursesEmptyCta,
                            onCtaPressed: _openCreateManual,
                          )
                        else if (feedState is CoursesFeedLoaded) ...[
                          Builder(
                            builder: (context) {
                              final preview =
                                  _pickPreviewCourses(feedState.feed);
                              if (preview.isEmpty) {
                                return EmptyStateView(
                                  icon: Icons.menu_book_outlined,
                                  title: l10n.coursesEmptyTitle,
                                  ctaLabel: l10n.homeAllCoursesAction,
                                  onCtaPressed: () => context
                                      .read<NavigationCubit>()
                                      .selectTab(MainNavTab.courses),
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
                                        return CourseCardWidget(
                                          course: c,
                                          onTap: () => _openCourseDetail(c.id),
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
                                      return CourseCardWidget(
                                        course: c,
                                        onTap: () => _openCourseDetail(c.id),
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
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => context
                                .read<NavigationCubit>()
                                .selectTab(MainNavTab.courses),
                            icon: const Icon(Icons.menu_book_outlined, size: 18),
                            label: Text(l10n.homeAllCoursesAction),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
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

class _ContinueStarterCard extends StatelessWidget {
  const _ContinueStarterCard({required this.onBrowseCourses});

  final VoidCallback onBrowseCourses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onBrowseCourses,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeContinueEmptyTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.homeContinueEmptySubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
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
    final colors = context.microstepColors;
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

        return Card(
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
                      _SummaryBadge(
                        icon: Icons.local_fire_department_rounded,
                        color: colors.warningAmber,
                        label: l10n.profileStreakDays(streak),
                      ),
                      const SizedBox(width: 8),
                      _SummaryBadge(
                        icon: Icons.bolt_rounded,
                        color: theme.colorScheme.primary,
                        label:
                            '${l10n.homeXpTotalLabel(xp)} · ${l10n.commonLevelShort(level)}',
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
                                .withValues(alpha: 0.62),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.45),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  const _SummaryBadge({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
