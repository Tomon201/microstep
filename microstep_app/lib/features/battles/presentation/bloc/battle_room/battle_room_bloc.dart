import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/battle_ws_entities.dart';
import '../../../domain/repositories/battles_repository.dart';
import 'battle_room_event.dart';
import 'battle_room_state.dart';

/// Real-time WebSocket room BLoC: zero auto-polling timers, clean disposal.
class BattleRoomBloc extends Bloc<BattleRoomEvent, BattleRoomState> {
  BattleRoomBloc({required BattlesRepository repository})
      : _repository = repository,
        super(const BattleRoomState()) {
    on<BattleRoomConnectRequested>(_onConnectRequested);
    on<BattleRoomServerEventReceived>(_onServerEventReceived);
    on<BattleRoomConnectionLost>(_onConnectionLost);
    on<BattleRoomStartMatchPressed>(_onStartMatchPressed);
    on<BattleRoomAnswerSubmitted>(_onAnswerSubmitted);
    on<BattleRoomQuestionPicked>(_onQuestionPicked);
    on<BattleRoomRematchPressed>(_onRematchPressed);
    on<BattleRoomLeaveRequested>(_onLeaveRequested);
  }

  final BattlesRepository _repository;
  BattleRoomConnection? _connection;
  StreamSubscription<BattleServerEvent>? _subscription;
  bool _isLeaving = false;
  int _connectSeq = 0;

  static const Set<String> _fatalErrorCodes = {
    'error_unauthorized',
    'error_room_not_found',
    'error_room_expired',
    'error_match_started',
    'error_room_full',
    'error_invalid_params',
  };

  Future<void> _onConnectRequested(
    BattleRoomConnectRequested event,
    Emitter<BattleRoomState> emit,
  ) async {
    final seq = ++_connectSeq;
    _isLeaving = false;
    await _disposeSocket();
    if (isClosed || _isLeaving || seq != _connectSeq) return;

    emit(
      BattleRoomState(
        phase: BattleRoomPhase.connecting,
        roomCode: event.roomCode.trim(),
        selfPlayerId: event.playerId.trim(),
      ),
    );

    final res = await _repository.connectToRoom(
      roomCode: event.roomCode,
    );

    if (isClosed || _isLeaving || seq != _connectSeq) {
      await res.dataOrNull?.close();
      return;
    }

    res.fold(
      onFailure: (failure) {
        if (failure is NetworkFailure) {
          emit(
            state.copyWith(
              phase: BattleRoomPhase.offline,
              errorCode: failure.message,
            ),
          );
        } else if (failure is AuthFailure) {
          emit(
            state.copyWith(
              phase: BattleRoomPhase.error,
              errorCode: 'error_unauthorized',
            ),
          );
        } else {
          emit(
            state.copyWith(
              phase: BattleRoomPhase.error,
              errorCode: failure.message,
            ),
          );
        }
      },
      onSuccess: (connection) {
        _connection = connection;
        _subscription = connection.events.listen(
          (serverEvent) {
            if (!isClosed &&
                !_isLeaving &&
                seq == _connectSeq &&
                identical(_connection, connection)) {
              add(BattleRoomServerEventReceived(serverEvent));
            }
          },
          onError: (_, _) {
            if (!isClosed &&
                !_isLeaving &&
                seq == _connectSeq &&
                identical(_connection, connection)) {
              add(const BattleRoomConnectionLost());
            }
          },
          onDone: () {
            if (!isClosed &&
                !_isLeaving &&
                seq == _connectSeq &&
                identical(_connection, connection)) {
              add(const BattleRoomConnectionLost());
            }
          },
        );
      },
    );
  }

  Future<void> _onServerEventReceived(
    BattleRoomServerEventReceived wrapper,
    Emitter<BattleRoomState> emit,
  ) async {
    final event = wrapper.event;
    switch (event) {
      case BattleLobbyStateEvent():
        emit(
          state.copyWith(
            phase: BattleRoomPhase.lobby,
            roomCode: event.roomCode,
            battlefieldTitle: event.battlefieldTitle,
            battlefieldDescription: event.battlefieldDescription,
            hostId: event.hostId,
            isPublic: event.isPublic,
            maxPlayers: event.maxPlayers,
            answerTimeSec: event.answerTimeSec,
            pickTimeSec: event.pickTimeSec,
            scoringMode: event.scoringMode,
            expiresAt: event.expiresAt,
            canStart: event.canStart,
            canRematch: false,
            participants: event.participants,
            totalPlayers: event.participants.length,
            clearErrorCode: true,
            clearCurrentQuestion: true,
            clearSelectedAnswer: true,
            clearLastRoundResult: true,
            clearPickingNext: true,
            clearPickedCardId: true,
            clearFinishedResult: true,
            hasSubmittedAnswer: false,
          ),
        );

      case BattleCountdownEvent():
        emit(
          state.copyWith(
            phase: BattleRoomPhase.countdown,
            phaseDurationSec: event.durationSec,
            phaseRevision: state.phaseRevision + 1,
            totalRounds: event.totalRounds,
            answeredCount: 0,
            totalPlayers: event.totalPlayers > 0
                ? event.totalPlayers
                : state.totalPlayers,
            scoringMode: event.scoringMode,
            answerTimeSec: event.answerTimeSec,
            pickTimeSec: event.pickTimeSec,
            canRematch: false,
            roundNumber: 0,
            myScore: 0,
            clearCurrentQuestion: true,
            clearSelectedAnswer: true,
            clearLastRoundResult: true,
            clearPickingNext: true,
            clearPickedCardId: true,
            clearFinishedResult: true,
            hasSubmittedAnswer: false,
          ),
        );

      case BattleRoundQuestionEvent():
        emit(
          state.copyWith(
            phase: BattleRoomPhase.roundQuestion,
            roundNumber: event.roundNumber,
            totalRounds: event.totalRounds,
            phaseDurationSec: event.durationSec,
            phaseRevision: state.phaseRevision + 1,
            currentQuestion: event.question,
            answeredCount: 0,
            totalPlayers: event.totalPlayers > 0
                ? event.totalPlayers
                : state.totalPlayers,
            clearSelectedAnswer: true,
            hasSubmittedAnswer: false,
            clearLastRoundResult: true,
            clearPickingNext: true,
            clearPickedCardId: true,
          ),
        );

      case BattlePlayerAnsweredEvent():
        if (event.roundNumber == state.roundNumber) {
          emit(
            state.copyWith(
              answeredCount: event.answeredCount,
              totalPlayers: event.totalPlayers,
            ),
          );
        }

      case BattleRoundResultEvent():
        BattlePlayerResultEntity? myRow;
        for (final r in event.playerResults) {
          if (r.playerId == state.selfPlayerId) {
            myRow = r;
            break;
          }
        }
        final isWrong = myRow != null && !myRow.isCorrect;
        emit(
          state.copyWith(
            phase: BattleRoomPhase.roundResult,
            roundNumber: event.roundNumber,
            totalRounds: event.totalRounds,
            phaseDurationSec: event.durationSec,
            phaseRevision: state.phaseRevision + 1,
            lastRoundResult: event,
            myScore: myRow?.totalScore ?? state.myScore,
            wrongAnswerShakeTrigger: isWrong
                ? state.wrongAnswerShakeTrigger + 1
                : state.wrongAnswerShakeTrigger,
          ),
        );

      case BattlePickingNextEvent():
        emit(
          state.copyWith(
            phase: BattleRoomPhase.pickingNext,
            phaseDurationSec: event.durationSec,
            phaseRevision: state.phaseRevision + 1,
            totalRounds: event.totalRounds,
            pickingNext: event,
            clearPickedCardId: true,
          ),
        );

      case BattleMatchFinishedEvent():
        emit(
          state.copyWith(
            phase: BattleRoomPhase.finished,
            phaseDurationSec: 0,
            phaseRevision: state.phaseRevision + 1,
            totalRounds: event.totalRounds,
            scoringMode: event.scoringMode,
            canRematch: event.canRematch,
            finishedResult: event,
            expiresAt: event.expiresAt,
            clearPickingNext: true,
          ),
        );

      case BattleFinishedStateEvent():
        final updatedFinished = state.finishedResult?.copyWith(
          canRematch: event.canRematch,
          expiresAt: event.expiresAt,
          leaderboard: state.finishedResult!.leaderboard
              .map((row) => row.copyWith(isHost: row.playerId == event.hostId))
              .toList(),
        );
        emit(
          state.copyWith(
            roomCode: event.roomCode.isNotEmpty
                ? event.roomCode
                : state.roomCode,
            hostId: event.hostId,
            canRematch: event.canRematch,
            expiresAt: event.expiresAt,
            leftDisplayName: event.leftDisplayName,
            participants: event.participants,
            totalPlayers: event.participants.length,
            finishedResult: updatedFinished,
          ),
        );

      case BattleMatchCancelledEvent():
        emit(
          state.copyWith(
            phase: BattleRoomPhase.cancelled,
            phaseDurationSec: 0,
            phaseRevision: state.phaseRevision + 1,
            cancelReason: event.reason,
            leftDisplayName: event.leftDisplayName,
          ),
        );
        await _disposeSocket();

      case BattleServerErrorEvent():
        final isFatal = _fatalErrorCodes.contains(event.code) ||
            state.phase == BattleRoomPhase.connecting;
        if (isFatal) {
          emit(
            state.copyWith(
              phase: BattleRoomPhase.error,
              phaseDurationSec: 0,
              errorCode: event.code,
            ),
          );
          await _disposeSocket();
        } else {
          emit(
            state.copyWith(
              toastErrorCode: event.code,
              toastRevision: state.toastRevision + 1,
              hasSubmittedAnswer: event.code == 'error_already_answered'
                  ? true
                  : state.hasSubmittedAnswer,
            ),
          );
        }
    }
  }

  void _onConnectionLost(
    BattleRoomConnectionLost event,
    Emitter<BattleRoomState> emit,
  ) {
    if (_isLeaving) return;
    if (state.phase == BattleRoomPhase.cancelled ||
        state.phase == BattleRoomPhase.finished ||
        state.phase == BattleRoomPhase.error ||
        state.phase == BattleRoomPhase.offline ||
        state.phase == BattleRoomPhase.disconnected) {
      return;
    }
    emit(
      state.copyWith(
        phase: BattleRoomPhase.disconnected,
        phaseDurationSec: 0,
        wasInActiveMatchOnDisconnect: state.isActiveMatch,
      ),
    );
  }

  void _onStartMatchPressed(
    BattleRoomStartMatchPressed event,
    Emitter<BattleRoomState> emit,
  ) {
    if (!state.isHost || !state.canStart || state.phase != BattleRoomPhase.lobby) {
      return;
    }
    _connection?.sendStartMatch();
  }

  void _onAnswerSubmitted(
    BattleRoomAnswerSubmitted event,
    Emitter<BattleRoomState> emit,
  ) {
    if (state.phase != BattleRoomPhase.roundQuestion ||
        state.hasSubmittedAnswer) {
      return;
    }
    final question = state.currentQuestion;
    if (question == null ||
        event.answerIndex < 0 ||
        event.answerIndex >= question.options.length) {
      return;
    }
    emit(
      state.copyWith(
        selectedAnswerIndex: event.answerIndex,
        hasSubmittedAnswer: true,
      ),
    );
    _connection?.sendSubmitAnswer(event.answerIndex);
  }

  void _onQuestionPicked(
    BattleRoomQuestionPicked event,
    Emitter<BattleRoomState> emit,
  ) {
    final picking = state.pickingNext;
    if (state.phase != BattleRoomPhase.pickingNext ||
        picking == null ||
        !picking.isPicker ||
        state.pickedCardId != null) {
      return;
    }
    emit(state.copyWith(pickedCardId: event.questionId));
    _connection?.sendPickQuestion(event.questionId);
  }

  void _onRematchPressed(
    BattleRoomRematchPressed event,
    Emitter<BattleRoomState> emit,
  ) {
    final finished = state.finishedResult;
    if (!state.isHost ||
        state.phase != BattleRoomPhase.finished ||
        finished == null ||
        !state.canRematch ||
        !finished.canRematch) {
      return;
    }
    _connection?.sendRematch();
  }

  Future<void> _onLeaveRequested(
    BattleRoomLeaveRequested event,
    Emitter<BattleRoomState> emit,
  ) async {
    _isLeaving = true;
    ++_connectSeq;
    await _disposeSocket(sendLeave: true);
  }

  Future<void> _disposeSocket({bool sendLeave = false}) async {
    final sub = _subscription;
    _subscription = null;
    final conn = _connection;
    _connection = null;

    await sub?.cancel();

    if (conn != null) {
      if (sendLeave) {
        conn.sendLeave();
      }
      await conn.close();
    }
  }

  @override
  Future<void> close() async {
    _isLeaving = true;
    ++_connectSeq;
    await _disposeSocket(sendLeave: true);
    return super.close();
  }
}
