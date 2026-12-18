import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight settings storage backed by `SharedPreferences` (Plan v9 section 4):
/// - Theme mode (light / dark / system)
/// - Interface language (`ru` / `en`)
/// - Quizlet module display order (term first vs definition first, shuffle, favorites filter)
/// - Study reminder local settings
/// - Last opened course/module snapshot for the pinned «Продолжить» card on Home
class PreferencesStorage {
  PreferencesStorage(this._prefs);

  final SharedPreferences _prefs;

  static const String _themeModeKey = 'pref_theme_mode';
  static const String _localeCodeKey = 'pref_locale_code';
  static const String _termFirstKey = 'pref_quizlet_term_first';
  static const String _shuffleTermsKey = 'pref_quizlet_shuffle_terms';
  static const String _onlyFavoritesKey = 'pref_quizlet_only_favorites';
  static const String _reminderEnabledKey = 'pref_reminder_enabled';
  static const String _reminderTimeKey = 'pref_reminder_time';
  static const String _reminderTimesKey = 'pref_reminder_times';
  static const String _fcmTokenKey = 'pref_fcm_token';
  static const String _lastContinueItemKey = 'pref_last_continue_item_json';
  static const String _onboardingCompletedKey = 'pref_onboarding_completed';
  static const String _offlineDownloadsEnabledKey =
      'pref_offline_downloads_enabled';

  // --- Theme & Locale ---
  ThemeMode getThemeMode() {
    final raw = _prefs.getString(_themeModeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeModeKey, mode.name);

  String getLocaleCode() => _prefs.getString(_localeCodeKey) ?? 'ru';

  Future<void> setLocaleCode(String code) =>
      _prefs.setString(_localeCodeKey, code);

  // --- Quizlet Module Display Preferences ---
  bool getShowTermFirst() => _prefs.getBool(_termFirstKey) ?? true;

  Future<void> setShowTermFirst(bool value) =>
      _prefs.setBool(_termFirstKey, value);

  bool getShuffleTerms() => _prefs.getBool(_shuffleTermsKey) ?? false;

  Future<void> setShuffleTerms(bool value) =>
      _prefs.setBool(_shuffleTermsKey, value);

  bool getStudyOnlyFavorites() => _prefs.getBool(_onlyFavoritesKey) ?? false;

  Future<void> setStudyOnlyFavorites(bool value) =>
      _prefs.setBool(_onlyFavoritesKey, value);

  // --- Push / Local Reminders ---
  bool getReminderEnabled() => _prefs.getBool(_reminderEnabledKey) ?? true;

  Future<void> setReminderEnabled(bool enabled) =>
      _prefs.setBool(_reminderEnabledKey, enabled);

  String getReminderTime() => _prefs.getString(_reminderTimeKey) ?? '20:00';

  Future<void> setReminderTime(String hhMm) =>
      _prefs.setString(_reminderTimeKey, hhMm);

  List<String> getReminderTimes() {
    final stored = _prefs.getStringList(_reminderTimesKey);
    if (stored == null || stored.isEmpty) {
      return [getReminderTime()];
    }
    final normalized = stored
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return normalized.isEmpty ? [getReminderTime()] : normalized;
  }

  Future<void> setReminderTimes(List<String> times) async {
    final normalized = times
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    final safe = normalized.isEmpty ? [getReminderTime()] : normalized;
    await _prefs.setStringList(_reminderTimesKey, safe);
    await _prefs.setString(_reminderTimeKey, safe.first);
  }

  String? getFcmToken() => _prefs.getString(_fcmTokenKey);

  Future<void> setFcmToken(String? token) {
    if (token == null || token.isEmpty) {
      return _prefs.remove(_fcmTokenKey);
    }
    return _prefs.setString(_fcmTokenKey, token);
  }

  // --- Pinned «Продолжить» card local fallback ---
  Map<String, dynamic>? getLastContinueItemJson() {
    final raw = _prefs.getString(_lastContinueItemKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> setLastContinueItemJson(Map<String, dynamic>? json) {
    if (json == null) {
      return _prefs.remove(_lastContinueItemKey);
    }
    return _prefs.setString(_lastContinueItemKey, jsonEncode(json));
  }

  // --- Onboarding & Offline Downloads ---
  bool getOnboardingCompleted() =>
      _prefs.getBool(_onboardingCompletedKey) ?? false;

  Future<void> setOnboardingCompleted(bool value) =>
      _prefs.setBool(_onboardingCompletedKey, value);

  bool getOfflineDownloadsEnabled() =>
      _prefs.getBool(_offlineDownloadsEnabledKey) ?? true;

  Future<void> setOfflineDownloadsEnabled(bool value) =>
      _prefs.setBool(_offlineDownloadsEnabledKey, value);
}
