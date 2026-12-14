import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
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

    final items = [
      _QuickActionData(
        icon: Icons.auto_awesome_rounded,
        color: colors.warningAmber,
        label: l10n.quickActionCreateAi,
        onTap: onCreateAiTap,
      ),
      _QuickActionData(
        icon: Icons.add_circle_outline_rounded,
        color: theme.colorScheme.primary,
        label: l10n.quickActionCreateCourse,
        onTap: onCreateCourseTap,
      ),
      _QuickActionData(
        icon: Icons.healing_rounded,
        color: pendingMistakesCount > 0
            ? theme.colorScheme.error
            : theme.colorScheme.primary,
        label: l10n.mistakesWorkoutTitle,
        badgeCount: pendingMistakesCount > 0 ? pendingMistakesCount : null,
        onTap: onMistakesTap,
      ),
    ];

    return LayoutBuilder(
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
    final colors = context.microstepColors;

    return Material(
      color: colors.surfaceMuted,
      borderRadius: BorderRadius.circular(14),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(data.icon, size: 18, color: data.color),
                          if (data.badgeCount != null) ...[
                            const SizedBox(width: 4),
                            _CountPill(count: data.badgeCount!),
                          ],
                        ],
                      ),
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
                      if (data.badgeCount != null) ...[
                        const SizedBox(width: 5),
                        _CountPill(count: data.badgeCount!),
                      ],
                    ],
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
