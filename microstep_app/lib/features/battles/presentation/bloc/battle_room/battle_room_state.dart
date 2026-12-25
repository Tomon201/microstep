import 'package:equatable/equatable.dart';

import '../../../domain/entities/battle_ws_entities.dart';

enum BattleRoomPhase {
  connecting,
  lobby,
  countdown,
  roundQuestion,
  roundResult,
  pickingNext,
  finished,
  cancelled,
  disconnected,
  offline,
  error,
}

final class BattleRoomState extends Equatable {
  const BattleRoomState({
    this.phase = BattleRoomPhase.connecting,
    this.roomCode = '',
    this.selfPlayerId = '',
    this.battlefieldTitle = '',
    this.battlefieldDescription = '',
    this.hostId = '',
    this.isPublic = false,
    this.maxPlayers = 10,
    this.answerTimeSec = 15,
    this.pickTimeSec = 7,
    this.scoringMode = 'speed_bonus',
    this.expiresAt,
    this.canStart = false,
    this.canRematch = false,
    this.participants = const [],
    this.roundNumber = 0,
    this.totalRounds = 0,
    this.phaseDurationSec = 0,
    this.phaseRevision = 0,
    this.currentQuestion,
    this.answeredCount = 0,
    this.totalPlayers = 0,
    this.selectedAnswerIndex,
    this.hasSubmittedAnswer = false,
    this.lastRoundResult,
    this.myScore = 0,
    this.wrongAnswerShakeTrigger = 0,
    this.pickingNext,
    this.pickedCardId,
    this.finishedResult,
    this.cancelReason,
    this.leftDisplayName,
    this.errorCode,
    this.toastErrorCode,
    this.toastRevision = 0,
    this.wasInActiveMatchOnDisconnect = false,
  });

  final BattleRoomPhase phase;
  final String roomCode;
  final String selfPlayerId;
  final String battlefieldTitle;
  final String battlefieldDescription;
  final String hostId;
  final bool isPublic;
  final int maxPlayers;
  final int answerTimeSec;
  final int pickTimeSec;
  final String scoringMode;
  final DateTime? expiresAt;
  final bool canStart;
  final bool canRematch;
  final List<BattleParticipantEntity> participants;

  final int roundNumber;
  final int totalRounds;
  final int phaseDurationSec;
  final int phaseRevision;

  final BattleRoundQuestionEntity? currentQuestion;
  final int answeredCount;
  final int totalPlayers;
  final int? selectedAnswerIndex;
  final bool hasSubmittedAnswer;
  final BattleRoundResultEvent? lastRoundResult;
  final int myScore;
  final int wrongAnswerShakeTrigger;

  final BattlePickingNextEvent? pickingNext;
  final String? pickedCardId;
  final BattleMatchFinishedEvent? finishedResult;

  final String? cancelReason;
  final String? leftDisplayName;
  final String? errorCode;
  final String? toastErrorCode;
  final int toastRevision;
  final bool wasInActiveMatchOnDisconnect;

  bool get isHost => selfPlayerId.isNotEmpty && selfPlayerId == hostId;

  bool get isActiveMatch =>
      phase == BattleRoomPhase.countdown ||
      phase == BattleRoomPhase.roundQuestion ||
      phase == BattleRoomPhase.roundResult ||
      phase == BattleRoomPhase.pickingNext;

  BattlePlayerResultEntity? get selfRoundResult {
    final result = lastRoundResult;
    if (result == null) return null;
    for (final row in result.playerResults) {
      if (row.playerId == selfPlayerId) return row;
    }
    return null;
  }

  BattleRoomState copyWith({
    BattleRoomPhase? phase,
    String? roomCode,
    String? selfPlayerId,
    String? battlefieldTitle,
    String? battlefieldDescription,
    String? hostId,
    bool? isPublic,
    int? maxPlayers,
    int? answerTimeSec,
    int? pickTimeSec,
    String? scoringMode,
    DateTime? expiresAt,
    bool? canStart,
    bool? canRematch,
    List<BattleParticipantEntity>? participants,
    int? roundNumber,
    int? totalRounds,
    int? phaseDurationSec,
    int? phaseRevision,
    BattleRoundQuestionEntity? currentQuestion,
    bool clearCurrentQuestion = false,
    int? answeredCount,
    int? totalPlayers,
    int? selectedAnswerIndex,
    bool clearSelectedAnswer = false,
    bool? hasSubmittedAnswer,
    BattleRoundResultEvent? lastRoundResult,
    bool clearLastRoundResult = false,
    int? myScore,
    int? wrongAnswerShakeTrigger,
    BattlePickingNextEvent? pickingNext,
    bool clearPickingNext = false,
    String? pickedCardId,
    bool clearPickedCardId = false,
    BattleMatchFinishedEvent? finishedResult,
    bool clearFinishedResult = false,
    String? cancelReason,
    String? leftDisplayName,
    String? errorCode,
    bool clearErrorCode = false,
    String? toastErrorCode,
    bool clearToastError = false,
    int? toastRevision,
    bool? wasInActiveMatchOnDisconnect,
  }) {
    return BattleRoomState(
      phase: phase ?? this.phase,
      roomCode: roomCode ?? this.roomCode,
      selfPlayerId: selfPlayerId ?? this.selfPlayerId,
      battlefieldTitle: battlefieldTitle ?? this.battlefieldTitle,
      battlefieldDescription:
          battlefieldDescription ?? this.battlefieldDescription,
      hostId: hostId ?? this.hostId,
      isPublic: isPublic ?? this.isPublic,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      answerTimeSec: answerTimeSec ?? this.answerTimeSec,
      pickTimeSec: pickTimeSec ?? this.pickTimeSec,
      scoringMode: scoringMode ?? this.scoringMode,
      expiresAt: expiresAt ?? this.expiresAt,
      canStart: canStart ?? this.canStart,
      canRematch: canRematch ?? this.canRematch,
      participants: participants ?? this.participants,
      roundNumber: roundNumber ?? this.roundNumber,
      totalRounds: totalRounds ?? this.totalRounds,
      phaseDurationSec: phaseDurationSec ?? this.phaseDurationSec,
      phaseRevision: phaseRevision ?? this.phaseRevision,
      currentQuestion: clearCurrentQuestion
          ? null
          : (currentQuestion ?? this.currentQuestion),
      answeredCount: answeredCount ?? this.answeredCount,
      totalPlayers: totalPlayers ?? this.totalPlayers,
      selectedAnswerIndex: clearSelectedAnswer
          ? null
          : (selectedAnswerIndex ?? this.selectedAnswerIndex),
      hasSubmittedAnswer: hasSubmittedAnswer ?? this.hasSubmittedAnswer,
      lastRoundResult: clearLastRoundResult
          ? null
          : (lastRoundResult ?? this.lastRoundResult),
      myScore: myScore ?? this.myScore,
      wrongAnswerShakeTrigger:
          wrongAnswerShakeTrigger ?? this.wrongAnswerShakeTrigger,
      pickingNext:
          clearPickingNext ? null : (pickingNext ?? this.pickingNext),
      pickedCardId:
          clearPickedCardId ? null : (pickedCardId ?? this.pickedCardId),
      finishedResult: clearFinishedResult
          ? null
          : (finishedResult ?? this.finishedResult),
      cancelReason: cancelReason ?? this.cancelReason,
      leftDisplayName: leftDisplayName ?? this.leftDisplayName,
      errorCode: clearErrorCode ? null : (errorCode ?? this.errorCode),
      toastErrorCode:
          clearToastError ? null : (toastErrorCode ?? this.toastErrorCode),
      toastRevision: toastRevision ?? this.toastRevision,
      wasInActiveMatchOnDisconnect:
          wasInActiveMatchOnDisconnect ?? this.wasInActiveMatchOnDisconnect,
    );
  }

  @override
  List<Object?> get props => [
        phase,
        roomCode,
        selfPlayerId,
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
        canRematch,
        participants,
        roundNumber,
        totalRounds,
        phaseDurationSec,
        phaseRevision,
        currentQuestion,
        answeredCount,
        totalPlayers,
        selectedAnswerIndex,
        hasSubmittedAnswer,
        lastRoundResult,
        myScore,
        wrongAnswerShakeTrigger,
        pickingNext,
        pickedCardId,
        finishedResult,
        cancelReason,
        leftDisplayName,
        errorCode,
        toastErrorCode,
        toastRevision,
        wasInActiveMatchOnDisconnect,
      ];
}
