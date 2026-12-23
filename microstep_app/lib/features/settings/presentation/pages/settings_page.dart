import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/guest_auth_guard.dart';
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

  String _localeDisplayName(String code) => switch (code) {
        'en' => 'English',
        'kk' => 'Қазақша',
        _ => 'Русский',
      };

  Future<void> _showLanguagePicker(
    BuildContext context,
    String currentCode,
  ) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const options = [
      ('ru', 'Русский'),
      ('en', 'English'),
      ('kk', 'Қазақша'),
    ];

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 8),
                child: Text(
                  l10n.settingsLanguageSection,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              for (final opt in options)
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  title: Text(
                    opt.$2,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: currentCode == opt.$1
                      ? Icon(
                          Icons.check_rounded,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    context
                        .read<SettingsBloc>()
                        .add(SettingsLocaleChanged(opt.$1));
                  },
                ),
            ],
          ),
        ),
      ),
    );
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
                final isGuest = authState.isGuest;
                final localeCode =
                    {'ru', 'kk', 'en'}.contains(settings.localeCode)
                        ? settings.localeCode
                        : 'ru';

                return SingleChildScrollView(
                  child: AdaptiveContentContainer(
                    maxWidth: 720,
                    child: StaggeredColumn(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Google-style Account Card at top
                        if (isGuest)
                          Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(color: colors.cardBorder),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          color: colors.surfaceMuted,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.person_outline_rounded,
                                          size: 28,
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.5),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              l10n.guestModeTitle,
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              l10n.guestSettingsDescription,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: theme
                                                    .colorScheme.onSurface
                                                    .withValues(alpha: 0.68),
                                                height: 1.35,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: FilledButton(
                                          onPressed: () =>
                                              openAuthForGuest(context),
                                          child: Text(l10n.authLoginButton),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () => openAuthForGuest(
                                            context,
                                            initialRegisterMode: true,
                                          ),
                                          child: Text(l10n.authRegisterTab),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          )
                        else if (user != null)
                          Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(color: colors.cardBorder),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              leading: CircleAvatar(
                                radius: 24,
                                backgroundColor: theme.colorScheme.primary
                                    .withValues(alpha: 0.14),
                                backgroundImage: (user.avatarUrl != null &&
                                        user.avatarUrl!.isNotEmpty)
                                    ? NetworkImage(user.avatarUrl!)
                                    : null,
                                child: (user.avatarUrl == null ||
                                        user.avatarUrl!.isEmpty)
                                    ? Text(
                                        user.displayName.isNotEmpty
                                            ? user.displayName[0].toUpperCase()
                                            : '?',
                                        style: TextStyle(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      )
                                    : null,
                              ),
                              title: Text(
                                user.displayName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              subtitle: Text(
                                user.email != null && user.email!.isNotEmpty
                                    ? user.email!
                                    : '@${user.username}',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => showBindOrUpgradeEmailDialog(
                                context,
                                isGuest: false,
                                initialEmail: user.email,
                                initialDisplayName: user.displayName,
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),

                        // Section: Appearance
                        Text(
                          l10n.settingsAppearanceSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  14,
                                  16,
                                  12,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.settingsThemeRowLabel,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    MicrostepSegmentedBar<ThemeMode>(
                                      selectedValue: settings.themeMode,
                                      options: [
                                        MicrostepSegmentOption(
                                          value: ThemeMode.light,
                                          label: l10n.settingsThemeLight,
                                        ),
                                        MicrostepSegmentOption(
                                          value: ThemeMode.dark,
                                          label: l10n.settingsThemeDark,
                                        ),
                                        MicrostepSegmentOption(
                                          value: ThemeMode.system,
                                          label: l10n.settingsThemeAutoShort,
                                        ),
                                      ],
                                      onChanged: (mode) {
                                        context.read<SettingsBloc>().add(
                                              SettingsThemeChanged(mode),
                                            );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: const Icon(Icons.language_rounded),
                                title: Text(
                                  l10n.settingsLanguageRowLabel,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _localeDisplayName(localeCode),
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.65),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.chevron_right_rounded),
                                  ],
                                ),
                                onTap: () =>
                                    _showLanguagePicker(context, localeCode),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Section: Learning (Reminders + Offline Sync)
                        Text(
                          l10n.settingsLearningSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Card(
                          child: Column(
                            children: [
                              SwitchListTile(
                                secondary: const Icon(
                                  Icons.notifications_none_rounded,
                                ),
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
                        const SizedBox(height: 12),
                        if (isGuest)
                          Card(
                            child: ListTile(
                              leading: Icon(
                                Icons.cloud_off_outlined,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.45),
                              ),
                              title: Text(
                                l10n.settingsSyncSection,
                                style: TextStyle(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.62),
                                ),
                              ),
                              subtitle: Text(l10n.guestAvailableAfterLogin),
                              trailing: Icon(
                                Icons.lock_outline_rounded,
                                size: 18,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.45),
                              ),
                              onTap: () => requireRegisteredUserOrPrompt(
                                context,
                                reason: l10n.guestSettingsDescription,
                              ),
                            ),
                          )
                        else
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
                                      title: Text(
                                        l10n.settingsOfflineDownloadToggle,
                                      ),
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
                                                      BorderRadius.circular(
                                                    999,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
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
                                                        style: theme.textTheme
                                                            .labelSmall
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
                                                          syncState
                                                              .pendingCount,
                                                        )
                                                      : l10n
                                                          .settingsAllSyncedLabel,
                                                  key: ValueKey<int>(
                                                    syncState.pendingCount,
                                                  ),
                                                  style: theme
                                                      .textTheme.bodySmall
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
                                            alignment: AlignmentDirectional
                                                .centerStart,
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
                                                color: theme
                                                    .colorScheme.onSurface
                                                    .withValues(alpha: 0.68),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 14),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: AnimatedOpacity(
                                                  opacity: (syncState
                                                              .isOnline &&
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
                                                              key: ValueKey<
                                                                  bool>(true),
                                                              width: 16,
                                                              height: 16,
                                                              child:
                                                                  CircularProgressIndicator(
                                                                strokeWidth: 2,
                                                              ),
                                                            )
                                                          : const Icon(
                                                              Icons
                                                                  .sync_rounded,
                                                              key: ValueKey<
                                                                  bool>(false),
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
                                                      _confirmClearCache(
                                                    context,
                                                  ),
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

                        // Section: About & Account
                        Text(
                          l10n.settingsAccountSection,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Card(
                          child: Column(
                            children: [
                              if (!isGuest) ...[
                                ListTile(
                                  leading: const Icon(Icons.email_outlined),
                                  title: Text(
                                    user?.email != null &&
                                            user!.email!.isNotEmpty
                                        ? l10n.settingsEmailBound(user.email!)
                                        : l10n.settingsBindEmailButton,
                                  ),
                                  trailing:
                                      const Icon(Icons.chevron_right_rounded),
                                  onTap: () => showBindOrUpgradeEmailDialog(
                                    context,
                                    isGuest: false,
                                    initialEmail: user?.email,
                                    initialDisplayName: user?.displayName,
                                  ),
                                ),
                                const Divider(height: 1),
                              ],
                              ListTile(
                                leading: const Icon(Icons.info_outline_rounded),
                                title: Text(l10n.settingsAboutTitle),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '1.0.0',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.55),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.chevron_right_rounded),
                                  ],
                                ),
                                onTap: () => _showAboutDialog(context),
                              ),
                              if (!isGuest) ...[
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
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  onTap: () =>
                                      showLogoutConfirmationDialog(context),
                                ),
                              ],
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
