import '../../../../l10n/app_localizations.dart';

/// Maps backend machine-readable error codes to localized user copy.
String localizeBattleError(
  AppLocalizations l10n,
  String? rawCode, {
  bool isNetwork = false,
}) {
  if (isNetwork) return l10n.battleOfflineTitle;
  final code = rawCode?.trim() ?? '';
  return switch (code) {
    'error_insufficient_balance' => l10n.battleErrInsufficientBalance,
    'error_ai_rate_limited' => l10n.battleErrAiRateLimited,
    'error_ai_busy' => l10n.battleErrAiBusy,
    'error_ai_generation_failed' => l10n.battleErrAiGenerationFailed,
    'error_ai_unavailable' => l10n.battleErrAiUnavailable,
    'error_ai_topic_too_short' => l10n.battleErrAiTopicTooShort,
    'error_ai_topic_too_long' => l10n.battleErrAiTopicTooLong,
    'error_room_not_found' => l10n.battleErrRoomNotFound,
    'error_room_expired' => l10n.battleErrRoomExpired,
    'error_match_started' => l10n.battleErrMatchStarted,
    'error_room_full' => l10n.battleErrRoomFull,
    'error_battlefield_not_found' => l10n.battleErrBattlefieldNotFound,
    'error_forbidden' => l10n.battleErrForbidden,
    'error_unauthorized' || '4401' => l10n.battleErrAuthExpired,
    'error_not_enough_questions' => l10n.battleErrNotEnoughQuestions,
    'error_not_enough_players' => l10n.battleErrNotEnoughPlayers,
    'error_not_host' => l10n.battleErrNotHost,
    'error_already_answered' => l10n.battleErrAlreadyAnswered,
    _ => code.isNotEmpty && !code.startsWith('error_')
        ? code
        : l10n.battleErrGeneric,
  };
}

String localizeBattleCancelReason(
  AppLocalizations l10n,
  String? reason,
  String? leftDisplayName,
) {
  if (reason == 'match_cancelled_player_left' &&
      leftDisplayName != null &&
      leftDisplayName.trim().isNotEmpty) {
    return l10n.battleMatchCancelledPlayerLeft(leftDisplayName.trim());
  }
  return l10n.battleMatchCancelledGeneric;
}

String localizeBattleScoring(AppLocalizations l10n, String mode) {
  return mode == 'fixed' ? l10n.battleScoringFixed : l10n.battleScoringSpeed;
}

String localizeBattleDifficulty(AppLocalizations l10n, String difficulty) {
  return switch (difficulty) {
    'easy' => l10n.battleDifficultyEasy,
    'hard' => l10n.battleDifficultyHard,
    'mixed' => l10n.battleDifficultyMixed,
    _ => l10n.battleDifficultyMedium,
  };
}
