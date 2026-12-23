import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/guest_auth_guard.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/course_entities.dart';
import '../../domain/entities/review_entities.dart';
import '../bloc/course_detail/course_detail_bloc.dart';
import '../bloc/course_detail/course_detail_event.dart';
import '../bloc/course_detail/course_detail_state.dart';
import '../widgets/course_detail_header.dart';
import '../widgets/course_detail_tabs.dart';
import 'course_builder_page.dart';
import 'lesson_player_page.dart';

/// Course Detail page: cover hero with category badge, bookmark/share/offline
/// actions, 4-metric meta block, course progress card with trophy icon, 3 tabs
/// (About / Lessons & Modules / Reviews), and sticky bottom start/continue CTA.
class CourseDetailPage extends StatelessWidget {
  const CourseDetailPage({super.key, required this.courseId, this.heroTag});

  final String courseId;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CourseDetailBloc>(
      create: (_) =>
          sl<CourseDetailBloc>()..add(CourseDetailRequested(courseId)),
      child: _CourseDetailView(courseId: courseId, heroTag: heroTag),
    );
  }
}

class _CourseDetailView extends StatefulWidget {
  const _CourseDetailView({required this.courseId, this.heroTag});

  final String courseId;
  final String? heroTag;

  @override
  State<_CourseDetailView> createState() => _CourseDetailViewState();
}

class _CourseDetailViewState extends State<_CourseDetailView> {
  int _selectedTab = 0; // 0: Lessons/Modules, 1: About, 2: Reviews

  String _localizedSuccess(
    AppLocalizations l10n,
    CourseDetailActionSuccess kind,
  ) {
    switch (kind) {
      case CourseDetailActionSuccess.enrolled:
        return l10n.courseEnrolledSuccess;
      case CourseDetailActionSuccess.downloadedOffline:
        return l10n.courseOfflineSavedSuccess;
      case CourseDetailActionSuccess.removedOffline:
        return l10n.courseOfflineRemovedSuccess;
      case CourseDetailActionSuccess.bookmarked:
        return l10n.coursesBookmarkedSuccess;
      case CourseDetailActionSuccess.unbookmarked:
        return l10n.coursesUnbookmarkedSuccess;
      case CourseDetailActionSuccess.reviewSubmitted:
        return l10n.courseReviewSubmittedSuccess;
      case CourseDetailActionSuccess.reviewDeleted:
        return l10n.courseReviewDeletedSuccess;
    }
  }

  Future<void> _showShareSheet(
    BuildContext context,
    CourseDetailEntity course,
  ) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final shareSummary = [
      course.title,
      if (course.description.trim().isNotEmpty) course.description.trim(),
      '${l10n.commonLessonsCount(course.lessonsCount)} · ~${course.totalMinutes} ${l10n.commonMinutesShort} · ★ ${course.averageRating.toStringAsFixed(1)}',
    ].join('\n\n');

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.courseShareSheetTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (course.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      course.description.trim(),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.commonLessonsCount(course.lessonsCount)} · ~${course.totalMinutes} ${l10n.commonMinutesShort} · ★ ${course.averageRating.toStringAsFixed(1)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: shareSummary));
                if (!sheetCtx.mounted) return;
                Navigator.of(sheetCtx).pop();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.courseShareCopied)),
                );
              },
              icon: const Icon(Icons.copy_rounded),
              label: Text(l10n.courseShareCopyButton),
            ),
          ],
        ),
      ),
    );
  }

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
                    icon: AnimatedScale(
                      scale: star <= rating ? 1.12 : 0.92,
                      duration: AppMotion.resolve(context, AppMotion.quick),
                      curve: AppMotion.curve,
                      child: AppAnimatedSwitch(
                        duration: AppMotion.quick,
                        scaleBegin: 0.78,
                        child: Icon(
                          star <= rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          key: ValueKey<bool>(star <= rating),
                          color: colors.warningAmber,
                          size: 32,
                        ),
                      ),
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

  Future<void> _openEditCourse(String courseId) async {
    final updated = await Navigator.of(context).push<bool>(
      AppPageRoute(builder: (_) => CourseBuilderPage(courseId: courseId)),
    );
    if (updated == true && mounted) {
      context
          .read<CourseDetailBloc>()
          .add(CourseDetailRequested(widget.courseId));
    }
  }

  Future<void> _openLesson(
    String courseId,
    String lessonId, {
    CourseDetailEntity? course,
  }) async {
    final completed = await Navigator.of(context).push<bool>(
      AppPageRoute(
        builder: (_) => LessonPlayerPage(
          courseId: courseId,
          lessonId: lessonId,
          courseTitle: course?.title,
          courseLessons: course?.lessons,
        ),
      ),
    );
    if (completed == true && mounted) {
      context
          .read<CourseDetailBloc>()
          .add(CourseDetailRequested(widget.courseId));
    }
  }

  Future<void> _handlePrimaryAction(
    CourseDetailLoaded state,
    CourseDetailEntity course,
  ) async {
    if (!course.isEnrolled) {
      context.read<CourseDetailBloc>().add(const CourseEnrollRequested());
      return;
    }
    if (course.lessons.isEmpty) {
      setState(() => _selectedTab = 1);
      return;
    }
    final nextLesson = course.lessons.firstWhere(
      (l) => !l.isCompleted,
      orElse: () => course.lessons.first,
    );
    await _openLesson(course.id, nextLesson.id, course: course);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final currentUserId = context.read<AuthBloc>().state.user?.id;
    final isGuest = context.watch<AuthBloc>().state.isGuest;

    return BlocConsumer<CourseDetailBloc, CourseDetailState>(
      listener: (context, state) {
        if (state is CourseDetailLoaded) {
          if (state.actionError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.actionError!)),
            );
          } else if (state.actionSuccess != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_localizedSuccess(l10n, state.actionSuccess!)),
              ),
            );
          }
        }
      },
      builder: (context, state) {
        final loadedState = state is CourseDetailLoaded ? state : null;
        final loadedCourse = loadedState?.course;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.navCourses),
            actions: [
              if (loadedCourse != null && loadedState != null) ...[
                IconButton(
                  tooltip: l10n.courseShareAction,
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => _showShareSheet(context, loadedCourse),
                ),
                if (!isGuest) ...[
                  PressableScale(
                    pressedScale: 0.9,
                    enableHaptics: true,
                    child: IconButton(
                      tooltip: loadedCourse.isBookmarked
                          ? l10n.coursesBookmarkRemove
                          : l10n.coursesBookmarkAdd,
                      icon: AnimatedSwitcher(
                        duration: AppMotion.resolve(context, AppMotion.fast),
                        transitionBuilder: (child, anim) =>
                            ScaleTransition(scale: anim, child: child),
                        child: Icon(
                          loadedCourse.isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          key: ValueKey<bool>(loadedCourse.isBookmarked),
                          color: loadedCourse.isBookmarked
                              ? theme.colorScheme.primary
                              : null,
                        ),
                      ),
                      onPressed: loadedState.isTogglingBookmark
                          ? null
                          : () => context
                              .read<CourseDetailBloc>()
                              .add(const CourseBookmarkToggled()),
                    ),
                  ),
                  IconButton(
                    tooltip: loadedCourse.isDownloadedOffline
                        ? l10n.coursesDownloadedOffline
                        : l10n.coursesDownloadOffline,
                    icon: loadedState.isDownloadingOffline
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            loadedCourse.isDownloadedOffline
                                ? Icons.offline_pin_rounded
                                : Icons.download_for_offline_outlined,
                            color: loadedCourse.isDownloadedOffline
                                ? colors.success
                                : null,
                          ),
                    onPressed: loadedState.isDownloadingOffline
                        ? null
                        : () => context
                            .read<CourseDetailBloc>()
                            .add(const CourseOfflineDownloadToggled()),
                  ),
                  if (currentUserId != null &&
                      loadedCourse.authorId == currentUserId)
                    IconButton(
                      tooltip: l10n.commonEdit,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _openEditCourse(loadedCourse.id),
                    ),
                ],
              ],
            ],
          ),
          bottomNavigationBar: (loadedCourse == null || loadedState == null)
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border(top: BorderSide(color: colors.cardBorder)),
                    ),
                    child: Center(
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 840),
                        child: isGuest
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.warningAmber
                                          .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: colors.warningAmber
                                            .withValues(alpha: 0.32),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.lock_outline_rounded,
                                          size: 16,
                                          color: colors.warningAmber,
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            l10n.guestCourseBlockedNotice,
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  theme.colorScheme.onSurface,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  FilledButton.icon(
                                    onPressed: () async {
                                      final ok =
                                          await openAuthForGuest(context);
                                      if (ok && context.mounted) {
                                        context.read<CourseDetailBloc>().add(
                                              CourseDetailRequested(
                                                widget.courseId,
                                              ),
                                            );
                                      }
                                    },
                                    icon: const Icon(Icons.login_rounded),
                                    label: Text(l10n.guestSignInToStart),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    l10n.guestSignInToSaveProgress,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                ],
                              )
                            : SizedBox(
                                width: double.infinity,
                                child: PressableScale(
                                  enabled: !loadedState.isEnrolling,
                                  pressedScale: 0.96,
                                  enableHaptics: true,
                                  child: AnimatedOpacity(
                                    opacity:
                                        loadedState.isEnrolling ? 0.72 : 1.0,
                                    duration: AppMotion.resolve(
                                      context,
                                      AppMotion.fast,
                                    ),
                                    curve: AppMotion.curve,
                                    child: FilledButton.icon(
                                      onPressed: loadedState.isEnrolling
                                          ? null
                                          : () => _handlePrimaryAction(
                                                loadedState,
                                                loadedCourse,
                                              ),
                                      icon: AppAnimatedSwitch(
                                        duration: AppMotion.fast,
                                        scaleBegin: 0.85,
                                        child: loadedState.isEnrolling
                                            ? const SizedBox(
                                                key: ValueKey<String>(
                                                  'cta_busy',
                                                ),
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                ),
                                              )
                                            : Icon(
                                                loadedCourse.isEnrolled
                                                    ? Icons.play_arrow_rounded
                                                    : (loadedCourse.priceCoins >
                                                            0
                                                        ? Icons
                                                            .lock_open_rounded
                                                        : Icons
                                                            .school_outlined),
                                                key: ValueKey<String>(
                                                  '${loadedCourse.isEnrolled}_${loadedCourse.priceCoins > 0}',
                                                ),
                                              ),
                                      ),
                                      label: AppAnimatedSwitch(
                                        duration: AppMotion.fast,
                                        child: Text(
                                          !loadedCourse.isEnrolled &&
                                                  loadedCourse.priceCoins > 0
                                              ? l10n.courseBuyAndStart(
                                                  loadedCourse.priceCoins,
                                                )
                                              : (loadedCourse.isEnrolled &&
                                                      loadedCourse
                                                              .progressPercent >
                                                          0
                                                  ? l10n.courseContinueButton
                                                  : l10n.courseStartButton),
                                          key: ValueKey<String>(
                                            '${loadedCourse.isEnrolled}_${loadedCourse.priceCoins}_${loadedCourse.progressPercent > 0}',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
          body: Builder(
            builder: (context) {
              final Widget body;
              if (state is CourseDetailLoading) {
                body = const AdaptiveContentContainer(
                  key: ValueKey<String>('course_loading'),
                  maxWidth: 840,
                  child: SkeletonListView(itemCount: 4),
                );
              } else if (state is CourseDetailError) {
                body = ErrorStateView(
                  key: const ValueKey<String>('course_error'),
                  message: state.message,
                  onRetry: () => context
                      .read<CourseDetailBloc>()
                      .add(CourseDetailRequested(widget.courseId)),
                );
              } else if (state is! CourseDetailLoaded) {
                body = const SizedBox.shrink(
                  key: ValueKey<String>('course_idle'),
                );
              } else {
                final course = state.course;
                final reviews = state.reviews;

                body = SingleChildScrollView(
                  key: const ValueKey<String>('course_loaded'),
                  child: AdaptiveContentContainer(
                    maxWidth: 840,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CourseDetailHeroCard(
                          course: course,
                          heroTag: widget.heroTag,
                        ),
                        const SizedBox(height: 14),
                        CourseMetaBar(course: course),
                        if (!isGuest) ...[
                          const SizedBox(height: 14),
                          CourseProgressCard(course: course),
                        ],
                        const SizedBox(height: 18),
                        CourseDetailTabBar(
                          selectedIndex: _selectedTab,
                          lessonsCount: course.lessons.length,
                          reviewsCount: reviews.reviewsCount,
                          onSelected: (idx) =>
                              setState(() => _selectedTab = idx),
                        ),
                        const SizedBox(height: 16),
                        AppAnimatedSwitch(
                          duration: AppMotion.standard,
                          alignment: Alignment.topCenter,
                          slideBegin: const Offset(0.03, 0),
                          child: KeyedSubtree(
                            key: ValueKey<int>(_selectedTab),
                            child: _selectedTab == 0
                                ? CourseLessonsTab(
                                    course: course,
                                    isGuest: isGuest,
                                    onLessonTap: (lesson) async {
                                      if (isGuest) {
                                        final ok =
                                            await requireRegisteredUserOrPrompt(
                                          context,
                                          reason:
                                              l10n.guestCourseBlockedNotice,
                                        );
                                        if (ok && context.mounted) {
                                          context
                                              .read<CourseDetailBloc>()
                                              .add(
                                                CourseDetailRequested(
                                                  widget.courseId,
                                                ),
                                              );
                                        }
                                        return;
                                      }
                                      await _openLesson(
                                        course.id,
                                        lesson.id,
                                        course: course,
                                      );
                                    },
                                  )
                                : _selectedTab == 1
                                    ? CourseAboutTab(
                                        course: course,
                                        isGuest: isGuest,
                                        isDownloadingOffline:
                                            state.isDownloadingOffline,
                                        onToggleOffline: () => context
                                            .read<CourseDetailBloc>()
                                            .add(
                                              const CourseOfflineDownloadToggled(),
                                            ),
                                      )
                                    : CourseReviewsTab(
                                        reviews: reviews,
                                        currentUserId: currentUserId,
                                        isGuest: isGuest,
                                        isSubmitting: state.isSubmittingReview,
                                        onWriteOrEditReview:
                                            (existing) async {
                                          if (isGuest) {
                                            final ok =
                                                await requireRegisteredUserOrPrompt(
                                              context,
                                              reason: l10n
                                                  .guestCourseBlockedNotice,
                                            );
                                            if (ok && context.mounted) {
                                              context
                                                  .read<CourseDetailBloc>()
                                                  .add(
                                                    CourseDetailRequested(
                                                      widget.courseId,
                                                    ),
                                                  );
                                            }
                                            return;
                                          }
                                          await _showReviewDialog(
                                            context,
                                            existing: existing,
                                          );
                                        },
                                        onDeleteMyReview: () => context
                                            .read<CourseDetailBloc>()
                                            .add(const CourseMyReviewDeleted()),
                                      ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return AppAnimatedSwitch(
                alignment: Alignment.topCenter,
                child: body,
              );
            },
          ),
        );
      },
    );
  }
}
