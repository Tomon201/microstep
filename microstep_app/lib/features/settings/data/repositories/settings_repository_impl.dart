import 'package:flutter/material.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../../../core/storage/secure_token_storage.dart';
import '../../domain/entities/app_settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_remote_data_source.dart';

final class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl({
    required PreferencesStorage preferencesStorage,
    required TokenStorage tokenStorage,
    required SettingsRemoteDataSource remoteDataSource,
  })  : _preferences = preferencesStorage,
        _tokenStorage = tokenStorage,
        _remote = remoteDataSource;

  final PreferencesStorage _preferences;
  final TokenStorage _tokenStorage;
  final SettingsRemoteDataSource _remote;

  @override
  AppSettingsEntity readLocalSettings() {
    final reminderTimes = _preferences.getReminderTimes();
    return AppSettingsEntity(
      themeMode: _preferences.getThemeMode(),
      localeCode: _preferences.getLocaleCode(),
      reminderEnabled: _preferences.getReminderEnabled(),
      reminderTime: reminderTimes.first,
      reminderTimes: reminderTimes,
      fcmToken: _preferences.getFcmToken(),
      onboardingCompleted: _preferences.getOnboardingCompleted(),
      offlineDownloadsEnabled: _preferences.getOfflineDownloadsEnabled(),
    );
  }

  @override
  Future<Result<AppSettingsEntity>> updateThemeMode(ThemeMode mode) async {
    try {
      await _preferences.setThemeMode(mode);
      return Success(readLocalSettings());
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<AppSettingsEntity>> updateLocale(String localeCode) async {
    try {
      await _preferences.setLocaleCode(localeCode);
      if (await _tokenStorage.hasTokens()) {
        try {
          await _remote.patchRemoteSettings(preferredLang: localeCode);
        } catch (_) {
          // Local language switch still succeeds offline.
        }
      }
      return Success(readLocalSettings());
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<AppSettingsEntity>> updateReminderSettings({
    required bool enabled,
    required String reminderTime,
    List<String>? reminderTimes,
    String? fcmToken,
  }) async {
    try {
      await _preferences.setReminderEnabled(enabled);
      final List<String> resolvedTimes;
      if (reminderTimes != null && reminderTimes.isNotEmpty) {
        await _preferences.setReminderTimes(reminderTimes);
        resolvedTimes = _preferences.getReminderTimes();
      } else {
        final existing = _preferences.getReminderTimes();
        if (existing.length <= 1) {
          await _preferences.setReminderTimes([reminderTime]);
        } else {
          await _preferences.setReminderTime(reminderTime);
        }
        resolvedTimes = _preferences.getReminderTimes();
      }
      if (fcmToken != null) {
        await _preferences.setFcmToken(fcmToken);
      }
      if (await _tokenStorage.hasTokens()) {
        try {
          await _remote.patchRemoteSettings(
            reminderEnabled: enabled,
            reminderTime: resolvedTimes.first,
            fcmToken: fcmToken,
          );
        } catch (_) {
          // Local reminder settings remain saved when offline.
        }
      }
      return Success(readLocalSettings());
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<AppSettingsEntity>> completeOnboarding() async {
    try {
      await _preferences.setOnboardingCompleted(true);
      return Success(readLocalSettings());
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<AppSettingsEntity>> updateOfflineDownloads(bool enabled) async {
    try {
      await _preferences.setOfflineDownloadsEnabled(enabled);
      return Success(readLocalSettings());
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }
}
