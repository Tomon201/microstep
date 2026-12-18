import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/settings_usecases.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({
    required SettingsRepository repository,
    required UpdateThemeModeUseCase updateThemeMode,
    required UpdateLocaleUseCase updateLocale,
    required UpdateReminderSettingsUseCase updateReminderSettings,
  })  : _repository = repository,
        _updateThemeMode = updateThemeMode,
        _updateLocale = updateLocale,
        _updateReminderSettings = updateReminderSettings,
        super(SettingsState(settings: repository.readLocalSettings())) {
    on<SettingsStarted>(_onStarted);
    on<SettingsThemeChanged>(_onThemeChanged);
    on<SettingsLocaleChanged>(_onLocaleChanged);
    on<SettingsReminderUpdated>(_onReminderUpdated);
    on<SettingsOnboardingCompleted>(_onOnboardingCompleted);
    on<SettingsOfflineDownloadsToggled>(_onOfflineDownloadsToggled);
  }

  final SettingsRepository _repository;
  final UpdateThemeModeUseCase _updateThemeMode;
  final UpdateLocaleUseCase _updateLocale;
  final UpdateReminderSettingsUseCase _updateReminderSettings;

  void _onStarted(SettingsStarted event, Emitter<SettingsState> emit) {
    emit(
      state.copyWith(
        settings: _repository.readLocalSettings(),
        clearError: true,
      ),
    );
  }

  Future<void> _onThemeChanged(
    SettingsThemeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final result = await _updateThemeMode(event.themeMode);
    result.fold(
      onFailure: (failure) => emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (updated) =>
          emit(state.copyWith(settings: updated, clearError: true)),
    );
  }

  Future<void> _onLocaleChanged(
    SettingsLocaleChanged event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    final result = await _updateLocale(event.localeCode);
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(isSaving: false, errorMessage: failure.message)),
      onSuccess: (updated) => emit(
        state.copyWith(settings: updated, isSaving: false, clearError: true),
      ),
    );
  }

  Future<void> _onReminderUpdated(
    SettingsReminderUpdated event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    final result = await _updateReminderSettings(
      UpdateReminderParams(
        enabled: event.enabled,
        reminderTime: event.reminderTime,
        reminderTimes: event.reminderTimes,
        fcmToken: event.fcmToken,
      ),
    );
    result.fold(
      onFailure: (failure) =>
          emit(state.copyWith(isSaving: false, errorMessage: failure.message)),
      onSuccess: (updated) => emit(
        state.copyWith(settings: updated, isSaving: false, clearError: true),
      ),
    );
  }

  Future<void> _onOnboardingCompleted(
    SettingsOnboardingCompleted event,
    Emitter<SettingsState> emit,
  ) async {
    final result = await _repository.completeOnboarding();
    result.fold(
      onFailure: (failure) => emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (updated) =>
          emit(state.copyWith(settings: updated, clearError: true)),
    );
  }

  Future<void> _onOfflineDownloadsToggled(
    SettingsOfflineDownloadsToggled event,
    Emitter<SettingsState> emit,
  ) async {
    final result = await _repository.updateOfflineDownloads(event.enabled);
    result.fold(
      onFailure: (failure) => emit(state.copyWith(errorMessage: failure.message)),
      onSuccess: (updated) =>
          emit(state.copyWith(settings: updated, clearError: true)),
    );
  }
}
