import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => const [];
}

final class SettingsStarted extends SettingsEvent {
  const SettingsStarted();
}

final class SettingsThemeChanged extends SettingsEvent {
  const SettingsThemeChanged(this.themeMode);
  final ThemeMode themeMode;

  @override
  List<Object?> get props => [themeMode];
}

final class SettingsLocaleChanged extends SettingsEvent {
  const SettingsLocaleChanged(this.localeCode);
  final String localeCode;

  @override
  List<Object?> get props => [localeCode];
}

final class SettingsReminderUpdated extends SettingsEvent {
  const SettingsReminderUpdated({
    required this.enabled,
    required this.reminderTime,
    this.reminderTimes,
    this.fcmToken,
  });

  final bool enabled;
  final String reminderTime;
  final List<String>? reminderTimes;
  final String? fcmToken;

  @override
  List<Object?> get props => [enabled, reminderTime, reminderTimes, fcmToken];
}

final class SettingsOnboardingCompleted extends SettingsEvent {
  const SettingsOnboardingCompleted();
}

final class SettingsOfflineDownloadsToggled extends SettingsEvent {
  const SettingsOfflineDownloadsToggled(this.enabled);
  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}
