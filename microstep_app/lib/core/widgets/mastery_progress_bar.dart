import 'package:flutter/material.dart';

import '../../features/quizlet/domain/entities/quizlet_entities.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// 3-color word mastery indicator bar (Plan v9):
/// - Green: Mastered (Выучено)
/// - Amber: Learning (В процессе)
/// - Gray: New (Новые)
class MasteryProgressBar extends StatelessWidget {
  const MasteryProgressBar({
    super.key,
    required this.mastery,
    this.showLegend = false,
    this.height = 8,
  });

  final ModuleMasteryBreakdownEntity mastery;
  final bool showLegend;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final total = mastery.totalCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: total == 0
                ? ColoredBox(color: colors.masteryNew)
                : Row(
                    children: [
                      if (mastery.masteredCount > 0)
                        Expanded(
                          flex: mastery.masteredCount,
                          child: ColoredBox(color: colors.masteryMastered),
                        ),
                      if (mastery.learningCount > 0)
                        Expanded(
                          flex: mastery.learningCount,
                          child: ColoredBox(color: colors.masteryLearning),
                        ),
                      if (mastery.newCount > 0)
                        Expanded(
                          flex: mastery.newCount,
                          child: ColoredBox(color: colors.masteryNew),
                        ),
                    ],
                  ),
          ),
        ),
        if (showLegend) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _LegendDot(
                color: colors.masteryMastered,
                label: '${l10n.masteryMastered}: ${mastery.masteredCount}',
              ),
              _LegendDot(
                color: colors.masteryLearning,
                label: '${l10n.masteryLearning}: ${mastery.learningCount}',
              ),
              _LegendDot(
                color: colors.masteryNew,
                label: '${l10n.masteryNew}: ${mastery.newCount}',
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
