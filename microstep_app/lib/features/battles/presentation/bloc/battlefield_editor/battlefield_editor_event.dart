import 'package:equatable/equatable.dart';

import '../../../domain/entities/battle_entities.dart';

sealed class BattlefieldEditorEvent extends Equatable {
  const BattlefieldEditorEvent();

  @override
  List<Object?> get props => const [];
}

final class BattlefieldEditorLoadRequested extends BattlefieldEditorEvent {
  const BattlefieldEditorLoadRequested(this.battlefieldId);

  final String battlefieldId;

  @override
  List<Object?> get props => [battlefieldId];
}

final class BattlefieldEditorSaveRequested extends BattlefieldEditorEvent {
  const BattlefieldEditorSaveRequested({
    this.battlefieldId,
    required this.input,
  });

  final String? battlefieldId;
  final BattlefieldWriteInput input;

  @override
  List<Object?> get props => [battlefieldId, input];
}

final class BattlefieldEditorAiConfigRequested extends BattlefieldEditorEvent {
  const BattlefieldEditorAiConfigRequested();
}

final class BattlefieldEditorAiGenerateRequested
    extends BattlefieldEditorEvent {
  const BattlefieldEditorAiGenerateRequested(this.input);

  final GenerateBattleQuestionsInput input;

  @override
  List<Object?> get props => [input];
}

final class BattlefieldEditorAiErrorCleared extends BattlefieldEditorEvent {
  const BattlefieldEditorAiErrorCleared();
}
