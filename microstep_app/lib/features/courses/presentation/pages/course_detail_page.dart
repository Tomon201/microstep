import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/review_entities.dart';
import '../bloc/course_detail/course_detail_bloc.dart';
import '../bloc/course_detail/course_detail_event.dart';
import '../bloc/course_detail/course_detail_state.dart';
import 'lesson_player_page.dart';

/// Course Detail page styled after Photos 8, 9 & 15: Hero cover card, 4-stat
/// strip, progress card with trophy icon, 3-tab segmented switch (Lessons /
/// Reviews / About), and sticky bottom CTA bar.
class CourseDetailPage extends StatelessWidget {
  const CourseDetailPage({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CourseDetailBloc>(
      create: (_) =>
          sl<CourseDetailBloc>()..add(CourseDetailRequested(courseId)),
      child: _CourseDetailView(courseId: courseId),
    );
  }
}

class _CourseDetailView extends StatefulWidget {
  const _CourseDetailView({required this.courseId});

  final String courseId;

  @override
  State<_CourseDetailView> createState() => _CourseDetailViewState();
}

class _CourseDetailViewState extends State<_CourseDetailView> {
  int _selectedSection = 0; // 0: Lessons, 1: Reviews

  Future<void> _showReviewDialog(
    BuildContext context, {
    CourseReviewEntity? existing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final colors = context.microstepColors;
    final commentCtrl = TextEditingController(text: existing?.comment ?? '');
    var rating = existing?.rating ?? 5;

    await showDialogWithControllers<void>(
      context: context,
      controllers: [commentCtrl],
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? l10n.coursesWriteReview : l10n.coursesEditReview,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final star = index + 1;
                  return IconButton(
                    onPressed: () => setDialogState(() => rating = star),
                    icon: Icon(
                      star <= rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: colors.warningAmber,
                      size: 32,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: InputDecoration(hintText: l10n.coursesReviewHint),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () {
                context.read<CourseDetailBloc>().add(
                      CourseReviewSubmitted(
                        rating: rating,
                        comment: commentCtrl.text.trim(),
                        isUpdate: existing != null,
                      ),
                    );
                Navigator.of(dialogCtx).pop();
              },
              child: Text(l10n.coursesSubmitReview),
            ),
          ],
        ),
      ),
    );
  }

  String _localizedDifficulty(AppLocalizations l10n, String raw) {
    switch (raw) {
      case 'intermediate':
        return l10n.difficultyIntermediate;
      case 'advanced':
        return l10n.difficultyAdvanced;
      default:
        return l10n.difficultyBeginner;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final currentUserId = context.read<AuthBloc>().state.user?.id;

    return BlocConsumer<CourseDetailBloc, CourseDetailState>(
      listener: (context, state) {
        if (state is CourseDetailLoaded) {
          if (state.actionError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.actionError!)),
            );
          } else if (state.actionSuccessMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.actionSuccessMessage!)),
            );
          }
        }
      },
      builder: (context, state) {
        final loadedCourse = state is CourseDetailLoaded ? state.course : null;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.navCourses),
            actions: [
              if (loadedCourse != null)
                IconButton(
                  tooltip: loadedCourse.isDownloadedOffline
                      ? l10n.coursesDownloadedOffline
                      : l10n.coursesDownloadOffline,
                  icon: Icon(
                    loadedCourse.isDownloadedOffline
                        ? Icons.offline_pin_rounded
                        : Icons.download_for_offline_outlined,
                    color: loadedCourse.isDownloadedOffline
                        ? colors.success
                        : null,
                  ),
                  onPressed: () => context
                      .read<CourseDetailBloc>()
                      .add(const CourseOfflineDownloadToggled()),
                ),
            ],
          ),
          bottomNavigationBar: loadedCourse == null
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border(top: BorderSide(color: colors.cardBorder)),
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 840),
                      child: FilledButton.icon(
                        onPressed: () async {
                          if (!loadedCourse.isEnrolled) {
                            context
                                .read<CourseDetailBloc>()
                                .add(const CourseEnrollRequested());
                            return;
                          }
                          if (loadedCourse.lessons.isEmpty) return;
                          final nextLesson = loadedCourse.lessons.firstWhere(
                            (l) => !l.isCompleted,
                            orElse: () => loadedCourse.lessons.first,
                          );
                          final done = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(
                              builder: (_) => LessonPlayerPage(
                                courseId: loadedCourse.id,
                                lessonId: nextLesson.id,
                              ),
                            ),
                          );
                          if (done == true && context.mounted) {
                            context
                                .read<CourseDetailBloc>()
                                .add(CourseDetailRequested(widget.courseId));
                          }
                        },
                        icon: Icon(
                          loadedCourse.isEnrolled
                              ? Icons.play_arrow_rounded
                              : Icons.school_outlined,
                        ),
                        label: Text(
                          loadedCourse.isEnrolled
                              ? l10n.continueLearning
                              : l10n.coursesEnrollButton,
                        ),
                      ),
                    ),
                  ),
                ),
          body: Builder(
            builder: (context) {
              if (state is CourseDetailLoading) {
                return const AdaptiveContentContainer(
                  maxWidth: 840,
                  child: SkeletonListView(itemCount: 4),
                );
              }
              if (state is CourseDetailError) {
                return ErrorStateView(
                  message: state.message,
                  onRetry: () => context
                      .read<CourseDetailBloc>()
                      .add(CourseDetailRequested(widget.courseId)),
                );
              }
              if (state is! CourseDetailLoaded) return const SizedBox.shrink();

              final course = state.course;
              final reviews = state.reviews;
              CourseReviewEntity? myReview;
              if (currentUserId != null) {
                for (final r in reviews.items) {
                  if (r.userId == currentUserId) {
                    myReview = r;
                    break;
                  }
                }
              }

              final totalMinutes = course.lessons.fold<int>(
                0,
                (sum, l) => sum + l.estimatedMinutes,
              );

              return SingleChildScrollView(
                child: AdaptiveContentContainer(
                  maxWidth: 840,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Hero Cover Banner (Photo 15)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              theme.colorScheme.primary,
                              theme.colorScheme.primary.withValues(alpha: 0.72),
                            ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.22),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    course.category,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (course.isAiGenerated)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.warningAmber,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      l10n.coursesAiBadge,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              course.title,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (course.description.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                course.description,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Text(
                              l10n.coursesAuthorPrefix(course.authorName),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      // 4-metric info bar (Photo 15)
                      Row(
                        children: [
                          Expanded(
                            child: _MiniMetric(
                              icon: Icons.layers_outlined,
                              label: l10n.commonLessonsCount(
                                course.lessonsCount,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _MiniMetric(
                              icon: Icons.schedule_outlined,
                              label:
                                  '~${totalMinutes > 0 ? totalMinutes : course.lessonsCount * 5} ${l10n.commonMinutesShort}',
                            ),
                          ),
                          Expanded(
                            child: _MiniMetric(
                              icon: Icons.bar_chart_rounded,
                              label: _localizedDifficulty(
                                l10n,
                                course.difficulty,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _MiniMetric(
                              icon: Icons.star_rounded,
                              iconColor: colors.warningAmber,
                              label:
                                  '${course.averageRating.toStringAsFixed(1)} (${course.reviewsCount})',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Course Progress Card with trophy icon (Photo 15)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          l10n.coursesProgressLabel(
                                            course.progressPercent.round(),
                                          ),
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          course.priceCoins == 0
                                              ? l10n.commonFree
                                              : '${course.priceCoins} ${l10n.commonCoinsShort}',
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: course.priceCoins == 0
                                                ? colors.success
                                                : colors.warningAmber,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    LinearProgressIndicator(
                                      value: (course.progressPercent / 100.0)
                                          .clamp(0.0, 1.0),
                                      minHeight: 8,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              TintedIconBadge(
                                icon: Icons.emoji_events_outlined,
                                color: colors.warningAmber,
                                size: 46,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      // Segmented Switch: Lessons | Reviews (Photo 8/9/15)
                      SegmentedButton<int>(
                        segments: [
                          ButtonSegment(
                            value: 0,
                            label: Text(
                              '${l10n.coursesLessonsSection} (${course.lessons.length})',
                            ),
                          ),
                          ButtonSegment(
                            value: 1,
                            label: Text(
                              '${l10n.coursesReviewsSection} (${reviews.reviewsCount})',
                            ),
                          ),
                        ],
                        selected: {_selectedSection},
                        onSelectionChanged: (sel) =>
                            setState(() => _selectedSection = sel.first),
                      ),
                      const SizedBox(height: 16),
                      if (_selectedSection == 0) ...[
                        if (state.hasNoLessons)
                          EmptyStateView(
                            icon: Icons.menu_book_outlined,
                            title: l10n.coursesNoLessonsYet,
                          )
                        else
                          ...course.lessons.map((lesson) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 4,
                                  ),
                                  leading: Container(
                                    width: 38,
                                    height: 38,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: (lesson.isCompleted
                                              ? colors.success
                                              : theme.colorScheme.primary)
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${lesson.orderIndex + 1}',
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: lesson.isCompleted
                                            ? colors.success
                                            : theme.colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    lesson.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${lesson.estimatedMinutes} ${l10n.commonMinutesShort} · +${lesson.rewardCoins} ${l10n.commonCoinsShort}',
                                  ),
                                  trailing: lesson.isCompleted
                                      ? Icon(
                                          Icons.check_circle_rounded,
                                          color: colors.success,
                                        )
                                      : const Icon(Icons.chevron_right_rounded),
                                  onTap: () async {
                                    final completed =
                                        await Navigator.of(context).push<bool>(
                                      MaterialPageRoute(
                                        builder: (_) => LessonPlayerPage(
                                          courseId: course.id,
                                          lessonId: lesson.id,
                                        ),
                                      ),
                                    );
                                    if (completed == true && context.mounted) {
                                      context.read<CourseDetailBloc>().add(
                                            CourseDetailRequested(
                                              widget.courseId,
                                            ),
                                          );
                                    }
                                  },
                                ),
                              ),
                            );
                          }),
                      ] else ...[
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            onPressed: state.isSubmittingReview
                                ? null
                                : () => _showReviewDialog(
                                      context,
                                      existing: myReview,
                                    ),
                            icon: const Icon(Icons.rate_review_outlined),
                            label: Text(
                              myReview == null
                                  ? l10n.coursesWriteReview
                                  : l10n.coursesEditReview,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (state.hasNoReviews)
                          EmptyStateView(
                            icon: Icons.reviews_outlined,
                            title: l10n.reviewsEmptyTitle,
                          )
                        else
                          ...reviews.items.map((review) {
                            final isMine = review.userId == currentUserId;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 16,
                                            backgroundColor: theme
                                                .colorScheme.primary
                                                .withValues(alpha: 0.14),
                                            child: Text(
                                              review.userName.isNotEmpty
                                                  ? review.userName[0]
                                                      .toUpperCase()
                                                  : '?',
                                              style: TextStyle(
                                                color:
                                                    theme.colorScheme.primary,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  review.userName,
                                                  style: theme
                                                      .textTheme.titleSmall
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: List.generate(
                                                    5,
                                                    (i) => Icon(
                                                      i < review.rating
                                                          ? Icons.star_rounded
                                                          : Icons
                                                              .star_border_rounded,
                                                      size: 15,
                                                      color:
                                                          colors.warningAmber,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (isMine)
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete_outline,
                                              ),
                                              onPressed: () => context
                                                  .read<CourseDetailBloc>()
                                                  .add(
                                                    const CourseMyReviewDeleted(),
                                                  ),
                                            ),
                                        ],
                                      ),
                                      if (review.comment.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(review.comment),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.icon,
    required this.label,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: iconColor ?? theme.colorScheme.onSurface.withValues(alpha: 0.7),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
