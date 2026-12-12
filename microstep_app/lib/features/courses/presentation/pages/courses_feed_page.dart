import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/navigation_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ai_generation/presentation/pages/ai_course_generator_page.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../mistakes/presentation/pages/mistakes_workout_page.dart';
import '../../../profile/presentation/pages/wallet_page.dart';
import '../../../quizlet/domain/repositories/quizlet_repository.dart';
import '../../../quizlet/presentation/pages/module_detail_page.dart';
import '../../../quizlet/presentation/pages/smart_import_page.dart';
import '../../domain/entities/course_entities.dart';
import '../bloc/courses_feed/courses_feed_bloc.dart';
import '../bloc/courses_feed/courses_feed_event.dart';
import '../bloc/courses_feed/courses_feed_state.dart';
import '../widgets/course_card_widget.dart';
import '../widgets/courses_feed_header.dart';
import '../widgets/courses_quick_actions.dart';
import 'course_detail_page.dart';
import 'course_builder_page.dart';
import 'lesson_player_page.dart';

class CoursesFeedPage extends StatelessWidget {
  const CoursesFeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CoursesFeedBloc>(
      create: (_) => sl<CoursesFeedBloc>()..add(const CoursesFeedRequested()),
      child: const _CoursesFeedView(),
    );
  }
}

class _CoursesFeedView extends StatefulWidget {
  const _CoursesFeedView();

  @override
  State<_CoursesFeedView> createState() => _CoursesFeedViewState();
}

class _CoursesFeedViewState extends State<_CoursesFeedView> {
  final _searchCtrl = TextEditingController();
  String? _selectedCategory;
  String _sort = 'newest';
  bool _mineOnly = false;
  bool _bookmarkedOnly = false;
  final Set<String> _discoveredCategories = {};

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _searchCtrl.text.trim().isNotEmpty ||
      _selectedCategory != null ||
      _sort != 'newest' ||
      _mineOnly ||
      _bookmarkedOnly;

  void _reload() {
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

  void _resetFilters() {
    setState(() {
      _searchCtrl.clear();
      _selectedCategory = null;
      _sort = 'newest';
      _mineOnly = false;
      _bookmarkedOnly = false;
    });
    _reload();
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
    if (mounted) _reload();
  }

  Future<void> _openCourseDetail(String courseId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CourseDetailPage(courseId: courseId)),
    );
    if (mounted) _reload();
  }

  Future<void> _openCreateManual() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CourseBuilderPage()),
    );
    if (created == true && mounted) _reload();
  }

  Future<void> _openCreateAi() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AiCourseGeneratorPage()),
    );
    if (created == true && mounted) _reload();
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
    _reload();
  }

  Future<void> _openSmartImportFlow() async {
    final l10n = AppLocalizations.of(context);
    final titleCtrl = TextEditingController();
    var isCreating = false;
    String? inlineError;

    await showDialogWithControllers<void>(
      context: context,
      controllers: [titleCtrl],
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.quickImportDialogTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: titleCtrl,
                enabled: !isCreating,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.moduleTitleLabel,
                ),
              ),
              if (inlineError != null) ...[
                const SizedBox(height: 8),
                Text(
                  inlineError!,
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: Theme.of(ctx).colorScheme.error,
                      ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: isCreating
                  ? null
                  : () {
                      Navigator.of(dialogCtx).pop();
                      context
                          .read<NavigationCubit>()
                          .selectTab(MainNavTab.folders);
                    },
              child: Text(l10n.quickImportOpenFolders),
            ),
            FilledButton(
              onPressed: isCreating
                  ? null
                  : () async {
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty) {
                        setDialogState(() => inlineError = l10n.authFieldRequired);
                        return;
                      }
                      setDialogState(() {
                        isCreating = true;
                        inlineError = null;
                      });
                      final res = await sl<QuizletRepository>()
                          .createModule(title: title);
                      if (!dialogCtx.mounted) return;
                      res.fold(
                        onFailure: (f) => setDialogState(() {
                          isCreating = false;
                          inlineError = f.message;
                        }),
                        onSuccess: (module) {
                          Navigator.of(dialogCtx).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  SmartImportPage(moduleId: module.id),
                            ),
                          );
                        },
                      );
                    },
              child: isCreating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.quickImportStartAction),
            ),
          ],
        ),
      ),
    );
  }

  void _handleContinueQuickAction(
    ContinueLearningEntity? continueItem,
    CoursesFeedState state,
  ) {
    if (continueItem != null) {
      _openContinueItem(continueItem);
      return;
    }
    if (state is CoursesFeedLoaded && state.feed.items.isNotEmpty) {
      _openCourseDetail(state.feed.items.first.id);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).quickActionNoContinueCourse),
      ),
    );
  }

  List<_CategoryOption> _buildCategoryOptions(AppLocalizations l10n) {
    final presets = <_CategoryOption>[
      _CategoryOption(value: null, label: l10n.categoryAll),
      _CategoryOption(value: 'Программирование', label: l10n.categoryProgramming),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Scaffold(
      body: SafeArea(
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
          builder: (context, state) {
            final authUser = context.watch<AuthBloc>().state.user;
            final continueItem = state is CoursesFeedLoaded
                ? state.feed.continueItem
                : (state is CoursesFeedEmpty ? state.continueItem : null);
            final pendingMistakes = state is CoursesFeedLoaded
                ? state.feed.pendingMistakesCount
                : (state is CoursesFeedEmpty ? state.pendingMistakesCount : 0);
            final categories = _buildCategoryOptions(l10n);

            return RefreshIndicator(
              onRefresh: () async => _reload(),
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
                          MaterialPageRoute(builder: (_) => const WalletPage()),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (continueItem != null) ...[
                        ContinueLearningCard(
                          item: continueItem,
                          streakDays: authUser?.currentStreak,
                          onContinuePressed: () =>
                              _openContinueItem(continueItem),
                        ),
                        const SizedBox(height: 14),
                      ],
                      CoursesQuickActionsGrid(
                        onContinueTap: () =>
                            _handleContinueQuickAction(continueItem, state),
                        onCreateAiTap: _openCreateAi,
                        onCreateCourseTap: _openCreateManual,
                        onImportWordsTap: _openSmartImportFlow,
                      ),
                      if (pendingMistakes > 0) ...[
                        const SizedBox(height: 14),
                        MistakesWorkoutBanner(
                          pendingMistakesCount: pendingMistakes,
                          onTap: _openMistakes,
                        ),
                      ],
                      const SizedBox(height: 16),
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _reload(),
                        decoration: InputDecoration(
                          hintText: l10n.coursesSearchHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() {});
                                    _reload();
                                  },
                                )
                              : IconButton(
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  onPressed: _reload,
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final cat = categories[i];
                            final selected = _selectedCategory == cat.value;
                            return ChoiceChip(
                              label: Text(cat.label),
                              selected: selected,
                              onSelected: (_) {
                                setState(() => _selectedCategory = cat.value);
                                _reload();
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: Text(l10n.coursesSortNewest),
                              selected: _sort == 'newest',
                              onSelected: (_) {
                                setState(() => _sort = 'newest');
                                _reload();
                              },
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: Text(l10n.coursesSortTop),
                              selected: _sort == 'top',
                              onSelected: (_) {
                                setState(() => _sort = 'top');
                                _reload();
                              },
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: Text(l10n.coursesSortFree),
                              selected: _sort == 'free',
                              onSelected: (_) {
                                setState(() => _sort = 'free');
                                _reload();
                              },
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              avatar: Icon(
                                _bookmarkedOnly
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                size: 16,
                              ),
                              label: Text(l10n.coursesFilterBookmarked),
                              selected: _bookmarkedOnly,
                              onSelected: (v) {
                                setState(() => _bookmarkedOnly = v);
                                _reload();
                              },
                            ),
                            const SizedBox(width: 8),
                            FilterChip(
                              label: Text(l10n.coursesFilterMine),
                              selected: _mineOnly,
                              onSelected: (v) {
                                setState(() => _mineOnly = v);
                                _reload();
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (state is CoursesFeedLoading)
                        const SkeletonListView(itemCount: 4)
                      else if (state is CoursesFeedError)
                        ErrorStateView(
                          message: state.message,
                          onRetry: _reload,
                        )
                      else if (state is CoursesFeedEmpty)
                        EmptyStateView(
                          icon: Icons.menu_book_outlined,
                          title: l10n.coursesEmptyTitle,
                          ctaLabel: _hasActiveFilters
                              ? l10n.coursesResetFilters
                              : l10n.coursesEmptyCta,
                          onCtaPressed: _hasActiveFilters
                              ? _resetFilters
                              : _openCreateManual,
                        )
                      else if (state is CoursesFeedLoaded) ...[
                        if (state.feed.topCourses.isNotEmpty) ...[
                          SectionHeaderRow(title: l10n.topCoursesTitle),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 166,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: state.feed.topCourses.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (_, i) {
                                final c = state.feed.topCourses[i];
                                return SizedBox(
                                  width: 248,
                                  child: FeaturedCourseCard(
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
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 22),
                        ],
                        SectionHeaderRow(title: l10n.coursesAllTitle),
                        const SizedBox(height: 10),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final cols = AdaptiveBreakpoints.gridColumnsForWidth(
                              constraints.maxWidth,
                            );
                            if (cols == 1) {
                              return ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: state.feed.items.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, i) {
                                  final c = state.feed.items[i];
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
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: state.feed.items.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: 112,
                              ),
                              itemBuilder: (_, i) {
                                final c = state.feed.items[i];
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
                        ),
                        if (state.hasMore) ...[
                          const SizedBox(height: 14),
                          OutlinedButton(
                            onPressed: state.isLoadingMore
                                ? null
                                : () => context
                                    .read<CoursesFeedBloc>()
                                    .add(const CoursesFeedNextPageRequested()),
                            child: state.isLoadingMore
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
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.warningAmber.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: colors.warningAmber.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.monetization_on_rounded,
                              color: colors.warningAmber,
                              size: 36,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.walletTopUpBannerTitle,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.walletSimulatedNote,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: colors.warningAmber,
                                foregroundColor: theme.colorScheme.onSecondary,
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                              ),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const WalletPage(),
                                ),
                              ),
                              child: Text(l10n.walletTopUpButton),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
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
