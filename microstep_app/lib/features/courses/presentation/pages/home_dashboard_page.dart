import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/navigation_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/guest_auth_guard.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ai_generation/presentation/pages/ai_course_generator_page.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../battles/presentation/pages/battles_hub_page.dart';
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
import 'course_builder_page.dart';
import 'course_detail_page.dart';
import 'lesson_player_page.dart';

/// Unified Tab 0 («Курсы»): combines the calm Home Dashboard with the full
/// searchable, filterable Courses Catalog so no functionality is lost in the
/// 3-tab shell (`Курсы` — `Профиль` — `Карточки`).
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
  final _searchCtrl = TextEditingController();
  String? _selectedCategory;
  String _sort = 'newest';
  int _segmentIndex = 0; // 0: All, 1: Mine, 2: Bookmarked
  final Set<String> _discoveredCategories = {};

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool get _mineOnly => _segmentIndex == 1;
  bool get _bookmarkedOnly => _segmentIndex == 2;

  bool get _hasActiveFilters =>
      _searchCtrl.text.trim().isNotEmpty ||
      _selectedCategory != null ||
      _sort != 'newest' ||
      _segmentIndex != 0;

  void _reloadFeed() {
    final q = _searchCtrl.text.trim();
    context.read<CoursesFeedBloc>().add(
          CoursesFeedRequested(
            query: q.isEmpty ? null : q,
            category: _selectedCategory,
            sort: _sort,
            mineOnly: _mineOnly,
            bookmarked: _bookmarkedOnly,
          ),
        );
  }

  void _reloadAll() {
    _reloadFeed();
    final isGuest = context.read<AuthBloc>().state.isGuest;
    if (!isGuest) {
      context
          .read<ProfileBloc>()
          .add(const ProfileDashboardRequested(silent: true));
    }
  }

  void _resetFilters() {
    setState(() {
      _searchCtrl.clear();
      _selectedCategory = null;
      _sort = 'newest';
      _segmentIndex = 0;
    });
    _reloadFeed();
  }

  Future<void> _openContinueItem(ContinueLearningEntity item) async {
    final ok = await requireRegisteredUserOrPrompt(context);
    if (!ok || !mounted) return;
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

  Future<void> _openMistakesWorkout() async {
    final ok = await requireRegisteredUserOrPrompt(context);
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      AppPageRoute(builder: (_) => const MistakesWorkoutPage()),
    );
    if (mounted) _reloadAll();
  }

  Future<void> _openCreateAi() async {
    final ok = await requireRegisteredUserOrPrompt(context);
    if (!ok || !mounted) return;
    final created = await Navigator.of(context).push<bool>(
      AppPageRoute(builder: (_) => const AiCourseGeneratorPage()),
    );
    if (created == true && mounted) _reloadAll();
  }

  Future<void> _openCreateManual() async {
    final ok = await requireRegisteredUserOrPrompt(context);
    if (!ok || !mounted) return;
    final created = await Navigator.of(context).push<bool>(
      AppPageRoute(builder: (_) => const CourseBuilderPage()),
    );
    if (created == true && mounted) _reloadAll();
  }

  Future<void> _showCreateSheet() async {
    final ok = await requireRegisteredUserOrPrompt(context);
    if (!ok || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.coursesCreateSheetTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.auto_awesome_rounded,
                        color: colors.warningAmber,
                      ),
                      title: Text(
                        l10n.coursesCreateWithAi,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        _openCreateAi();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.edit_note_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(
                        l10n.coursesCreateManual,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        _openCreateManual();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openBattles() async {
    await Navigator.of(context).push(
      AppPageRoute(builder: (_) => const BattlesHubPage()),
    );
    if (mounted) _reloadAll();
  }

  List<_CategoryOption> _buildCategoryOptions(AppLocalizations l10n) {
    final presets = <_CategoryOption>[
      _CategoryOption(value: null, label: l10n.categoryAll),
      _CategoryOption(
        value: 'Программирование',
        label: l10n.categoryProgramming,
      ),
      _CategoryOption(value: 'Языки', label: l10n.categoryLanguages),
      _CategoryOption(value: 'Дизайн', label: l10n.categoryDesign),
      _CategoryOption(value: 'Бизнес', label: l10n.categoryBusiness),
      _CategoryOption(value: 'Наука', label: l10n.categoryScience),
    ];
    final known = presets.map((e) => e.value).whereType<String>().toSet();
    for (final cat in _discoveredCategories) {
      if (cat.isNotEmpty && !known.contains(cat)) {
        presets.add(_CategoryOption(value: cat, label: cat));
        known.add(cat);
      }
    }
    return presets;
  }

  Future<void> _showSortSheet() async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final options = [
      ('newest', l10n.coursesSortNewest),
      ('top', l10n.coursesSortTop),
      ('free', l10n.coursesSortFree),
    ];
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final opt in options)
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  title: Text(opt.$2),
                  trailing: _sort == opt.$1
                      ? Icon(
                          Icons.check_rounded,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    setState(() => _sort = opt.$1);
                    _reloadFeed();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openActivity({int initialTab = 0}) {
    final profileBloc = context.read<ProfileBloc>();
    Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => ActivityCalendarPage(
          profileBloc: profileBloc,
          initialTab: initialTab,
        ),
      ),
    );
  }

  Future<void> _openWallet() async {
    final ok = await requireRegisteredUserOrPrompt(context);
    if (!ok || !mounted) return;
    await Navigator.of(context).push(
      AppPageRoute(builder: (_) => const WalletPage()),
    );
    if (mounted) _reloadAll();
  }

  Future<void> _onSegmentChanged(int idx) async {
    if (idx > 0 && context.read<AuthBloc>().state.isGuest) {
      final ok = await requireRegisteredUserOrPrompt(context);
      if (!ok || !mounted) return;
    }
    setState(() => _segmentIndex = idx);
    _reloadFeed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final isWide = AdaptiveBreakpoints.isWide(context);
    final bottomPadding = isWide ? 24.0 : 104.0;

    return MultiBlocListener(
      listeners: [
        BlocListener<NavigationCubit, NavigationState>(
          listenWhen: (prev, curr) =>
              prev.selectedTab != curr.selectedTab &&
              curr.selectedTab == MainNavTab.courses,
          listener: (context, _) {
            if (!context.read<AuthBloc>().state.isGuest) {
              context
                  .read<ProfileBloc>()
                  .add(const ProfileDashboardRequested(silent: true));
            }
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              prev.user?.id != curr.user?.id ||
              prev.user?.isGuest != curr.user?.isGuest ||
              prev.user?.coinsBalance != curr.user?.coinsBalance ||
              prev.user?.currentStreak != curr.user?.currentStreak ||
              prev.user?.xpTotal != curr.user?.xpTotal,
          listener: (context, authState) {
            if (authState.isAuthenticated) {
              _reloadFeed();
              if (!authState.isGuest) {
                context
                    .read<ProfileBloc>()
                    .add(const ProfileDashboardRequested(silent: true));
              }
            }
          },
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: BlocConsumer<CoursesFeedBloc, CoursesFeedState>(
            listener: (context, state) {
              if (state is CoursesFeedLoaded) {
                for (final c in [...state.feed.topCourses, ...state.feed.items]) {
                  if (c.category.trim().isNotEmpty) {
                    _discoveredCategories.add(c.category.trim());
                  }
                }
                if (state.actionError != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.actionError!)),
                  );
                }
              }
            },
            builder: (context, feedState) {
              final authState = context.watch<AuthBloc>().state;
              final authUser = authState.user;
              final isGuest = authState.isGuest;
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
              final categories = _buildCategoryOptions(l10n);
              final showTopStrip = feedState is CoursesFeedLoaded &&
                  feedState.feed.topCourses.isNotEmpty &&
                  _segmentIndex == 0 &&
                  _searchCtrl.text.trim().isEmpty &&
                  _selectedCategory == null;

              return RefreshIndicator(
                onRefresh: () async => _reloadAll(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: AdaptiveContentContainer(
                    padding: EdgeInsets.fromLTRB(16, 14, 16, bottomPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CoursesFeedHeader(
                          displayName: authUser?.displayName ?? l10n.appTitle,
                          isGuest: isGuest,
                          coinsBalance: authUser?.coinsBalance ?? 0,
                          streakDays: authUser?.currentStreak ?? 0,
                          onStreakTap: () => _openActivity(initialTab: 0),
                          onWalletTap: _openWallet,
                        ),
                        // Continue card or Guest invitation banner
                        AnimatedSize(
                          duration:
                              AppMotion.resolve(context, AppMotion.standard),
                          curve: AppMotion.curve,
                          alignment: Alignment.topCenter,
                          child: AppAnimatedSwitch(
                            alignment: Alignment.topCenter,
                            child: isGuest
                                ? Padding(
                                    key: const ValueKey<String>(
                                      'guest_home_banner',
                                    ),
                                    padding: const EdgeInsets.only(top: 16),
                                    child: _GuestHomeBanner(
                                      onLoginTap: () async {
                                        final ok =
                                            await openAuthForGuest(context);
                                        if (ok && mounted) _reloadAll();
                                      },
                                    ),
                                  )
                                : continueItem != null
                                    ? Padding(
                                        key: ValueKey<String>(
                                          'continue_${continueItem.id}',
                                        ),
                                        padding: const EdgeInsets.only(top: 16),
                                        child: ContinueLearningCard(
                                          item: continueItem,
                                          streakDays: authUser?.currentStreak,
                                          onContinuePressed: () =>
                                              _openContinueItem(continueItem),
                                        ),
                                      )
                                    : const SizedBox.shrink(
                                        key: ValueKey<String>('no_continue'),
                                      ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Two equal quick-action cards in a row (no overlapping FAB)
                        Row(
                          children: [
                            Expanded(
                              child: _QuickActionCard(
                                icon: Icons.healing_rounded,
                                title: l10n.mistakesWorkoutTitle,
                                badgeCount:
                                    (!isGuest && pendingMistakes > 0)
                                        ? pendingMistakes
                                        : null,
                                backgroundColor: colors.warningAmber
                                    .withValues(alpha: isGuest ? 0.06 : 0.13),
                                borderColor: colors.warningAmber
                                    .withValues(alpha: isGuest ? 0.18 : 0.35),
                                accentColor: isGuest
                                    ? theme.colorScheme.onSurface
                                        .withValues(alpha: 0.4)
                                    : colors.warningAmber,
                                muted: isGuest,
                                onTap: _openMistakesWorkout,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _QuickActionCard(
                                icon: Icons.auto_awesome_rounded,
                                title: l10n.quickActionCreateAi,
                                backgroundColor: theme.colorScheme.primary
                                    .withValues(alpha: 0.11),
                                borderColor: theme.colorScheme.primary
                                    .withValues(alpha: 0.30),
                                accentColor: theme.colorScheme.primary,
                                onTap: _openCreateAi,
                              ),
                            ),
                          ],
                        ),

                        if (!isGuest) ...[
                          const SizedBox(height: 14),
                          _HomeDailySummaryCard(
                            onTap: () => _openActivity(initialTab: 1),
                          ),
                        ],
                        const SizedBox(height: 12),
                        _HomeBattlesEntryCard(
                          onTap: _openBattles,
                        ),
                        const SizedBox(height: 22),

                        // Catalog header + "+ Создать" pill button
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.coursesAllTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ),
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                shape: const StadiumBorder(),
                              ),
                              onPressed: _showCreateSheet,
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(l10n.coursesCreateButtonShort),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Search bar + Filter/Sort icon button
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: (_) => setState(() {}),
                                onSubmitted: (_) => _reloadFeed(),
                                decoration: InputDecoration(
                                  hintText: l10n.coursesSearchHint,
                                  prefixIcon: const Icon(Icons.search_rounded),
                                  suffixIcon: _searchCtrl.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.close_rounded),
                                          onPressed: () {
                                            _searchCtrl.clear();
                                            setState(() {});
                                            _reloadFeed();
                                          },
                                        )
                                      : IconButton(
                                          icon: const Icon(
                                            Icons.arrow_forward_rounded,
                                          ),
                                          onPressed: _reloadFeed,
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            HeaderIconActionButton(
                              icon: Icons.tune_rounded,
                              tooltip: l10n.coursesSortNewest,
                              iconColor: _sort != 'newest'
                                  ? theme.colorScheme.primary
                                  : null,
                              backgroundColor: _sort != 'newest'
                                  ? theme.colorScheme.primary
                                      .withValues(alpha: 0.14)
                                  : theme.colorScheme.surface,
                              onPressed: _showSortSheet,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 3-way capsule segmented toggle: Все | Мои | Закладки
                        MicrostepSegmentedBar<int>(
                          selectedValue: _segmentIndex,
                          options: [
                            MicrostepSegmentOption(
                              value: 0,
                              label: l10n.coursesSegmentAll,
                            ),
                            MicrostepSegmentOption(
                              value: 1,
                              label: l10n.coursesSegmentMine,
                            ),
                            MicrostepSegmentOption(
                              value: 2,
                              label: l10n.coursesSegmentBookmarked,
                            ),
                          ],
                          onChanged: _onSegmentChanged,
                        ),
                        const SizedBox(height: 10),
                        // Horizontal category chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (var i = 0; i < categories.length; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                ChoiceChip(
                                  label: Text(categories[i].label),
                                  selected:
                                      _selectedCategory == categories[i].value,
                                  onSelected: (_) {
                                    setState(
                                      () => _selectedCategory =
                                          categories[i].value,
                                    );
                                    _reloadFeed();
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Catalog body
                        AppAnimatedSwitch(
                          alignment: Alignment.topCenter,
                          child: switch (feedState) {
                            CoursesFeedLoading() => const SkeletonListView(
                                key: ValueKey<String>('home_courses_loading'),
                                itemCount: 3,
                              ),
                            CoursesFeedError(:final message) => ErrorStateView(
                                key: const ValueKey<String>(
                                  'home_courses_error',
                                ),
                                message: message,
                                onRetry: _reloadFeed,
                              ),
                            CoursesFeedEmpty() => EmptyStateView(
                                key: const ValueKey<String>(
                                  'home_courses_empty',
                                ),
                                icon: Icons.menu_book_outlined,
                                title: l10n.coursesEmptyTitle,
                                ctaLabel: _hasActiveFilters
                                    ? l10n.coursesResetFilters
                                    : l10n.coursesEmptyCta,
                                onCtaPressed: _hasActiveFilters
                                    ? _resetFilters
                                    : _openCreateManual,
                              ),
                            CoursesFeedLoaded() => Column(
                                key: ValueKey<String>(
                                  'home_courses_loaded_${_segmentIndex}_${_selectedCategory ?? 'all'}_${feedState.feed.items.length}',
                                ),
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (showTopStrip) ...[
                                    SectionHeaderRow(
                                      title: l10n.topCoursesTitle,
                                    ),
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      height: 166,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount:
                                            feedState.feed.topCourses.length,
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(width: 12),
                                        itemBuilder: (_, i) {
                                          final c =
                                              feedState.feed.topCourses[i];
                                          final heroTag =
                                              'home_top_course_${c.id}';
                                          return SizedBox(
                                            width: 248,
                                            child: FeaturedCourseCard(
                                              course: c,
                                              heroTag: heroTag,
                                              onTap: () => _openCourseDetail(
                                                c.id,
                                                heroTag: heroTag,
                                              ),
                                              onBookmarkTap: isGuest
                                                  ? null
                                                  : () => context
                                                      .read<CoursesFeedBloc>()
                                                      .add(
                                                        CoursesFeedBookmarkToggled(
                                                          courseId: c.id,
                                                          bookmark:
                                                              !c.isBookmarked,
                                                        ),
                                                      ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                  ],
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      final cols = AdaptiveBreakpoints
                                          .gridColumnsForWidth(
                                        constraints.maxWidth,
                                      );
                                      if (cols == 1) {
                                        return ListView.separated(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount:
                                              feedState.feed.items.length,
                                          separatorBuilder: (_, _) =>
                                              const SizedBox(height: 10),
                                          itemBuilder: (_, i) {
                                            final c = feedState.feed.items[i];
                                            final heroTag =
                                                'home_course_${c.id}';
                                            return CourseCardWidget(
                                              course: c,
                                              heroTag: heroTag,
                                              onTap: () => _openCourseDetail(
                                                c.id,
                                                heroTag: heroTag,
                                              ),
                                              onBookmarkTap: isGuest
                                                  ? null
                                                  : () => context
                                                      .read<CoursesFeedBloc>()
                                                      .add(
                                                        CoursesFeedBookmarkToggled(
                                                          courseId: c.id,
                                                          bookmark:
                                                              !c.isBookmarked,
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
                                        itemCount: feedState.feed.items.length,
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: cols,
                                          crossAxisSpacing: 12,
                                          mainAxisSpacing: 12,
                                          mainAxisExtent: 112,
                                        ),
                                        itemBuilder: (_, i) {
                                          final c = feedState.feed.items[i];
                                          final heroTag = 'home_course_${c.id}';
                                          return CourseCardWidget(
                                            course: c,
                                            heroTag: heroTag,
                                            onTap: () => _openCourseDetail(
                                              c.id,
                                              heroTag: heroTag,
                                            ),
                                            onBookmarkTap: isGuest
                                                ? null
                                                : () => context
                                                    .read<CoursesFeedBloc>()
                                                    .add(
                                                      CoursesFeedBookmarkToggled(
                                                        courseId: c.id,
                                                        bookmark:
                                                            !c.isBookmarked,
                                                      ),
                                                    ),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                  if (feedState.hasMore) ...[
                                    const SizedBox(height: 14),
                                    OutlinedButton(
                                      onPressed: feedState.isLoadingMore
                                          ? null
                                          : () => context
                                              .read<CoursesFeedBloc>()
                                              .add(
                                                const CoursesFeedNextPageRequested(),
                                              ),
                                      child: feedState.isLoadingMore
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Text(l10n.coursesLoadMore),
                                    ),
                                  ],
                                ],
                              ),
                          },
                        ),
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

class _CategoryOption {
  const _CategoryOption({required this.value, required this.label});

  final String? value;
  final String label;
}

class _HomeBattlesEntryCard extends StatelessWidget {
  const _HomeBattlesEntryCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return PressableScale(
      pressedScale: 0.97,
      child: Card(
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          onTap: onTap,
          leading: Icon(
            Icons.bolt_rounded,
            color: theme.colorScheme.primary,
          ),
          title: Text(
            l10n.battlesTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            l10n.homeBattlesSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }
}

class _GuestHomeBanner extends StatelessWidget {
  const _GuestHomeBanner({required this.onLoginTap});

  final VoidCallback onLoginTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.warningAmber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.warningAmber.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.warningAmber.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lock_open_rounded,
              color: colors.warningAmber,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.guestBannerHomeTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.guestBannerHomeSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onPressed: onLoginTap,
            child: Text(l10n.authLoginButton),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.backgroundColor,
    required this.borderColor,
    required this.accentColor,
    required this.onTap,
    this.badgeCount,
    this.muted = false,
  });

  final IconData icon;
  final String title;
  final Color backgroundColor;
  final Color borderColor;
  final Color accentColor;
  final VoidCallback onTap;
  final int? badgeCount;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PressableScale(
      pressedScale: 0.96,
      enableHaptics: true,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Icon(icon, color: accentColor, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      color: muted
                          ? theme.colorScheme.onSurface.withValues(alpha: 0.52)
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                if (badgeCount != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onError,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ],
            ),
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
                        AppAnimatedIntCounter(
                          value: streak,
                          duration: AppMotion.count,
                          builder: (context, animatedStreak) =>
                              AnimatedStatValue(
                            value: xp.toDouble(),
                            builder: (context, animatedXp) => Text(
                              '${l10n.profileStreakDays(animatedStreak)} · ${l10n.homeXpTotalLabel(animatedXp.round())} · ${l10n.commonLevelShort(level)}',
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
