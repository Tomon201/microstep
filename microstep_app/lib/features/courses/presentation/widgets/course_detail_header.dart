import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/course_entities.dart';

/// Hero cover banner with category badge, optional AI/Offline badges,
/// cover image (with dark gradient scrim) or teal gradient fallback, and author.
class CourseDetailHeroCard extends StatelessWidget {
  const CourseDetailHeroCard({
    super.key,
    required this.course,
    this.heroTag,
  });

  final CourseDetailEntity course;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final hasCover =
        course.coverUrl != null && course.coverUrl!.trim().isNotEmpty;

    final card = ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.primary.withValues(alpha: 0.72),
                  ],
                ),
              ),
            ),
          ),
          if (hasCover)
            Positioned.fill(
              child: Image.network(
                course.coverUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          if (hasCover)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.45),
                      Colors.black.withValues(alpha: 0.76),
                    ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.warningAmber,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 13,
                              color: Colors.black,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              course.averageRating.toStringAsFixed(1),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.black,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (course.priceCoins > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${course.priceCoins} ₸',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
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
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    if (course.isDownloadedOffline)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.success,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          l10n.coursesOfflineBadge,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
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
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: Colors.white.withValues(alpha: 0.24),
                      backgroundImage: course.authorAvatarUrl != null &&
                              course.authorAvatarUrl!.isNotEmpty
                          ? NetworkImage(course.authorAvatarUrl!)
                          : null,
                      child: (course.authorAvatarUrl == null ||
                              course.authorAvatarUrl!.isEmpty)
                          ? Text(
                              course.authorName.isNotEmpty
                                  ? course.authorName[0].toUpperCase()
                                  : '?',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.coursesAuthorPrefix(course.authorName),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (heroTag != null) {
      return Hero(
        tag: heroTag!,
        child: Material(type: MaterialType.transparency, child: card),
      );
    }
    return card;
  }
}

/// 4-metric info strip: lessons, duration, difficulty level, rating ★.
class CourseMetaBar extends StatelessWidget {
  const CourseMetaBar({super.key, required this.course});

  final CourseDetailEntity course;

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
    final colors = context.microstepColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _MiniMetric(
              icon: Icons.layers_outlined,
              label: l10n.commonLessonsCount(course.lessonsCount),
            ),
          ),
          Expanded(
            child: _MiniMetric(
              icon: Icons.schedule_outlined,
              label: '~${course.totalMinutes} ${l10n.commonMinutesShort}',
            ),
          ),
          Expanded(
            child: _MiniMetric(
              icon: Icons.bar_chart_rounded,
              label: _localizedDifficulty(l10n, course.difficulty),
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
    );
  }
}

/// «Прогресс курса» card with trophy icon, lessons completed ratio & progress bar.
class CourseProgressCard extends StatelessWidget {
  const CourseProgressCard({super.key, required this.course});

  final CourseDetailEntity course;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Card(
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
                      Expanded(
                        child: Text(
                          l10n.courseProgressTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        course.priceCoins == 0
                            ? l10n.commonFree
                            : '${course.priceCoins} ${l10n.commonCoinsShort}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: course.priceCoins == 0
                              ? colors.success
                              : colors.warningAmber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  AppAnimatedIntCounter(
                    value: course.progressPercent.round(),
                    duration: AppMotion.count,
                    builder: (_, animatedPct) => Text(
                      '${l10n.courseProgressLessonsRatio(course.completedLessonsCount, course.lessonsCount)} · $animatedPct%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.72),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  AnimatedProgressBar(
                    value: (course.progressPercent / 100.0).clamp(0.0, 1.0),
                    height: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Icon(
              Icons.emoji_events_rounded,
              color: colors.warningAmber,
              size: 30,
            ),
          ],
        ),
      ),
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
          color:
              iconColor ?? theme.colorScheme.onSurface.withValues(alpha: 0.7),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
