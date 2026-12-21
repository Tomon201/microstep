import '../../../../core/errors/failures.dart';
import '../entities/battle_entities.dart';
import '../entities/battle_ws_entities.dart';

abstract interface class BattlesRepository {
  Future<Result<List<BattlefieldSummaryEntity>>> getBattlefields({
    required String scope,
  });

  Future<Result<BattlefieldDetailEntity>> getBattlefieldDetail(
    String battlefieldId,
  );

  Future<Result<BattlefieldDetailEntity>> createBattlefield(
    BattlefieldWriteInput input,
  );

  Future<Result<BattlefieldDetailEntity>> updateBattlefield(
    String battlefieldId,
    BattlefieldWriteInput input,
  );

  Future<Result<void>> deleteBattlefield(String battlefieldId);

  Future<Result<BattleAiConfigEntity>> getAiConfig();

  Future<Result<GenerateBattleQuestionsResultEntity>> generateQuestions(
    GenerateBattleQuestionsInput input,
  );

  Future<Result<List<PublicBattleRoomEntity>>> getPublicRooms();

  Future<Result<BattleRoomCreatedEntity>> createRoom({
    required String battlefieldId,
    required bool isPublic,
    int maxPlayers = 10,
  });

  Future<Result<BattleRoomCheckEntity>> checkRoom(String roomCode);

  Future<Result<BattleRoomConnection>> connectToRoom({
    required String roomCode,
    required String playerId,
    required String displayName,
  });
}
