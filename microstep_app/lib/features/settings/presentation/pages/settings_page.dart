import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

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

  Future<void> _showBindEmailDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final emailCtrl = TextEditingController();

    await showDialogWithControllers<void>(
      context: context,
      controllers: [emailCtrl],
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.settingsBindEmailButton),
        content: TextField(
          controller: emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(labelText: l10n.authEmailLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              final email = emailCtrl.text.trim();
              if (email.isEmpty) return;
              context.read<AuthBloc>().add(AuthBindEmailSubmitted(email));
              Navigator.of(dialogCtx).pop();
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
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
                          fontWeight: FontWeight.w600,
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
                                icon: const Icon(Icons.brightness_auto_outlined),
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
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'ru', label: Text('Русский')),
                              ButtonSegment(value: 'kk', label: Text('Қазақша')),
                              ButtonSegment(value: 'en', label: Text('English')),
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
                          fontWeight: FontWeight.w600,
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
                            ListTile(
                              leading: const Icon(Icons.access_time_outlined),
                              title: Text(l10n.settingsReminderTimeLabel),
                              trailing: Text(
                                settings.reminderTime,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              enabled: settings.reminderEnabled,
                              onTap: settings.reminderEnabled
                                  ? () => _pickReminderTime(context, settingsState)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.settingsOfflineSection,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: SwitchListTile(
                          secondary: const Icon(Icons.download_for_offline_outlined),
                          title: Text(l10n.settingsOfflineDownloadToggle),
                          value: settings.offlineDownloadsEnabled,
                          onChanged: (enabled) {
                            context.read<SettingsBloc>().add(
                                  SettingsOfflineDownloadsToggled(enabled),
                                );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.settingsAccountSection,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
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
                                    : l10n.settingsBindEmailButton,
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _showBindEmailDialog(context),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: Icon(
                                Icons.logout_rounded,
                                color: theme.colorScheme.error,
                              ),
                              title: Text(
                                l10n.settingsLogoutButton,
                                style: TextStyle(color: theme.colorScheme.error),
                              ),
                              onTap: () {
                                context.read<AuthBloc>().add(
                                      const AuthLogoutRequested(),
                                    );
                                Navigator.of(context).popUntil((r) => r.isFirst);
                              },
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
    );
  }
}
