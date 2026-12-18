import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/app_settings_entity.dart';
import '../repositories/settings_repository.dart';

class UpdateThemeModeUseCase
    implements UseCase<AppSettingsEntity, ThemeMode> {
  const UpdateThemeModeUseCase(this._repository);
  final SettingsRepository _repository;

  @override
  Future<Result<AppSettingsEntity>> call(ThemeMode mode) =>
      _repository.updateThemeMode(mode);
}

class UpdateLocaleUseCase implements UseCase<AppSettingsEntity, String> {
  const UpdateLocaleUseCase(this._repository);
  final SettingsRepository _repository;

  @override
  Future<Result<AppSettingsEntity>> call(String localeCode) =>
      _repository.updateLocale(localeCode);
}

final class UpdateReminderParams extends Equatable {
  const UpdateReminderParams({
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

class UpdateReminderSettingsUseCase
    implements UseCase<AppSettingsEntity, UpdateReminderParams> {
  const UpdateReminderSettingsUseCase(this._repository);
  final SettingsRepository _repository;

  @override
  Future<Result<AppSettingsEntity>> call(UpdateReminderParams params) =>
      _repository.updateReminderSettings(
        enabled: params.enabled,
        reminderTime: params.reminderTime,
        reminderTimes: params.reminderTimes,
        fcmToken: params.fcmToken,
      );
}
