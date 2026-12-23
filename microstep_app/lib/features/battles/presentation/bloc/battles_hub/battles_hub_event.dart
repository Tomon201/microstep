import 'package:equatable/equatable.dart';

enum BattleHubTab { openRooms, publicBattlefields, myBattlefields }

sealed class BattlesHubEvent extends Equatable {
  const BattlesHubEvent();

  @override
  List<Object?> get props => const [];
}

final class BattlesHubStarted extends BattlesHubEvent {
  const BattlesHubStarted();
}

final class BattlesHubTabSelected extends BattlesHubEvent {
  const BattlesHubTabSelected(this.tab);

  final BattleHubTab tab;

  @override
  List<Object?> get props => [tab];
}

final class BattlesHubRefreshed extends BattlesHubEvent {
  const BattlesHubRefreshed({this.tab});

  final BattleHubTab? tab;

  @override
  List<Object?> get props => [tab];
}

final class BattlesHubJoinByCodeSubmitted extends BattlesHubEvent {
  const BattlesHubJoinByCodeSubmitted(this.roomCode);

  final String roomCode;

  @override
  List<Object?> get props => [roomCode];
}

final class BattlesHubJoinStateCleared extends BattlesHubEvent {
  const BattlesHubJoinStateCleared();
}
