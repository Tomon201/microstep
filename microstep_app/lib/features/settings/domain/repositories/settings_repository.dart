import 'package:flutter/material.dart';

import '../../../../core/errors/failures.dart';
import '../entities/app_settings_entity.dart';

abstract interface class SettingsRepository {
  AppSettingsEntity readLocalSettings();

  Future<Result<AppSettingsEntity>> updateThemeMode(ThemeMode mode);

  Future<Result<AppSettingsEntity>> updateLocale(String localeCode);

  Future<Result<AppSettingsEntity>> updateReminderSettings({
    required bool enabled,
    required String reminderTime,
    List<String>? reminderTimes,
    String? fcmToken,
  });

  Future<Result<AppSettingsEntity>> completeOnboarding();

  Future<Result<AppSettingsEntity>> updateOfflineDownloads(bool enabled);
}
