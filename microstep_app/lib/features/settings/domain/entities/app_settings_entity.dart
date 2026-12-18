import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class AppSettingsEntity extends Equatable {
  const AppSettingsEntity({
    required this.themeMode,
    required this.localeCode,
    required this.reminderEnabled,
    required this.reminderTime,
    this.reminderTimes = const [],
    this.fcmToken,
    this.onboardingCompleted = false,
    this.offlineDownloadsEnabled = true,
  });

  final ThemeMode themeMode;
  final String localeCode; // 'ru' | 'kk' | 'en'
  final bool reminderEnabled;
  final String reminderTime; // Primary 'HH:mm'
  final List<String> reminderTimes; // Sorted unique 'HH:mm' list
  final String? fcmToken;
  final bool onboardingCompleted;
  final bool offlineDownloadsEnabled;

  Locale get locale => Locale(localeCode);

  /// Always returns at least one reminder time (falling back to [reminderTime]).
  List<String> get effectiveReminderTimes =>
      reminderTimes.isNotEmpty ? reminderTimes : [reminderTime];

  AppSettingsEntity copyWith({
    ThemeMode? themeMode,
    String? localeCode,
    bool? reminderEnabled,
    String? reminderTime,
    List<String>? reminderTimes,
    String? fcmToken,
    bool? onboardingCompleted,
    bool? offlineDownloadsEnabled,
  }) {
    return AppSettingsEntity(
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      fcmToken: fcmToken ?? this.fcmToken,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      offlineDownloadsEnabled:
          offlineDownloadsEnabled ?? this.offlineDownloadsEnabled,
    );
  }

  @override
  List<Object?> get props => [
        themeMode,
        localeCode,
        reminderEnabled,
        reminderTime,
        reminderTimes,
        fcmToken,
        onboardingCompleted,
        offlineDownloadsEnabled,
      ];
}
