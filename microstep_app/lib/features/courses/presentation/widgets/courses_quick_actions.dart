import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Compact 3-action strip on [CoursesFeedPage]:
/// «Продолжить», «Создать с ИИ», «Создать курс».
class CoursesQuickActionsGrid extends StatelessWidget {
  const CoursesQuickActionsGrid({
    super.key,
    required this.onContinueTap,
    required this.onCreateAiTap,
    required this.onCreateCourseTap,
  });

  final VoidCallback onContinueTap;
  final VoidCallback onCreateAiTap;
  final VoidCallback onCreateCourseTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    final items = [
      _QuickActionData(
        icon: Icons.play_arrow_rounded,
        color: theme.colorScheme.primary,
        label: l10n.quickActionContinue,
        onTap: onContinueTap,
      ),
      _QuickActionData(
        icon: Icons.auto_awesome_rounded,
        color: colors.warningAmber,
        label: l10n.quickActionCreateAi,
        onTap: onCreateAiTap,
      ),
      _QuickActionData(
        icon: Icons.add_rounded,
        color: theme.colorScheme.primary,
        label: l10n.quickActionCreateCourse,
        onTap: onCreateCourseTap,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final compactStack = constraints.maxWidth < 360;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                Expanded(
                  child: _CompactQuickActionPill(
                    data: items[i],
                    stackVertically: compactStack,
                  ),
                ),
                if (i < items.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
}

class _CompactQuickActionPill extends StatelessWidget {
  const _CompactQuickActionPill({
    required this.data,
    required this.stackVertically,
  });

  final _QuickActionData data;
  final bool stackVertically;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.cardBorder.withValues(alpha: 0.78)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: data.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: stackVertically
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(data.icon, size: 18, color: data.color),
                      const SizedBox(height: 4),
                      Text(
                        data.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(data.icon, size: 18, color: data.color),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          data.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Action banner shown ONLY when [pendingMistakesCount] > 0.
class MistakesWorkoutBanner extends StatelessWidget {
  const MistakesWorkoutBanner({
    super.key,
    required this.pendingMistakesCount,
    required this.onTap,
  });

  final int pendingMistakesCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;

    return Material(
      color: errorColor.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: errorColor.withValues(alpha: 0.28)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Icon(
                Icons.healing_rounded,
                color: errorColor,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.mistakesWorkoutTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      l10n.coursesPendingMistakes(pendingMistakesCount),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: errorColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$pendingMistakesCount',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onError,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: errorColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
