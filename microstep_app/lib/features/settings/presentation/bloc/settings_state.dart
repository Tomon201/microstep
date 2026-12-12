import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/app_settings_entity.dart';

final class SettingsState extends Equatable {
  const SettingsState({
    required this.settings,
    this.isSaving = false,
    this.errorMessage,
  });

  factory SettingsState.initial() => const SettingsState(
        settings: AppSettingsEntity(
          themeMode: ThemeMode.system,
          localeCode: 'ru',
          reminderEnabled: true,
          reminderTime: '20:00',
        ),
      );

  final AppSettingsEntity settings;
  final bool isSaving;
  final String? errorMessage;

  SettingsState copyWith({
    AppSettingsEntity? settings,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [settings, isSaving, errorMessage];
}
