import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ai_generation/presentation/pages/ai_course_generator_page.dart';
import '../bloc/courses_feed/courses_feed_bloc.dart';
import '../bloc/courses_feed/courses_feed_event.dart';
import '../bloc/courses_feed/courses_feed_state.dart';
import '../widgets/course_card_widget.dart';
import 'course_builder_page.dart';
import 'course_detail_page.dart';

/// Tab 2 («Курсы»): dedicated courses catalog with search, segmented
/// All / Mine / Bookmarked switcher, category & sort filters, Top Courses strip,
/// full list/grid, and clean creation sheet (AI or Manual).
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
      _segmentIndex = 0;
    });
    _reload();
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

  Future<void> _showCreateSheet() async {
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
                  fontWeight: FontWeight.w700,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navCourses),
        actions: [
          const NotificationsBellButton(),
          const SettingsHeaderButton(),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: HeaderIconActionButton(
              icon: Icons.add_rounded,
              tooltip: l10n.coursesCreateSheetTitle,
              iconColor: theme.colorScheme.primary,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.14),
              onPressed: _showCreateSheet,
            ),
          ),
        ],
      ),
      body: BlocConsumer<CoursesFeedBloc, CoursesFeedState>(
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
          final categories = _buildCategoryOptions(l10n);
          final showTopStrip = state is CoursesFeedLoaded &&
              state.feed.topCourses.isNotEmpty &&
              _segmentIndex == 0 &&
              _searchCtrl.text.trim().isEmpty &&
              _selectedCategory == null;

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: AdaptiveContentContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                      onChanged: (idx) {
                        setState(() => _segmentIndex = idx);
                        _reload();
                      },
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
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
                      if (showTopStrip) ...[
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
                        const SizedBox(height: 20),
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
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryOption {
  const _CategoryOption({required this.value, required this.label});

  final String? value;
  final String label;
}
