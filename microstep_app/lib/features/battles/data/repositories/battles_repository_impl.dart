import 'package:connectivity_plus/connectivity_plus.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/battle_entities.dart';
import '../../domain/entities/battle_ws_entities.dart';
import '../../domain/repositories/battles_repository.dart';
import '../datasources/battle_ws_data_source.dart';
import '../datasources/battles_remote_data_source.dart';

/// Online-only repository implementation for Battles (no Hive cache).
final class BattlesRepositoryImpl implements BattlesRepository {
  BattlesRepositoryImpl({
    required BattlesRemoteDataSource remoteDataSource,
    required BattleWsDataSource wsDataSource,
    Connectivity? connectivity,
  })  : _remote = remoteDataSource,
        _ws = wsDataSource,
        _connectivity = connectivity ?? Connectivity();

  final BattlesRemoteDataSource _remote;
  final BattleWsDataSource _ws;
  final Connectivity _connectivity;

  Future<bool> _hasInternet() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.isNotEmpty &&
          !results.every((r) => r == ConnectivityResult.none);
    } catch (_) {
      // Safe fallback in environments without connectivity platform channels.
      return true;
    }
  }

  Future<Result<T>> _guardOnline<T>(Future<T> Function() action) async {
    if (!await _hasInternet()) {
      return const Err(NetworkFailure());
    }
    try {
      return Success(await action());
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<List<BattlefieldSummaryEntity>>> getBattlefields({
    required String scope,
  }) =>
      _guardOnline(() => _remote.getBattlefields(scope: scope));

  @override
  Future<Result<BattlefieldDetailEntity>> getBattlefieldDetail(
    String battlefieldId,
  ) =>
      _guardOnline(() => _remote.getBattlefieldDetail(battlefieldId));

  @override
  Future<Result<BattlefieldDetailEntity>> createBattlefield(
    BattlefieldWriteInput input,
  ) =>
      _guardOnline(() => _remote.createBattlefield(input));

  @override
  Future<Result<BattlefieldDetailEntity>> updateBattlefield(
    String battlefieldId,
    BattlefieldWriteInput input,
  ) =>
      _guardOnline(() => _remote.updateBattlefield(battlefieldId, input));

  @override
  Future<Result<void>> deleteBattlefield(String battlefieldId) =>
      _guardOnline(() => _remote.deleteBattlefield(battlefieldId));

  @override
  Future<Result<BattleAiConfigEntity>> getAiConfig() =>
      _guardOnline(_remote.getAiConfig);

  @override
  Future<Result<GenerateBattleQuestionsResultEntity>> generateQuestions(
    GenerateBattleQuestionsInput input,
  ) =>
      _guardOnline(() => _remote.generateQuestions(input));

  @override
  Future<Result<List<PublicBattleRoomEntity>>> getPublicRooms() =>
      _guardOnline(_remote.getPublicRooms);

  @override
  Future<Result<BattleRoomCreatedEntity>> createRoom({
    required String battlefieldId,
    required bool isPublic,
    int maxPlayers = 10,
  }) =>
      _guardOnline(
        () => _remote.createRoom(
          battlefieldId: battlefieldId,
          isPublic: isPublic,
          maxPlayers: maxPlayers,
        ),
      );

  @override
  Future<Result<BattleRoomCheckEntity>> checkRoom(String roomCode) =>
      _guardOnline(() => _remote.checkRoom(roomCode));

  @override
  Future<Result<BattleRoomConnection>> connectToRoom({
    required String roomCode,
    required String playerId,
    required String displayName,
  }) =>
      _guardOnline(
        () => _ws.connect(
          roomCode: roomCode,
          playerId: playerId,
          displayName: displayName,
        ),
      );
}
