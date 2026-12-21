import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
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

  TimeOfDay _parseTimeOfDay(String hhMm) {
    final parts = hhMm.split(':');
    final h = int.tryParse(parts.isNotEmpty ? parts[0] : '20') ?? 20;
    final m = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  String _formatTimeOfDay(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _editReminderTime(
    BuildContext context,
    SettingsState state,
    int index,
  ) async {
    final times = List<String>.of(state.settings.effectiveReminderTimes);
    final initial = _parseTimeOfDay(times[index]);

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !context.mounted) return;

    final formatted = _formatTimeOfDay(picked);
    if (times.contains(formatted) && times[index] != formatted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).settingsReminderDuplicate),
        ),
      );
      return;
    }
    times[index] = formatted;
    times.sort();
    context.read<SettingsBloc>().add(
          SettingsReminderUpdated(
            enabled: state.settings.reminderEnabled,
            reminderTime: times.first,
            reminderTimes: times,
          ),
        );
  }

  Future<void> _addReminderTime(
    BuildContext context,
    SettingsState state,
  ) async {
    final existing = state.settings.effectiveReminderTimes;
    const defaults = ['09:00', '13:00', '18:00', '20:00', '21:30'];
    final suggested = defaults.firstWhere(
      (t) => !existing.contains(t),
      orElse: () => '12:00',
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: _parseTimeOfDay(suggested),
    );
    if (picked == null || !context.mounted) return;

    final formatted = _formatTimeOfDay(picked);
    if (existing.contains(formatted)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).settingsReminderDuplicate),
        ),
      );
      return;
    }
    final next = [...existing, formatted]..sort();
    context.read<SettingsBloc>().add(
          SettingsReminderUpdated(
            enabled: true,
            reminderTime: next.first,
            reminderTimes: next,
          ),
        );
  }

  void _removeReminderTime(
    BuildContext context,
    SettingsState state,
    String time,
  ) {
    final existing = state.settings.effectiveReminderTimes;
    if (existing.length <= 1) return;
    final next = existing.where((t) => t != time).toList();
    context.read<SettingsBloc>().add(
          SettingsReminderUpdated(
            enabled: state.settings.reminderEnabled,
            reminderTime: next.first,
            reminderTimes: next,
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
            Icon(
              Icons.menu_book_rounded,
              size: 40,
              color: theme.colorScheme.primary,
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
                    child: StaggeredColumn(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.settingsAppearanceSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _SettingsOptionBar<ThemeMode>(
                          selectedValue: settings.themeMode,
                          options: [
                            _SettingsOption(
                              value: ThemeMode.system,
                              label: l10n.settingsThemeSystem,
                              icon: Icons.brightness_auto_outlined,
                            ),
                            _SettingsOption(
                              value: ThemeMode.light,
                              label: l10n.settingsThemeLight,
                              icon: Icons.light_mode_outlined,
                            ),
                            _SettingsOption(
                              value: ThemeMode.dark,
                              label: l10n.settingsThemeDark,
                              icon: Icons.dark_mode_outlined,
                            ),
                          ],
                          onChanged: (mode) {
                            context.read<SettingsBloc>().add(
                                  SettingsThemeChanged(mode),
                                );
                          },
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.settingsLanguageSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _SettingsOptionBar<String>(
                          selectedValue:
                              {'ru', 'kk', 'en'}.contains(settings.localeCode)
                                  ? settings.localeCode
                                  : 'ru',
                          options: const [
                            _SettingsOption(value: 'ru', label: 'Русский'),
                            _SettingsOption(value: 'kk', label: 'Қазақша'),
                            _SettingsOption(value: 'en', label: 'English'),
                          ],
                          onChanged: (code) {
                            context.read<SettingsBloc>().add(
                                  SettingsLocaleChanged(code),
                                );
                          },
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
                                          reminderTimes:
                                              settings.effectiveReminderTimes,
                                        ),
                                      );
                                },
                              ),
                              AnimatedSize(
                                duration: AppMotion.resolve(
                                  context,
                                  AppMotion.standard,
                                ),
                                curve: AppMotion.curve,
                                alignment: Alignment.topCenter,
                                child: AnimatedOpacity(
                                  duration: AppMotion.resolve(
                                    context,
                                    AppMotion.standard,
                                  ),
                                  opacity:
                                      settings.reminderEnabled ? 1.0 : 0.45,
                                  child: Column(
                                    children: [
                                      for (var i = 0;
                                          i <
                                              settings
                                                  .effectiveReminderTimes
                                                  .length;
                                          i++) ...[
                                        const Divider(height: 1),
                                        ListTile(
                                          key: ValueKey(
                                            'reminder_${settings.effectiveReminderTimes[i]}',
                                          ),
                                          leading: const Icon(
                                            Icons.access_time_outlined,
                                          ),
                                          title: Text(
                                            l10n.settingsReminderTimeLabel,
                                          ),
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              AppAnimatedSwitch(
                                                duration: AppMotion.quick,
                                                child: Text(
                                                  settings
                                                      .effectiveReminderTimes[i],
                                                  key: ValueKey<String>(
                                                    settings
                                                        .effectiveReminderTimes[i],
                                                  ),
                                                  style: theme
                                                      .textTheme.titleMedium
                                                      ?.copyWith(
                                                    color: theme
                                                        .colorScheme.primary,
                                                    fontWeight: FontWeight.w700,
                                                    fontFeatures: const [
                                                      FontFeature
                                                          .tabularFigures(),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              if (settings
                                                      .effectiveReminderTimes
                                                      .length >
                                                  1) ...[
                                                const SizedBox(width: 4),
                                                IconButton(
                                                  tooltip: l10n.commonDelete,
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  icon: Icon(
                                                    Icons.close_rounded,
                                                    size: 18,
                                                    color: theme
                                                        .colorScheme.onSurface
                                                        .withValues(
                                                      alpha: 0.55,
                                                    ),
                                                  ),
                                                  onPressed: settings
                                                          .reminderEnabled
                                                      ? () =>
                                                          _removeReminderTime(
                                                            context,
                                                            settingsState,
                                                            settings
                                                                .effectiveReminderTimes[i],
                                                          )
                                                      : null,
                                                ),
                                              ],
                                            ],
                                          ),
                                          enabled: settings.reminderEnabled,
                                          onTap: settings.reminderEnabled
                                              ? () => _editReminderTime(
                                                    context,
                                                    settingsState,
                                                    i,
                                                  )
                                              : null,
                                        ),
                                      ],
                                      const Divider(height: 1),
                                      ListTile(
                                        leading: Icon(
                                          Icons.add_alarm_rounded,
                                          color: settings.reminderEnabled
                                              ? theme.colorScheme.primary
                                              : null,
                                        ),
                                        title: Text(
                                          l10n.settingsAddReminder,
                                          style: TextStyle(
                                            color: settings.reminderEnabled
                                                ? theme.colorScheme.primary
                                                : null,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        enabled: settings.reminderEnabled,
                                        onTap: settings.reminderEnabled
                                            ? () => _addReminderTime(
                                                  context,
                                                  settingsState,
                                                )
                                            : null,
                                      ),
                                    ],
                                  ),
                                ),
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
                                            AnimatedContainer(
                                              duration: AppMotion.resolve(
                                                context,
                                                AppMotion.fast,
                                              ),
                                              curve: AppMotion.curve,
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
                                                  AppAnimatedSwitch(
                                                    duration: AppMotion.fast,
                                                    scaleBegin: 0.8,
                                                    child: Icon(
                                                      syncState.isOnline
                                                          ? Icons
                                                              .cloud_done_outlined
                                                          : Icons
                                                              .cloud_off_outlined,
                                                      key: ValueKey<bool>(
                                                        syncState.isOnline,
                                                      ),
                                                      size: 14,
                                                      color: statusColor,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  AppAnimatedSwitch(
                                                    duration: AppMotion.fast,
                                                    child: Text(
                                                      syncState.isOnline
                                                          ? l10n
                                                              .settingsConnectionOnline
                                                          : l10n
                                                              .settingsConnectionOffline,
                                                      key: ValueKey<bool>(
                                                        syncState.isOnline,
                                                      ),
                                                      style: theme
                                                          .textTheme.labelSmall
                                                          ?.copyWith(
                                                        color: statusColor,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Spacer(),
                                            AppAnimatedSwitch(
                                              duration: AppMotion.fast,
                                              child: Text(
                                                syncState.pendingCount > 0
                                                    ? l10n
                                                        .settingsPendingSyncCount(
                                                        syncState.pendingCount,
                                                      )
                                                    : l10n
                                                        .settingsAllSyncedLabel,
                                                key: ValueKey<int>(
                                                  syncState.pendingCount,
                                                ),
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: theme
                                                      .colorScheme.onSurface
                                                      .withValues(alpha: 0.7),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        AppAnimatedSwitch(
                                          duration: AppMotion.fast,
                                          alignment:
                                              AlignmentDirectional.centerStart,
                                          child: Text(
                                            l10n.settingsCachedSummary(
                                              syncState.cachedCoursesCount,
                                              syncState.cachedModulesCount,
                                            ),
                                            key: ValueKey<String>(
                                              '${syncState.cachedCoursesCount}_${syncState.cachedModulesCount}',
                                            ),
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: theme.colorScheme.onSurface
                                                  .withValues(alpha: 0.68),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: AnimatedOpacity(
                                                opacity: (syncState.isOnline &&
                                                        !syncState.isSyncing)
                                                    ? 1.0
                                                    : 0.55,
                                                duration: AppMotion.resolve(
                                                  context,
                                                  AppMotion.fast,
                                                ),
                                                curve: AppMotion.curve,
                                                child: FilledButton.tonalIcon(
                                                  onPressed:
                                                      syncState.isOnline &&
                                                              !syncState
                                                                  .isSyncing
                                                          ? () => context
                                                              .read<
                                                                  OfflineSyncBloc>()
                                                              .add(
                                                                const OfflineSyncFlushRequested(),
                                                              )
                                                          : null,
                                                  icon: AppAnimatedSwitch(
                                                    duration: AppMotion.fast,
                                                    scaleBegin: 0.85,
                                                    child: syncState.isSyncing
                                                        ? const SizedBox(
                                                            key: ValueKey<bool>(
                                                              true,
                                                            ),
                                                            width: 16,
                                                            height: 16,
                                                            child:
                                                                CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                            ),
                                                          )
                                                        : const Icon(
                                                            Icons.sync_rounded,
                                                            key: ValueKey<bool>(
                                                              false,
                                                            ),
                                                          ),
                                                  ),
                                                  label: Text(
                                                    l10n.settingsSyncNowButton,
                                                  ),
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

class _SettingsOption<T> {
  const _SettingsOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

class _SettingsOptionBar<T> extends StatelessWidget {
  const _SettingsOptionBar({
    required this.options,
    required this.selectedValue,
    required this.onChanged,
  });

  final List<_SettingsOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final count = options.length;
    final selectedIndex = options.indexWhere((o) => o.value == selectedValue);
    final safeIndex = selectedIndex < 0 ? 0 : selectedIndex;
    final alignX = count <= 1 ? 0.0 : -1.0 + (2.0 * safeIndex / (count - 1));

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.cardBorder.withValues(alpha: 0.5)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: Alignment(alignX, 0),
              duration: AppMotion.resolve(context, AppMotion.standard),
              curve: AppMotion.curve,
              child: FractionallySizedBox(
                widthFactor: count <= 1 ? 1.0 : 1 / count,
                heightFactor: 1.0,
                child: AnimatedContainer(
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  curve: AppMotion.curve,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final opt in options)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onChanged(opt.value),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (opt.icon != null) ...[
                                Icon(
                                  opt.icon,
                                  size: 16,
                                  color: opt.value == selectedValue
                                      ? theme.colorScheme.onPrimary
                                      : theme.colorScheme.onSurface
                                          .withValues(alpha: 0.72),
                                ),
                                const SizedBox(width: 5),
                              ],
                              AnimatedDefaultTextStyle(
                                duration: AppMotion.resolve(
                                  context,
                                  AppMotion.fast,
                                ),
                                curve: AppMotion.curve,
                                style: (theme.textTheme.labelLarge ??
                                        const TextStyle())
                                    .copyWith(
                                  fontWeight: opt.value == selectedValue
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: opt.value == selectedValue
                                      ? theme.colorScheme.onPrimary
                                      : theme.colorScheme.onSurface
                                          .withValues(alpha: 0.72),
                                ),
                                child: Text(opt.label, maxLines: 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
