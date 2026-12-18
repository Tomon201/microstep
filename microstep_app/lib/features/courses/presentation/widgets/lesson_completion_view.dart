import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/confetti_celebration_widget.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/lesson_entities.dart';
import '../bloc/lesson_player/lesson_player_state.dart';

/// Lesson / Course completion screen styled after Mockup 2 (Screen 6) & Mockup 3:
/// - One-shot confetti celebration overlay.
/// - Trophy emblem + «Курс завершён!» / «Урок пройден!» headline.
/// - Accuracy ring card + correct answers count + elapsed time.
/// - Warm amber reward card with earned `₸` coins, XP, level-up & badges.
/// - 3-card statistics row (streak 🔥, accuracy %, course progress %).
/// - Mistakes workout shortcut (when mistakes recorded), Quizlet key-terms export,
///   and «Следующий урок» / «К курсу» buttons.
class LessonCompletionView extends StatelessWidget {
  const LessonCompletionView({
    super.key,
    required this.state,
    required this.onExportTerms,
    required this.onOpenMistakesWorkout,
    required this.onNextLesson,
    required this.onBackToCourse,
  });

  final LessonPlayerCompleted state;
  final VoidCallback onExportTerms;
  final VoidCallback onOpenMistakesWorkout;
  final ValueChanged<LessonSummaryEntity> onNextLesson;
  final VoidCallback onBackToCourse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final result = state.result;

    final int percent = state.maxScore == 0
        ? 100
        : (result.accuracyPercent > 0 && state.score > 0
                ? result.accuracyPercent.round()
                : ((state.score / state.maxScore) * 100).round())
            .clamp(0, 100);

    final totalCoinsEarned = result.coinsAwarded + result.streakBonusAwarded;
    final minutesSpent = (state.elapsedSeconds / 60).ceil().clamp(1, 120);
    final effectiveMistakesCount = result.mistakesRecorded > 0
        ? result.mistakesRecorded
        : state.mistakesCount;
    final courseCompleted = result.courseCompleted;

    return Stack(
      children: [
        SingleChildScrollView(
          child: AdaptiveContentContainer(
            maxWidth: 640,
            child: StaggeredColumn(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: colors.warningAmber.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      courseCompleted
                          ? Icons.emoji_events_rounded
                          : Icons.workspace_premium_rounded,
                      color: colors.warningAmber,
                      size: 42,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  courseCompleted
                      ? l10n.courseCompletedTitle
                      : l10n.lessonCompletedTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  courseCompleted && state.courseTitle.trim().isNotEmpty
                      ? l10n.courseCompletedSubtitle(state.courseTitle.trim())
                      : state.lesson.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 20),
                // Accuracy ring card (Mockup 3)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    children: [
                      AnimatedStatValue(
                        value: percent.toDouble(),
                        builder: (context, animatedPct) => SizedBox(
                          width: 86,
                          height: 86,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 86,
                                height: 86,
                                child: CircularProgressIndicator(
                                  value: animatedPct / 100.0,
                                  strokeWidth: 8,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.10),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${animatedPct.round()}%',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    l10n.lessonAccuracyLabel,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 10,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SummaryMetricRow(
                              icon: Icons.check_circle_rounded,
                              iconColor: theme.colorScheme.primary,
                              title: state.maxScore > 0
                                  ? l10n.lessonCorrectAnswersCount(
                                      state.score,
                                      state.maxScore,
                                    )
                                  : l10n.lessonTheoryCompletedLabel,
                              subtitle: state.maxScore > 0
                                  ? l10n.lessonCorrectAnswersSubtitle
                                  : null,
                            ),
                            const SizedBox(height: 10),
                            _SummaryMetricRow(
                              icon: Icons.schedule_rounded,
                              iconColor: theme.colorScheme.primary,
                              title:
                                  '$minutesSpent ${l10n.commonMinutesShort}',
                              subtitle: l10n.lessonTimeSpentSubtitle,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Warm amber reward card (Mockup 3 + tenge ₸)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.warningAmber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: colors.warningAmber.withValues(alpha: 0.32),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.lessonYourRewardTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          _RewardPill(
                            icon: Icons.monetization_on_rounded,
                            iconColor: colors.warningAmber,
                            label: totalCoinsEarned > 0
                                ? l10n.lessonCoinsTengeEarned(totalCoinsEarned)
                                : l10n.lessonRepeatNoCoinsNote,
                          ),
                          if (result.streakBonusAwarded > 0)
                            _RewardPill(
                              icon: Icons.local_fire_department_rounded,
                              iconColor: colors.warningAmber,
                              label: l10n.lessonStreakBonusLabel(
                                result.streakBonusAwarded,
                              ),
                            ),
                          _RewardPill(
                            icon: Icons.bolt_rounded,
                            iconColor: colors.warningAmber,
                            label: l10n.commonXpAwarded(result.xpAwarded),
                          ),
                          _RewardPill(
                            icon: Icons.military_tech_rounded,
                            iconColor: theme.colorScheme.primary,
                            label:
                                '${l10n.commonLevelShort(result.level)} · ${result.rankTitle}',
                          ),
                          if (result.leveledUp)
                            _RewardPill(
                              icon: Icons.arrow_upward_rounded,
                              iconColor: colors.success,
                              label: l10n.lessonLevelUpBadge,
                            ),
                          ...result.unlockedAchievementTitles.map(
                            (title) => _RewardPill(
                              icon: Icons.workspace_premium_rounded,
                              iconColor: colors.warningAmber,
                              label: l10n.lessonUnlockedBadgeLabel(title),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.lessonStatsSectionTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _MiniStatCard(
                        icon: Icons.local_fire_department_rounded,
                        iconColor: colors.warningAmber,
                        value: l10n.profileStreakDays(result.currentStreak),
                        label: l10n.lessonCurrentStreakLabel,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MiniStatCard(
                        icon: Icons.track_changes_rounded,
                        iconColor: colors.success,
                        value: '$percent%',
                        label: l10n.lessonAccuracyLabel,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MiniStatCard(
                        icon: Icons.auto_graph_rounded,
                        iconColor: theme.colorScheme.primary,
                        value: '${result.courseProgressPercent.round()}%',
                        label: l10n.lessonCourseProgressLabel,
                      ),
                    ),
                  ],
                ),
                if (effectiveMistakesCount > 0) ...[
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      side: BorderSide(
                        color: theme.colorScheme.error.withValues(alpha: 0.6),
                      ),
                    ),
                    onPressed: onOpenMistakesWorkout,
                    icon: const Icon(Icons.healing_rounded),
                    label: Text(
                      l10n.lessonPracticeMistakesButton(effectiveMistakesCount),
                    ),
                  ),
                ],
                if (state.canExportTermsToQuizlet) ...[
                  const SizedBox(height: 12),
                  if (state.exportedModule != null)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.success.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        l10n.lessonTermsExportedSuccess(
                          state.exportedModule!.title,
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else
                    OutlinedButton.icon(
                      onPressed:
                          state.isExportingTerms ? null : onExportTerms,
                      icon: const Icon(Icons.style_outlined),
                      label: Text(l10n.saveLessonTermsToCards),
                    ),
                  if (state.exportError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      state.exportError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ],
                ],
                const SizedBox(height: 20),
                if (state.nextLesson != null) ...[
                  FilledButton.icon(
                    onPressed: () => onNextLesson(state.nextLesson!),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(l10n.lessonNextLessonButton),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: onBackToCourse,
                    icon: const Icon(Icons.menu_book_outlined),
                    label: Text(l10n.lessonToCourseButton),
                  ),
                ] else
                  FilledButton.icon(
                    onPressed: onBackToCourse,
                    icon: const Icon(Icons.menu_book_outlined),
                    label: Text(l10n.lessonToCourseButton),
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        const Positioned.fill(child: ConfettiCelebrationWidget()),
      ],
    );
  }
}

class _SummaryMetricRow extends StatelessWidget {
  const _SummaryMetricRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RewardPill extends StatelessWidget {
  const _RewardPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          children: [
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
