import 'package:flutter/material.dart';

import '../../../../core/widgets/design_components.dart';
import '../../../../l10n/app_localizations.dart';

/// Top header for the unified Courses tab (`HomeDashboardPage`):
/// greeting + subtitle on the left, compact streak pill, coins `₸` pill,
/// and reminders bell on the right. No Settings gear here (only on Profile).
class CoursesFeedHeader extends StatelessWidget {
  const CoursesFeedHeader({
    super.key,
    required this.displayName,
    this.isGuest = false,
    this.coinsBalance = 0,
    this.streakDays = 0,
    this.onStreakTap,
    this.onWalletTap,
  });

  final String displayName;
  final bool isGuest;
  final int coinsBalance;
  final int streakDays;
  final VoidCallback? onStreakTap;
  final VoidCallback? onWalletTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final resolvedName =
        displayName.trim().isEmpty ? l10n.appTitle : displayName.trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.homeGreeting(resolvedName),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.homeGreetingSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (!isGuest) ...[
          StreakBadgePill(
            streakDays: streakDays,
            onTap: onStreakTap ?? () {},
          ),
          const SizedBox(width: 6),
          CoinsBadgePill(
            balance: coinsBalance,
            onTap: onWalletTap ?? () {},
          ),
          const SizedBox(width: 2),
        ],
        const NotificationsBellButton(),
      ],
    );
  }
}
