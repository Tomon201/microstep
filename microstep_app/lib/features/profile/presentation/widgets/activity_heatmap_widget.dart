import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/profile_entities.dart';

/// GitHub-style 7-row activity heatmap shaded with Deep Teal levels `0..4` (Plan v9).
class ActivityHeatmapWidget extends StatefulWidget {
  const ActivityHeatmapWidget({super.key, required this.days});

  final List<HeatmapDayEntity> days;

  @override
  State<ActivityHeatmapWidget> createState() => _ActivityHeatmapWidgetState();
}

class _ActivityHeatmapWidgetState extends State<ActivityHeatmapWidget> {
  HeatmapDayEntity? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    final cells = widget.days;
    final columnCount = (cells.length / 7).ceil().clamp(1, 53);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.profileHeatmapTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(l10n.profileHeatmapLess, style: theme.textTheme.bodySmall),
                const SizedBox(width: 6),
                ...List.generate(
                  5,
                  (lvl) => Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: colors.heatmapColorForIntensity(lvl),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(l10n.profileHeatmapMore, style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 14),
            if (cells.isEmpty)
              Text(
                l10n.activityNoActivityOnDay,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(columnCount, (col) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Column(
                        children: List.generate(7, (row) {
                          final idx = col * 7 + row;
                          if (idx >= cells.length) {
                            return const SizedBox(width: 14, height: 18);
                          }
                          final day = cells[idx];
                          final isSelected =
                              _selectedDay?.studyDate == day.studyDate;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedDay = day),
                              child: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: colors.heatmapColorForIntensity(
                                    day.intensityLevel,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                  border: isSelected
                                      ? Border.all(
                                          color: theme.colorScheme.onSurface,
                                          width: 1.5,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                ),
              ),
            if (_selectedDay != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  l10n.profileHeatmapDayDetails(
                    _selectedDay!.studyDate,
                    _selectedDay!.lessonsCompleted,
                    _selectedDay!.cardsReviewed,
                    _selectedDay!.xpEarned,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
