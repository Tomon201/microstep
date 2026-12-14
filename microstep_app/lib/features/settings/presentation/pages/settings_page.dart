import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../profile/presentation/widgets/profile_v11_widgets.dart';
import '../../../sync_and_media/presentation/bloc/offline_sync_bloc.dart';
import '../../../sync_and_media/presentation/bloc/offline_sync_event.dart';
import '../../../sync_and_media/presentation/bloc/offline_sync_state.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    context.read<OfflineSyncBloc>().add(const OfflineSyncStatsRefreshed());
  }

  Future<void> _pickReminderTime(
    BuildContext context,
    SettingsState state,
  ) async {
    final parts = state.settings.reminderTime.split(':');
    final initialHour = int.tryParse(parts.isNotEmpty ? parts[0] : '20') ?? 20;
    final initialMinute = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initialHour, minute: initialMinute),
    );
    if (picked == null || !context.mounted) return;

    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    context.read<SettingsBloc>().add(
          SettingsReminderUpdated(
            enabled: state.settings.reminderEnabled,
            reminderTime: '$hh:$mm',
          ),
        );
  }

  Future<void> _confirmClearCache(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.settingsClearCacheTitle),
        content: Text(l10n.settingsClearCacheMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(l10n.settingsClearCacheButton),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context
          .read<OfflineSyncBloc>()
          .add(const OfflineSyncCacheClearRequested());
    }
  }

  Future<void> _showAboutDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TintedIconBadge(
              icon: Icons.menu_book_rounded,
              size: 58,
              iconSize: 30,
              borderRadius: 18,
            ),
            const SizedBox(height: 14),
            Text(
              l10n.appTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.settingsVersionLabel('1.0.0'),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.settingsAboutDescription,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.commonDone),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return MultiBlocListener(
      listeners: [
        BlocListener<OfflineSyncBloc, OfflineSyncState>(
          listenWhen: (prev, curr) =>
              prev.syncActionCounter != curr.syncActionCounter ||
              (curr.errorMessage != null &&
                  curr.errorMessage != prev.errorMessage),
          listener: (context, syncState) {
            if (syncState.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(syncState.errorMessage!)),
              );
              return;
            }
            final notice = switch (syncState.statusNoticeCode) {
              'synced' => l10n.settingsSyncCompletedSuccess,
              'nothing_to_sync' => l10n.settingsAllSyncedLabel,
              'cache_cleared' => l10n.settingsCacheClearedSuccess,
              _ => null,
            };
            if (notice != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(notice)),
              );
            }
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              (curr.infoMessage != null &&
                  curr.infoMessage != prev.infoMessage) ||
              (curr.errorMessage != null &&
                  curr.errorMessage != prev.errorMessage),
          listener: (context, authState) {
            if (authState.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(authState.errorMessage!)),
              );
            } else if (authState.infoMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.settingsEmailBoundSuccess)),
              );
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.settingsTitle)),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, settingsState) {
            final settings = settingsState.settings;
            return BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                final user = authState.user;

                return SingleChildScrollView(
                  child: AdaptiveContentContainer(
                    maxWidth: 720,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.settingsAppearanceSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: SegmentedButton<ThemeMode>(
                              segments: [
                                ButtonSegment(
                                  value: ThemeMode.system,
                                  label: Text(l10n.settingsThemeSystem),
                                  icon:
                                      const Icon(Icons.brightness_auto_outlined),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.light,
                                  label: Text(l10n.settingsThemeLight),
                                  icon: const Icon(Icons.light_mode_outlined),
                                ),
                                ButtonSegment(
                                  value: ThemeMode.dark,
                                  label: Text(l10n.settingsThemeDark),
                                  icon: const Icon(Icons.dark_mode_outlined),
                                ),
                              ],
                              selected: {settings.themeMode},
                              onSelectionChanged: (sel) {
                                context.read<SettingsBloc>().add(
                                      SettingsThemeChanged(sel.first),
                                    );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.settingsLanguageSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: SegmentedButton<String>(
                              segments: const [
                                ButtonSegment(
                                  value: 'ru',
                                  label: Text('Русский'),
                                ),
                                ButtonSegment(
                                  value: 'kk',
                                  label: Text('Қазақша'),
                                ),
                                ButtonSegment(
                                  value: 'en',
                                  label: Text('English'),
                                ),
                              ],
                              selected: {
                                {'ru', 'kk', 'en'}.contains(settings.localeCode)
                                    ? settings.localeCode
                                    : 'ru',
                              },
                              onSelectionChanged: (sel) {
                                context.read<SettingsBloc>().add(
                                      SettingsLocaleChanged(sel.first),
                                    );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.settingsRemindersSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Column(
                            children: [
                              SwitchListTile(
                                title: Text(l10n.settingsRemindersToggle),
                                value: settings.reminderEnabled,
                                onChanged: (enabled) {
                                  context.read<SettingsBloc>().add(
                                        SettingsReminderUpdated(
                                          enabled: enabled,
                                          reminderTime: settings.reminderTime,
                                        ),
                                      );
                                },
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: const Icon(Icons.access_time_outlined),
                                title: Text(l10n.settingsReminderTimeLabel),
                                trailing: Text(
                                  settings.reminderTime,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                enabled: settings.reminderEnabled,
                                onTap: settings.reminderEnabled
                                    ? () =>
                                        _pickReminderTime(context, settingsState)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.settingsSyncSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        BlocBuilder<OfflineSyncBloc, OfflineSyncState>(
                          builder: (context, syncState) {
                            final statusColor = syncState.isOnline
                                ? colors.success
                                : colors.warningAmber;
                            return Card(
                              child: Column(
                                children: [
                                  SwitchListTile(
                                    secondary: const Icon(
                                      Icons.download_for_offline_outlined,
                                    ),
                                    title:
                                        Text(l10n.settingsOfflineDownloadToggle),
                                    value: settings.offlineDownloadsEnabled,
                                    onChanged: (enabled) {
                                      context.read<SettingsBloc>().add(
                                            SettingsOfflineDownloadsToggled(
                                              enabled,
                                            ),
                                          );
                                    },
                                  ),
                                  const Divider(height: 1),
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: statusColor.withValues(
                                                  alpha: 0.14,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    syncState.isOnline
                                                        ? Icons.cloud_done_outlined
                                                        : Icons.cloud_off_outlined,
                                                    size: 14,
                                                    color: statusColor,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    syncState.isOnline
                                                        ? l10n
                                                            .settingsConnectionOnline
                                                        : l10n
                                                            .settingsConnectionOffline,
                                                    style: theme
                                                        .textTheme.labelSmall
                                                        ?.copyWith(
                                                      color: statusColor,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(
                                              syncState.pendingCount > 0
                                                  ? l10n.settingsPendingSyncCount(
                                                      syncState.pendingCount,
                                                    )
                                                  : l10n.settingsAllSyncedLabel,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: theme
                                                    .colorScheme.onSurface
                                                    .withValues(alpha: 0.7),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          l10n.settingsCachedSummary(
                                            syncState.cachedCoursesCount,
                                            syncState.cachedModulesCount,
                                          ),
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: 0.68),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: FilledButton.tonalIcon(
                                                onPressed: syncState.isOnline &&
                                                        !syncState.isSyncing
                                                    ? () => context
                                                        .read<OfflineSyncBloc>()
                                                        .add(
                                                          const OfflineSyncFlushRequested(),
                                                        )
                                                    : null,
                                                icon: syncState.isSyncing
                                                    ? const SizedBox(
                                                        width: 16,
                                                        height: 16,
                                                        child:
                                                            CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                        ),
                                                      )
                                                    : const Icon(
                                                        Icons.sync_rounded,
                                                      ),
                                                label: Text(
                                                  l10n.settingsSyncNowButton,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                onPressed: () =>
                                                    _confirmClearCache(context),
                                                icon: const Icon(
                                                  Icons.delete_sweep_outlined,
                                                ),
                                                label: Text(
                                                  l10n.settingsClearCacheButton,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.settingsAccountSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Card(
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.email_outlined),
                                title: Text(
                                  user?.email != null && user!.email!.isNotEmpty
                                      ? l10n.settingsEmailBound(user.email!)
                                      : (user?.isGuest == true
                                          ? l10n.settingsGuestUpgradeTitle
                                          : l10n.settingsBindEmailButton),
                                ),
                                trailing: const Icon(Icons.chevron_right_rounded),
                                onTap: () => showBindOrUpgradeEmailDialog(
                                  context,
                                  isGuest: user?.isGuest ?? false,
                                  initialEmail: user?.email,
                                  initialDisplayName: user?.displayName,
                                ),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: const Icon(Icons.info_outline_rounded),
                                title: Text(l10n.settingsAboutTitle),
                                trailing: const Icon(Icons.chevron_right_rounded),
                                onTap: () => _showAboutDialog(context),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: Icon(
                                  Icons.logout_rounded,
                                  color: theme.colorScheme.error,
                                ),
                                title: Text(
                                  l10n.settingsLogoutButton,
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onTap: () =>
                                    showLogoutConfirmationDialog(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
