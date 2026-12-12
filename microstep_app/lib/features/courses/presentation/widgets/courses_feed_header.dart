import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../settings/presentation/bloc/settings_event.dart';
import '../../../settings/presentation/bloc/settings_state.dart';
import '../../../settings/presentation/pages/settings_page.dart';

/// Top header for [CoursesFeedPage]:
/// greeting + subtitle (+ optional streak pill), notification bell, and coins pill.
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

  void _openRemindersSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) {
        return BlocBuilder<SettingsBloc, SettingsState>(
          builder: (ctx, settingsState) {
            final settings = settingsState.settings;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      TintedIconBadge(
                        icon: Icons.notifications_active_outlined,
                        color: theme.colorScheme.primary,
                        size: 42,
                        iconSize: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.homeNotificationsTooltip,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.cardBorder),
                    ),
                    child: SwitchListTile(
                      value: settings.reminderEnabled,
                      title: Text(l10n.settingsRemindersToggle),
                      subtitle: Text(
                        settings.reminderEnabled
                            ? '${l10n.settingsReminderTimeLabel}: ${settings.reminderTime}'
                            : l10n.homeRemindersDisabledNote,
                      ),
                      onChanged: (enabled) => ctx.read<SettingsBloc>().add(
                            SettingsReminderUpdated(
                              enabled: enabled,
                              reminderTime: settings.reminderTime,
                            ),
                          ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetCtx).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SettingsPage()),
                      );
                    },
                    icon: const Icon(Icons.settings_outlined),
                    label: Text(l10n.homeOpenSettingsAction),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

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
        const SizedBox(width: 8),
        BlocBuilder<SettingsBloc, SettingsState>(
          buildWhen: (p, c) =>
              p.settings.reminderEnabled != c.settings.reminderEnabled,
          builder: (context, settingsState) {
            final enabled = settingsState.settings.reminderEnabled;
            return Tooltip(
              message: l10n.homeNotificationsTooltip,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _openRemindersSheet(context),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.cardBorder),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        enabled
                            ? Icons.notifications_none_rounded
                            : Icons.notifications_off_outlined,
                        size: 20,
                        color: theme.colorScheme.onSurface,
                      ),
                      if (enabled)
                        Positioned(
                          top: 8,
                          right: 9,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(width: 8),
        CoinsBalancePill(
          balance: coinsBalance,
          onTap: onWalletTap,
        ),
      ],
    );
  }
}
