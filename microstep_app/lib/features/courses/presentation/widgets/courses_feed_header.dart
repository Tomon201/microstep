import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../l10n/app_localizations.dart';

/// Top header for [CoursesFeedPage]:
/// greeting + subtitle (+ optional streak pill), unified notification bell,
/// settings gear, and coins pill.
class CoursesFeedHeader extends StatelessWidget {
  const CoursesFeedHeader({
    super.key,
    required this.displayName,
    required this.coinsBalance,
    this.streakDays = 0,
    required this.onWalletTap,
  });

  final String displayName;
  final int coinsBalance;
  final int streakDays;
  final VoidCallback onWalletTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final resolvedName =
        displayName.trim().isEmpty ? l10n.appTitle : displayName.trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      l10n.homeGreeting(resolvedName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  if (streakDays > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.warningAmber.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 14,
                            color: colors.warningAmber,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            l10n.profileStreakDays(streakDays),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.warningAmber,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                l10n.homeGreetingSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        const NotificationsBellButton(),
        const SettingsHeaderButton(),
        const SizedBox(width: 4),
        CoinsBalancePill(
          balance: coinsBalance,
          onTap: onWalletTap,
        ),
      ],
    );
  }
}
