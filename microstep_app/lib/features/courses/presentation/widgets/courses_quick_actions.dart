import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../l10n/app_localizations.dart';

/// 4 quick action buttons on [CoursesFeedPage]:
/// «Продолжить», «Создать с ИИ», «Создать курс», «Импорт слов».
class CoursesQuickActionsGrid extends StatelessWidget {
  const CoursesQuickActionsGrid({
    super.key,
    required this.onContinueTap,
    required this.onCreateAiTap,
    required this.onCreateCourseTap,
    required this.onImportWordsTap,
  });

  final VoidCallback onContinueTap;
  final VoidCallback onCreateAiTap;
  final VoidCallback onCreateCourseTap;
  final VoidCallback onImportWordsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    final items = [
      _QuickActionData(
        icon: Icons.play_circle_outline_rounded,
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
        icon: Icons.add_box_outlined,
        color: theme.colorScheme.primary,
        label: l10n.quickActionCreateCourse,
        onTap: onCreateCourseTap,
      ),
      _QuickActionData(
        icon: Icons.upload_file_rounded,
        color: colors.success,
        label: l10n.quickActionImportWords,
        onTap: onImportWordsTap,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 520;
        if (isWide) {
          return Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                Expanded(child: _QuickActionCard(data: items[i])),
                if (i < items.length - 1) const SizedBox(width: 10),
              ],
            ],
          );
        }
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: _QuickActionCard(data: items[0])),
                const SizedBox(width: 10),
                Expanded(child: _QuickActionCard(data: items[1])),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _QuickActionCard(data: items[2])),
                const SizedBox(width: 10),
                Expanded(child: _QuickActionCard(data: items[3])),
              ],
            ),
          ],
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

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.data});

  final _QuickActionData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: data.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              TintedIconBadge(
                icon: data.icon,
                color: data.color,
                size: 38,
                iconSize: 20,
                borderRadius: 12,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  data.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
            ],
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

    return Container(
      decoration: BoxDecoration(
        color: errorColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: errorColor.withValues(alpha: 0.28)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              TintedIconBadge(
                icon: Icons.healing_rounded,
                color: errorColor,
                size: 42,
                iconSize: 22,
                borderRadius: 12,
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
                    const SizedBox(height: 2),
                    Text(
                      l10n.coursesPendingMistakes(pendingMistakesCount),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: errorColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$pendingMistakesCount',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onError,
                    fontWeight: FontWeight.w800,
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
