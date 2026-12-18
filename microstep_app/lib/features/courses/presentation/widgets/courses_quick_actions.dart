import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../l10n/app_localizations.dart';

/// Compact 3-action strip on [HomeDashboardPage]:
/// «Создать с ИИ», «Создать курс», «Работа над ошибками» (NO «Импорт слов»).
class CoursesQuickActionsGrid extends StatelessWidget {
  const CoursesQuickActionsGrid({
    super.key,
    required this.onCreateAiTap,
    required this.onCreateCourseTap,
    required this.onMistakesTap,
    this.pendingMistakesCount = 0,
  });

  final VoidCallback onCreateAiTap;
  final VoidCallback onCreateCourseTap;
  final VoidCallback onMistakesTap;
  final int pendingMistakesCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    final mutedIcon = theme.colorScheme.onSurface.withValues(alpha: 0.78);

    final items = [
      _QuickActionData(
        icon: Icons.auto_awesome_rounded,
        color: mutedIcon,
        label: l10n.quickActionCreateAi,
        onTap: onCreateAiTap,
      ),
      _QuickActionData(
        icon: Icons.add_circle_outline_rounded,
        color: mutedIcon,
        label: l10n.quickActionCreateCourse,
        onTap: onCreateCourseTap,
      ),
      _QuickActionData(
        icon: Icons.healing_rounded,
        color: pendingMistakesCount > 0 ? theme.colorScheme.error : mutedIcon,
        label: l10n.mistakesWorkoutTitle,
        badgeCount: pendingMistakesCount > 0 ? pendingMistakesCount : null,
        onTap: onMistakesTap,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compactStack = constraints.maxWidth < 380;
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
                  if (i < items.length - 1)
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      indent: 10,
                      endIndent: 10,
                      color: colors.cardBorder.withValues(alpha: 0.5),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.badgeCount,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final int? badgeCount;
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

    return PressableScale(
      pressedScale: 0.95,
      enableHaptics: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: data.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: stackVertically
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(data.icon, size: 19, color: data.color),
                            if (data.badgeCount != null) ...[
                              const SizedBox(width: 4),
                              _CountPill(count: data.badgeCount!),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          data.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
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
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (data.badgeCount != null) ...[
                          const SizedBox(width: 5),
                          _CountPill(count: data.badgeCount!),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: theme.colorScheme.error,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count',
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onError,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
