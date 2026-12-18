import 'package:flutter/material.dart';

import '../../../../core/widgets/design_components.dart';
import '../../../../l10n/app_localizations.dart';

/// Top header for [HomeDashboardPage]:
/// calm greeting + subtitle and 2 unified actions (notification bell & settings).
class CoursesFeedHeader extends StatelessWidget {
  const CoursesFeedHeader({
    super.key,
    required this.displayName,
    this.coinsBalance = 0,
    this.streakDays = 0,
    this.onWalletTap,
  });

  final String displayName;
  final int coinsBalance;
  final int streakDays;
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
        const NotificationsBellButton(),
        const SettingsHeaderButton(),
      ],
    );
  }
}
