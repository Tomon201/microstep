import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ai_generation/presentation/pages/ai_course_page.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../mistakes/presentation/pages/mistakes_workout_page.dart';
import '../../../profile/presentation/pages/wallet_page.dart';
import '../../../quizlet/presentation/pages/module_detail_page.dart';
import '../../domain/entities/course_entities.dart';
import '../bloc/courses_feed/courses_feed_bloc.dart';
import '../bloc/courses_feed/courses_feed_event.dart';
import '../bloc/courses_feed/courses_feed_state.dart';
import '../widgets/course_card_widget.dart';
import 'course_detail_page.dart';
import 'course_editor_page.dart';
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
  String _sort = 'newest';
  bool _mineOnly = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _reload() {
    final q = _searchCtrl.text.trim();
    context.read<CoursesFeedBloc>().add(
          CoursesFeedRequested(
            query: q.isEmpty ? null : q,
            sort: _sort,
            mineOnly: _mineOnly,
          ),
        );
  }

  void _openContinueItem(ContinueLearningEntity item) {
    if (item.isCourse) {
      if (item.nextLessonId != null && item.nextLessonId!.isNotEmpty) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LessonPlayerPage(
              courseId: item.id,
              lessonId: item.nextLessonId!,
            ),
          ),
        );
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CourseDetailPage(courseId: item.id),
          ),
        );
      }
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ModuleDetailPage(moduleId: item.id),
        ),
      );
    }
  }

  Future<void> _openCreateManual() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CourseEditorPage()),
    );
    if (created == true && mounted) _reload();
  }

  Future<void> _openCreateAi() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AiCoursePage()),
    );
    if (created == true && mounted) _reload();
  }

  Future<void> _openMistakes() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MistakesWorkoutPage()),
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.menu_book_rounded, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(l10n.appTitle),
          ],
        ),
        actions: [
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: CoinsBalancePill(
                  balance: authState.user?.coinsBalance ?? 0,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WalletPage()),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CoursesFeedBloc, CoursesFeedState>(
        builder: (context, state) {
          final authUser = context.watch<AuthBloc>().state.user;
          final continueItem = state is CoursesFeedLoaded
              ? state.feed.continueItem
              : (state is CoursesFeedEmpty ? state.continueItem : null);
          final pendingMistakes = state is CoursesFeedLoaded
              ? state.feed.pendingMistakesCount
              : (state is CoursesFeedEmpty ? state.pendingMistakesCount : 0);

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: AdaptiveContentContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (continueItem != null) ...[
                      ContinueLearningCard(
                        item: continueItem,
                        streakDays: authUser?.currentStreak,
                        onContinuePressed: () =>
                            _openContinueItem(continueItem),
                      ),
                      const SizedBox(height: 14),
                    ],
                    // 4 Quick Action Tiles matching Photo 14
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.auto_awesome_rounded,
                            color: colors.warningAmber,
                            label: l10n.coursesAiBadge,
                            onTap: _openCreateAi,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.add_box_outlined,
                            color: theme.colorScheme.primary,
                            label: l10n.coursesEmptyCta,
                            onTap: _openCreateManual,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.healing_outlined,
                            color: pendingMistakes > 0
                                ? theme.colorScheme.error
                                : colors.success,
                            label: pendingMistakes > 0
                                ? '${l10n.mistakesWorkoutTitle} ($pendingMistakes)'
                                : l10n.mistakesWorkoutTitle,
                            onTap: _openMistakes,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchCtrl,
                      onSubmitted: (_) => _reload(),
                      decoration: InputDecoration(
                        hintText: l10n.coursesSearchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.arrow_forward_rounded),
                          onPressed: _reload,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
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
                        ctaLabel: l10n.coursesEmptyCta,
                        onCtaPressed: _openCreateManual,
                      )
                    else if (state is CoursesFeedLoaded) ...[
                      if (state.feed.topCourses.isNotEmpty) ...[
                        SectionHeaderRow(title: l10n.topCoursesTitle),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 158,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.feed.topCourses.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, i) {
                              final c = state.feed.topCourses[i];
                              return SizedBox(
                                width: 240,
                                child: FeaturedCourseCard(
                                  course: c,
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          CourseDetailPage(courseId: c.id),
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
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          CourseDetailPage(courseId: c.id),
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
                              mainAxisExtent: 108,
                            ),
                            itemBuilder: (_, i) {
                              final c = state.feed.items[i];
                              return CourseCardWidget(
                                course: c,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        CourseDetailPage(courseId: c.id),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 20),
                    // Warm amber wallet promo banner matching Photo 14 bottom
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
                                  l10n.walletTitle,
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
                            child: Text(l10n.profileGetCoinsButton),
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
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TintedIconBadge(
                icon: icon,
                color: color,
                size: 40,
                iconSize: 20,
                borderRadius: 12,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
