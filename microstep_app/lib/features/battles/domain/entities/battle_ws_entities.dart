import 'package:equatable/equatable.dart';

class BattleParticipantEntity extends Equatable {
  const BattleParticipantEntity({
    required this.playerId,
    required this.displayName,
    required this.joinedAt,
    required this.isHost,
  });

  final String playerId;
  final String displayName;
  final DateTime joinedAt;
  final bool isHost;

  @override
  List<Object?> get props => [playerId, displayName, joinedAt, isHost];
}

class BattleRoundQuestionEntity extends Equatable {
  const BattleRoundQuestionEntity({
    required this.questionId,
    required this.text,
    required this.options,
    required this.difficulty,
  });

  final String questionId;
  final String text;
  final List<String> options;
  final String difficulty;

  @override
  List<Object?> get props => [questionId, text, options, difficulty];
}

class BattlePlayerResultEntity extends Equatable {
  const BattlePlayerResultEntity({
    required this.playerId,
    required this.displayName,
    this.answerIndex,
    required this.isCorrect,
    this.elapsedMs,
    required this.pointsEarned,
    required this.totalScore,
  });

  final String playerId;
  final String displayName;
  final int? answerIndex;
  final bool isCorrect;
  final int? elapsedMs;
  final int pointsEarned;
  final int totalScore;

  @override
  List<Object?> get props => [
        playerId,
        displayName,
        answerIndex,
        isCorrect,
        elapsedMs,
        pointsEarned,
        totalScore,
      ];
}

class BattleLeaderboardRowEntity extends Equatable {
  const BattleLeaderboardRowEntity({
    required this.rank,
    required this.playerId,
    required this.displayName,
    required this.score,
    required this.correctCount,
    required this.totalTimeMs,
    required this.isHost,
  });

  final int rank;
  final String playerId;
  final String displayName;
  final int score;
  final int correctCount;
  final int totalTimeMs;
  final bool isHost;

  BattleLeaderboardRowEntity copyWith({bool? isHost}) {
    return BattleLeaderboardRowEntity(
      rank: rank,
      playerId: playerId,
      displayName: displayName,
      score: score,
      correctCount: correctCount,
      totalTimeMs: totalTimeMs,
      isHost: isHost ?? this.isHost,
    );
  }

  @override
  List<Object?> get props => [
        rank,
        playerId,
        displayName,
        score,
        correctCount,
        totalTimeMs,
        isHost,
      ];
}

class BattleClosedCardEntity extends Equatable {
  const BattleClosedCardEntity({
    required this.questionId,
    required this.difficulty,
    this.pickerLabel,
    required this.cardNumber,
  });

  final String questionId;
  final String difficulty;
  final String? pickerLabel;
  final int cardNumber;

  @override
  List<Object?> get props => [questionId, difficulty, pickerLabel, cardNumber];
}

sealed class BattleServerEvent extends Equatable {
  const BattleServerEvent();

  @override
  List<Object?> get props => const [];
}

final class BattleLobbyStateEvent extends BattleServerEvent {
  const BattleLobbyStateEvent({
    required this.roomCode,
    required this.battlefieldId,
    required this.battlefieldTitle,
    required this.battlefieldDescription,
    required this.hostId,
    required this.isPublic,
    required this.maxPlayers,
    required this.answerTimeSec,
    required this.pickTimeSec,
    required this.scoringMode,
    required this.expiresAt,
    required this.canStart,
    required this.participants,
  });

  final String roomCode;
  final String battlefieldId;
  final String battlefieldTitle;
  final String battlefieldDescription;
  final String hostId;
  final bool isPublic;
  final int maxPlayers;
  final int answerTimeSec;
  final int pickTimeSec;
  final String scoringMode;
  final DateTime expiresAt;
  final bool canStart;
  final List<BattleParticipantEntity> participants;

  @override
  List<Object?> get props => [
        roomCode,
        battlefieldId,
        battlefieldTitle,
        battlefieldDescription,
        hostId,
        isPublic,
        maxPlayers,
        answerTimeSec,
        pickTimeSec,
        scoringMode,
        expiresAt,
        canStart,
        participants,
      ];
}

final class BattleCountdownEvent extends BattleServerEvent {
  const BattleCountdownEvent({
    required this.durationSec,
    required this.totalRounds,
    this.totalPlayers = 0,
    required this.scoringMode,
    required this.answerTimeSec,
    required this.pickTimeSec,
  });

  final int durationSec;
  final int totalRounds;
  final int totalPlayers;
  final String scoringMode;
  final int answerTimeSec;
  final int pickTimeSec;

  @override
  List<Object?> get props => [
        durationSec,
        totalRounds,
        totalPlayers,
        scoringMode,
        answerTimeSec,
        pickTimeSec,
      ];
}

final class BattleRoundQuestionEvent extends BattleServerEvent {
  const BattleRoundQuestionEvent({
    required this.roundNumber,
    required this.totalRounds,
    this.totalPlayers = 0,
    required this.durationSec,
    this.pickedByPlayerId,
    required this.wasAutoPicked,
    required this.question,
  });

  final int roundNumber;
  final int totalRounds;
  final int totalPlayers;
  final int durationSec;
  final String? pickedByPlayerId;
  final bool wasAutoPicked;
  final BattleRoundQuestionEntity question;

  @override
  List<Object?> get props => [
        roundNumber,
        totalRounds,
        totalPlayers,
        durationSec,
        pickedByPlayerId,
        wasAutoPicked,
        question,
      ];
}

final class BattlePlayerAnsweredEvent extends BattleServerEvent {
  const BattlePlayerAnsweredEvent({
    required this.roundNumber,
    required this.playerId,
    required this.answeredCount,
    required this.totalPlayers,
  });

  final int roundNumber;
  final String playerId;
  final int answeredCount;
  final int totalPlayers;

  @override
  List<Object?> get props => [
        roundNumber,
        playerId,
        answeredCount,
        totalPlayers,
      ];
}

final class BattleRoundResultEvent extends BattleServerEvent {
  const BattleRoundResultEvent({
    required this.roundNumber,
    required this.totalRounds,
    required this.durationSec,
    required this.questionId,
    required this.correctIndex,
    required this.scoringMode,
    this.roundWinnerId,
    this.nextPickerId,
    required this.playerResults,
    required this.leaderboard,
  });

  final int roundNumber;
  final int totalRounds;
  final int durationSec;
  final String questionId;
  final int correctIndex;
  final String scoringMode;
  final String? roundWinnerId;
  final String? nextPickerId;
  final List<BattlePlayerResultEntity> playerResults;
  final List<BattleLeaderboardRowEntity> leaderboard;

  @override
  List<Object?> get props => [
        roundNumber,
        totalRounds,
        durationSec,
        questionId,
        correctIndex,
        scoringMode,
        roundWinnerId,
        nextPickerId,
        playerResults,
        leaderboard,
      ];
}

final class BattlePickingNextEvent extends BattleServerEvent {
  const BattlePickingNextEvent({
    required this.nextRoundNumber,
    required this.totalRounds,
    required this.pickerId,
    required this.pickerDisplayName,
    required this.durationSec,
    required this.isPicker,
    required this.cards,
  });

  final int nextRoundNumber;
  final int totalRounds;
  final String pickerId;
  final String pickerDisplayName;
  final int durationSec;
  final bool isPicker;
  final List<BattleClosedCardEntity> cards;

  @override
  List<Object?> get props => [
        nextRoundNumber,
        totalRounds,
        pickerId,
        pickerDisplayName,
        durationSec,
        isPicker,
        cards,
      ];
}

final class BattleMatchFinishedEvent extends BattleServerEvent {
  const BattleMatchFinishedEvent({
    required this.totalRounds,
    required this.scoringMode,
    required this.winnerIds,
    required this.leaderboard,
    required this.canRematch,
    required this.expiresAt,
  });

  final int totalRounds;
  final String scoringMode;
  final List<String> winnerIds;
  final List<BattleLeaderboardRowEntity> leaderboard;
  final bool canRematch;
  final DateTime expiresAt;

  BattleMatchFinishedEvent copyWith({
    bool? canRematch,
    DateTime? expiresAt,
    List<BattleLeaderboardRowEntity>? leaderboard,
  }) {
    return BattleMatchFinishedEvent(
      totalRounds: totalRounds,
      scoringMode: scoringMode,
      winnerIds: winnerIds,
      leaderboard: leaderboard ?? this.leaderboard,
      canRematch: canRematch ?? this.canRematch,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  @override
  List<Object?> get props => [
        totalRounds,
        scoringMode,
        winnerIds,
        leaderboard,
        canRematch,
        expiresAt,
      ];
}

final class BattleFinishedStateEvent extends BattleServerEvent {
  const BattleFinishedStateEvent({
    required this.roomCode,
    required this.hostId,
    required this.canRematch,
    required this.expiresAt,
    this.leftPlayerId,
    this.leftDisplayName,
    required this.participants,
  });

  final String roomCode;
  final String hostId;
  final bool canRematch;
  final DateTime expiresAt;
  final String? leftPlayerId;
  final String? leftDisplayName;
  final List<BattleParticipantEntity> participants;

  @override
  List<Object?> get props => [
        roomCode,
        hostId,
        canRematch,
        expiresAt,
        leftPlayerId,
        leftDisplayName,
        participants,
      ];
}

final class BattleMatchCancelledEvent extends BattleServerEvent {
  const BattleMatchCancelledEvent({
    required this.reason,
    this.leftPlayerId,
    this.leftDisplayName,
  });

  final String reason;
  final String? leftPlayerId;
  final String? leftDisplayName;

  @override
  List<Object?> get props => [reason, leftPlayerId, leftDisplayName];
}

final class BattleServerErrorEvent extends BattleServerEvent {
  const BattleServerErrorEvent({required this.code});

  final String code;

  @override
  List<Object?> get props => [code];
}

/// Active WebSocket room connection handle controlled by `BattleRoomBloc`.
abstract interface class BattleRoomConnection {
  Stream<BattleServerEvent> get events;

  void sendStartMatch();

  void sendSubmitAnswer(int answerIndex);

  void sendPickQuestion(String questionId);

  void sendRematch();

  void sendLeave();

  Future<void> close();
}
