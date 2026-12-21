import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/course_entities.dart';
import '../../domain/entities/lesson_entities.dart';
import '../../domain/entities/review_entities.dart';

/// 3-tab selector: «О курсе», «Занятия», «Отзывы».
class CourseDetailTabBar extends StatelessWidget {
  const CourseDetailTabBar({
    super.key,
    required this.selectedIndex,
    required this.lessonsCount,
    required this.reviewsCount,
    required this.onSelected,
  });

  final int selectedIndex;
  final int lessonsCount;
  final int reviewsCount;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    final tabs = [
      l10n.courseTabAbout,
      '${l10n.courseTabLessons} ($lessonsCount)',
      '${l10n.courseTabReviews} ($reviewsCount)',
    ];

    final safeIndex = selectedIndex.clamp(0, tabs.length - 1);
    final alignX = tabs.length <= 1
        ? 0.0
        : -1.0 + (2.0 * safeIndex / (tabs.length - 1));

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.cardBorder)),
      ),
      child: Stack(
        children: [
          Row(
            children: List.generate(tabs.length, (idx) {
              final isSelected = idx == safeIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onSelected(idx),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: AnimatedDefaultTextStyle(
                      duration: AppMotion.resolve(context, AppMotion.fast),
                      curve: AppMotion.curve,
                      style: (theme.textTheme.labelLarge ?? const TextStyle())
                          .copyWith(
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                      ),
                      child: Text(
                        tabs[idx],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedAlign(
              alignment: Alignment(alignX, 0),
              duration: AppMotion.resolve(context, AppMotion.standard),
              curve: AppMotion.curve,
              child: FractionallySizedBox(
                widthFactor: 1 / tabs.length,
                child: AnimatedContainer(
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  curve: AppMotion.curve,
                  height: 2.5,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tab 0: «О курсе».
class CourseAboutTab extends StatelessWidget {
  const CourseAboutTab({
    super.key,
    required this.course,
    required this.onToggleOffline,
    this.isDownloadingOffline = false,
  });

  final CourseDetailEntity course;
  final VoidCallback onToggleOffline;
  final bool isDownloadingOffline;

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.courseAboutDescriptionTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  course.description.trim().isEmpty
                      ? l10n.courseAboutNoDescription
                      : course.description.trim(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: theme.colorScheme.onSurface.withValues(
                      alpha: course.description.trim().isEmpty ? 0.6 : 0.9,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.courseAboutDetailsTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _DetailPill(
                      icon: Icons.person_outline_rounded,
                      label: l10n.coursesAuthorPrefix(course.authorName),
                    ),
                    if (course.enrolledCount > 0)
                      _DetailPill(
                        icon: Icons.group_outlined,
                        label: l10n.courseEnrolledStudents(course.enrolledCount),
                      ),
                    _DetailPill(
                      icon: Icons.bar_chart_rounded,
                      label: _localizedDifficulty(l10n, course.difficulty),
                    ),
                    _DetailPill(
                      icon: Icons.schedule_outlined,
                      label: '~${course.totalMinutes} ${l10n.commonMinutesShort}',
                    ),
                    if (course.modules.isNotEmpty)
                      _DetailPill(
                        icon: Icons.folder_copy_outlined,
                        label: l10n.commonModulesCount(course.modules.length),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: colors.cardBorder),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: AppAnimatedSwitch(
                    duration: AppMotion.fast,
                    scaleBegin: 0.85,
                    child: Icon(
                      course.isDownloadedOffline
                          ? Icons.offline_pin_rounded
                          : Icons.download_for_offline_outlined,
                      key: ValueKey<bool>(course.isDownloadedOffline),
                      color: course.isDownloadedOffline
                          ? colors.success
                          : theme.colorScheme.primary,
                    ),
                  ),
                  title: AppAnimatedSwitch(
                    duration: AppMotion.fast,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      course.isDownloadedOffline
                          ? l10n.coursesDownloadedOffline
                          : l10n.coursesDownloadOffline,
                      key: ValueKey<bool>(course.isDownloadedOffline),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  trailing: AppAnimatedSwitch(
                    duration: AppMotion.fast,
                    scaleBegin: 0.82,
                    child: isDownloadingOffline
                        ? const SizedBox(
                            key: ValueKey<String>('dl_busy'),
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            course.isDownloadedOffline
                                ? Icons.check_circle_rounded
                                : Icons.chevron_right_rounded,
                            key: ValueKey<bool>(course.isDownloadedOffline),
                            color: course.isDownloadedOffline
                                ? colors.success
                                : null,
                          ),
                  ),
                  onTap: isDownloadingOffline ? null : onToggleOffline,
                ),
              ],
            ),
          ),
        ),
        if (course.tags.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.courseAboutTagsTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: course.tags
                        .map((tag) => Chip(label: Text('#$tag')))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DetailPill extends StatelessWidget {
  const _DetailPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tab 1: «Занятия / Модули».
class CourseLessonsTab extends StatelessWidget {
  const CourseLessonsTab({
    super.key,
    required this.course,
    required this.onLessonTap,
  });

  final CourseDetailEntity course;
  final ValueChanged<LessonSummaryEntity> onLessonTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (course.lessons.isEmpty) {
      return EmptyStateView(
        icon: Icons.menu_book_outlined,
        title: l10n.coursesNoLessonsYet,
      );
    }

    if (course.modules.isEmpty) {
      return Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var i = 0; i < course.lessons.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              _LessonCardRow(
                lesson: course.lessons[i],
                displayNumber: course.lessons[i].orderIndex > 0
                    ? course.lessons[i].orderIndex
                    : i + 1,
                onTap: () => onLessonTap(course.lessons[i]),
              ),
            ],
          ],
        ),
      );
    }

    final sortedModules = [...course.modules]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    final byModule = <String, List<LessonSummaryEntity>>{};
    final ungrouped = <LessonSummaryEntity>[];
    final knownModuleIds = sortedModules.map((m) => m.id).toSet();

    for (final lesson in course.lessons) {
      final modId = lesson.moduleId;
      if (modId != null && knownModuleIds.contains(modId)) {
        byModule.putIfAbsent(modId, () => []).add(lesson);
      } else {
        ungrouped.add(lesson);
      }
    }

    return Column(
      children: [
        for (var mIdx = 0; mIdx < sortedModules.length; mIdx++)
          _ModuleGroupCard(
            title:
                '${sortedModules[mIdx].orderIndex}. ${sortedModules[mIdx].title}',
            lessons: byModule[sortedModules[mIdx].id] ?? const [],
            initiallyExpanded: mIdx == 0,
            onLessonTap: onLessonTap,
          ),
        if (ungrouped.isNotEmpty)
          _ModuleGroupCard(
            title: l10n.courseOtherLessonsModule,
            lessons: ungrouped,
            initiallyExpanded: sortedModules.isEmpty,
            onLessonTap: onLessonTap,
          ),
      ],
    );
  }
}

class _ModuleGroupCard extends StatefulWidget {
  const _ModuleGroupCard({
    required this.title,
    required this.lessons,
    required this.initiallyExpanded,
    required this.onLessonTap,
  });

  final String title;
  final List<LessonSummaryEntity> lessons;
  final bool initiallyExpanded;
  final ValueChanged<LessonSummaryEntity> onLessonTap;

  @override
  State<_ModuleGroupCard> createState() => _ModuleGroupCardState();
}

class _ModuleGroupCardState extends State<_ModuleGroupCard> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lessons = widget.lessons;
    final onLessonTap = widget.onLessonTap;
    final totalMin = lessons.fold<int>(0, (s, l) => s + l.estimatedMinutes);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.folder_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${l10n.commonLessonsCount(lessons.length)} · ~${totalMin > 0 ? totalMin : lessons.length * 5} ${l10n.commonMinutesShort}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0.0,
                      duration: AppMotion.resolve(context, AppMotion.standard),
                      curve: AppMotion.curve,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.68),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AppCollapsibleSection(
              expanded: _expanded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (lessons.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                      child: Text(
                        l10n.coursesNoLessonsYet,
                        style: theme.textTheme.bodySmall,
                      ),
                    )
                  else
                    for (var i = 0; i < lessons.length; i++) ...[
                      const Divider(height: 1),
                      _LessonCardRow(
                        lesson: lessons[i],
                        displayNumber: lessons[i].orderIndex > 0
                            ? lessons[i].orderIndex
                            : i + 1,
                        onTap: () => onLessonTap(lessons[i]),
                      ),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonCardRow extends StatelessWidget {
  const _LessonCardRow({
    required this.lesson,
    required this.displayNumber,
    required this.onTap,
  });

  final LessonSummaryEntity lesson;
  final int displayNumber;
  final VoidCallback onTap;

  IconData _lessonTypeIcon(String type) {
    switch (type) {
      case 'practice':
        return Icons.code_rounded;
      case 'quiz':
        return Icons.quiz_outlined;
      default:
        return Icons.menu_book_outlined;
    }
  }

  String _lessonTypeLabel(AppLocalizations l10n, String type) {
    switch (type) {
      case 'practice':
        return l10n.lessonTypePractice;
      case 'quiz':
        return l10n.lessonTypeQuiz;
      default:
        return l10n.lessonTypeTheory;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final accent =
        lesson.isCompleted ? colors.success : theme.colorScheme.primary;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(
        _lessonTypeIcon(lesson.lessonType),
        color: accent,
        size: 22,
      ),
      title: Text(
        '$displayNumber. ${lesson.title}',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${_lessonTypeLabel(l10n, lesson.lessonType)} · ${lesson.estimatedMinutes} ${l10n.commonMinutesShort} · +${lesson.rewardCoins} ${l10n.commonCoinsShort}',
      ),
      trailing: lesson.isCompleted
          ? Icon(Icons.check_circle_rounded, color: colors.success)
          : const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

/// Tab 2: «Отзывы» (1–5★ summary + add/edit/delete own review).
class CourseReviewsTab extends StatelessWidget {
  const CourseReviewsTab({
    super.key,
    required this.reviews,
    required this.currentUserId,
    required this.isSubmitting,
    required this.onWriteOrEditReview,
    required this.onDeleteMyReview,
  });

  final CourseReviewsListEntity reviews;
  final String? currentUserId;
  final bool isSubmitting;
  final ValueChanged<CourseReviewEntity?> onWriteOrEditReview;
  final VoidCallback onDeleteMyReview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    CourseReviewEntity? myReview;
    if (currentUserId != null) {
      for (final r in reviews.items) {
        if (r.userId == currentUserId) {
          myReview = r;
          break;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: colors.warningAmber,
                          size: 28,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          reviews.averageRating.toStringAsFixed(1),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.courseTabReviews}: ${reviews.reviewsCount}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.68),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: isSubmitting
                      ? null
                      : () => onWriteOrEditReview(myReview),
                  icon: const Icon(Icons.rate_review_outlined),
                  label: Text(
                    myReview == null
                        ? l10n.coursesWriteReview
                        : l10n.coursesEditReview,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (reviews.items.isEmpty)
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: theme.colorScheme.primary
                                .withValues(alpha: 0.14),
                            child: Text(
                              review.userName.isNotEmpty
                                  ? review.userName[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  review.userName,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(
                                    5,
                                    (i) => Icon(
                                      i < review.rating
                                          ? Icons.star_rounded
                                          : Icons.star_border_rounded,
                                      size: 15,
                                      color: colors.warningAmber,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isMine) ...[
                            IconButton(
                              tooltip: l10n.coursesEditReview,
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: isSubmitting
                                  ? null
                                  : () => onWriteOrEditReview(review),
                            ),
                            IconButton(
                              tooltip: l10n.commonDelete,
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: isSubmitting ? null : onDeleteMyReview,
                            ),
                          ],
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
    );
  }
}
