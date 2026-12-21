import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/battle_entities.dart';
import '../repositories/battles_repository.dart';

class GetBattlefieldsUseCase
    implements UseCase<List<BattlefieldSummaryEntity>, String> {
  const GetBattlefieldsUseCase(this._repository);

  final BattlesRepository _repository;

  @override
  Future<Result<List<BattlefieldSummaryEntity>>> call(String scope) =>
      _repository.getBattlefields(scope: scope);
}

class GetBattlefieldDetailUseCase
    implements UseCase<BattlefieldDetailEntity, String> {
  const GetBattlefieldDetailUseCase(this._repository);

  final BattlesRepository _repository;

  @override
  Future<Result<BattlefieldDetailEntity>> call(String battlefieldId) =>
      _repository.getBattlefieldDetail(battlefieldId);
}

class CreateBattlefieldUseCase
    implements UseCase<BattlefieldDetailEntity, BattlefieldWriteInput> {
  const CreateBattlefieldUseCase(this._repository);

  final BattlesRepository _repository;

  @override
  Future<Result<BattlefieldDetailEntity>> call(BattlefieldWriteInput input) =>
      _repository.createBattlefield(input);
}

class UpdateBattlefieldParams extends Equatable {
  const UpdateBattlefieldParams({
    required this.battlefieldId,
    required this.input,
  });

  final String battlefieldId;
  final BattlefieldWriteInput input;

  @override
  List<Object?> get props => [battlefieldId, input];
}

class UpdateBattlefieldUseCase
    implements UseCase<BattlefieldDetailEntity, UpdateBattlefieldParams> {
  const UpdateBattlefieldUseCase(this._repository);

  final BattlesRepository _repository;

  @override
  Future<Result<BattlefieldDetailEntity>> call(
    UpdateBattlefieldParams params,
  ) =>
      _repository.updateBattlefield(params.battlefieldId, params.input);
}

class DeleteBattlefieldUseCase implements UseCase<void, String> {
  const DeleteBattlefieldUseCase(this._repository);

  final BattlesRepository _repository;

  @override
  Future<Result<void>> call(String battlefieldId) =>
      _repository.deleteBattlefield(battlefieldId);
}

class GetBattleAiConfigUseCase implements UseCase<BattleAiConfigEntity, NoParams> {
  const GetBattleAiConfigUseCase(this._repository);

  final BattlesRepository _repository;

  @override
  Future<Result<BattleAiConfigEntity>> call(NoParams params) =>
      _repository.getAiConfig();
}

class GenerateBattleQuestionsUseCase
    implements
        UseCase<GenerateBattleQuestionsResultEntity,
            GenerateBattleQuestionsInput> {
  const GenerateBattleQuestionsUseCase(this._repository);

  final BattlesRepository _repository;

  @override
  Future<Result<GenerateBattleQuestionsResultEntity>> call(
    GenerateBattleQuestionsInput input,
  ) =>
      _repository.generateQuestions(input);
}

class GetPublicBattleRoomsUseCase
    implements UseCase<List<PublicBattleRoomEntity>, NoParams> {
  const GetPublicBattleRoomsUseCase(this._repository);

  final BattlesRepository _repository;

  @override
  Future<Result<List<PublicBattleRoomEntity>>> call(NoParams params) =>
      _repository.getPublicRooms();
}

class CreateBattleRoomParams extends Equatable {
  const CreateBattleRoomParams({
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

class CreateBattleRoomUseCase
    implements UseCase<BattleRoomCreatedEntity, CreateBattleRoomParams> {
  const CreateBattleRoomUseCase(this._repository);

  final BattlesRepository _repository;

  @override
  Future<Result<BattleRoomCreatedEntity>> call(CreateBattleRoomParams params) =>
      _repository.createRoom(
        battlefieldId: params.battlefieldId,
        isPublic: params.isPublic,
        maxPlayers: params.maxPlayers,
      );
}

class CheckBattleRoomUseCase implements UseCase<BattleRoomCheckEntity, String> {
  const CheckBattleRoomUseCase(this._repository);

  final BattlesRepository _repository;

  @override
  Future<Result<BattleRoomCheckEntity>> call(String roomCode) =>
      _repository.checkRoom(roomCode);
}
