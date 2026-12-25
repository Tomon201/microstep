import 'package:equatable/equatable.dart';

sealed class BattlefieldDetailEvent extends Equatable {
  const BattlefieldDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class BattlefieldDetailRequested extends BattlefieldDetailEvent {
  const BattlefieldDetailRequested(this.battlefieldId);

  final String battlefieldId;

  @override
  List<Object?> get props => [battlefieldId];
}

final class BattlefieldRoomCreateRequested extends BattlefieldDetailEvent {
  const BattlefieldRoomCreateRequested({
    required this.battlefieldId,
    required this.isPublic,
    this.maxPlayers = 10,
  });

  final String battlefieldId;
  final bool isPublic;
  final int maxPlayers;

  @override
  List<Object?> get props => [battlefieldId, isPublic, maxPlayers];
}

final class BattlefieldDeleteRequested extends BattlefieldDetailEvent {
  const BattlefieldDeleteRequested(this.battlefieldId);

  final String battlefieldId;

  @override
  List<Object?> get props => [battlefieldId];
}

final class BattlefieldCreatedRoomCleared extends BattlefieldDetailEvent {
  const BattlefieldCreatedRoomCleared();
}
