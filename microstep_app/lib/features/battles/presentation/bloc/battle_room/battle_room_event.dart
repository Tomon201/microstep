import 'package:equatable/equatable.dart';

import '../../../domain/entities/battle_ws_entities.dart';

sealed class BattleRoomEvent extends Equatable {
  const BattleRoomEvent();

  @override
  List<Object?> get props => const [];
}

final class BattleRoomConnectRequested extends BattleRoomEvent {
  const BattleRoomConnectRequested({
    required this.roomCode,
    required this.playerId,
    required this.displayName,
  });

  final String roomCode;
  final String playerId;
  final String displayName;

  @override
  List<Object?> get props => [roomCode, playerId, displayName];
}

final class BattleRoomServerEventReceived extends BattleRoomEvent {
  const BattleRoomServerEventReceived(this.event);

  final BattleServerEvent event;

  @override
  List<Object?> get props => [event];
}

final class BattleRoomConnectionLost extends BattleRoomEvent {
  const BattleRoomConnectionLost();
}

final class BattleRoomStartMatchPressed extends BattleRoomEvent {
  const BattleRoomStartMatchPressed();
}

final class BattleRoomAnswerSubmitted extends BattleRoomEvent {
  const BattleRoomAnswerSubmitted(this.answerIndex);

  final int answerIndex;

  @override
  List<Object?> get props => [answerIndex];
}

final class BattleRoomQuestionPicked extends BattleRoomEvent {
  const BattleRoomQuestionPicked(this.questionId);

  final String questionId;

  @override
  List<Object?> get props => [questionId];
}

final class BattleRoomRematchPressed extends BattleRoomEvent {
  const BattleRoomRematchPressed();
}

final class BattleRoomLeaveRequested extends BattleRoomEvent {
  const BattleRoomLeaveRequested();
}
