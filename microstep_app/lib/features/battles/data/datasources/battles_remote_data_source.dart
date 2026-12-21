import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/battle_entities.dart';
import '../models/battle_models.dart';

/// Online-only remote data source for Battles REST API (zero Hive cache).
abstract interface class BattlesRemoteDataSource {
  Future<List<BattlefieldSummaryModel>> getBattlefields({
    required String scope,
  });

  Future<BattlefieldDetailModel> getBattlefieldDetail(String battlefieldId);

  Future<BattlefieldDetailModel> createBattlefield(
    BattlefieldWriteInput input,
  );

  Future<BattlefieldDetailModel> updateBattlefield(
    String battlefieldId,
    BattlefieldWriteInput input,
  );

  Future<void> deleteBattlefield(String battlefieldId);

  Future<BattleAiConfigModel> getAiConfig();

  Future<GenerateBattleQuestionsResultModel> generateQuestions(
    GenerateBattleQuestionsInput input,
  );

  Future<List<PublicBattleRoomModel>> getPublicRooms();

  Future<BattleRoomCreatedModel> createRoom({
    required String battlefieldId,
    required bool isPublic,
    int maxPlayers = 10,
  });

  Future<BattleRoomCheckModel> checkRoom(String roomCode);
}

final class BattlesRemoteDataSourceImpl implements BattlesRemoteDataSource {
  const BattlesRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  static final Options _aiOptions = Options(
    sendTimeout: AppConfig.aiGenerationTimeout,
    receiveTimeout: AppConfig.aiGenerationTimeout,
  );

  @override
  Future<List<BattlefieldSummaryModel>> getBattlefields({
    required String scope,
  }) async {
    final data = await _dioClient.get<List<dynamic>>(
      ApiEndpoints.battlefields,
      queryParameters: {'scope': scope},
    );
    return data
        .whereType<Map>()
        .map((e) => BattlefieldSummaryModel.fromJson(
              Map<String, dynamic>.from(e),
            ))
        .toList();
  }

  @override
  Future<BattlefieldDetailModel> getBattlefieldDetail(
    String battlefieldId,
  ) async {
    final data = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.battlefieldById(battlefieldId),
    );
    return BattlefieldDetailModel.fromJson(data);
  }

  @override
  Future<BattlefieldDetailModel> createBattlefield(
    BattlefieldWriteInput input,
  ) async {
    final data = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.battlefields,
      data: BattlefieldWriteInputModel(input).toJson(),
    );
    return BattlefieldDetailModel.fromJson(data);
  }

  @override
  Future<BattlefieldDetailModel> updateBattlefield(
    String battlefieldId,
    BattlefieldWriteInput input,
  ) async {
    final data = await _dioClient.put<Map<String, dynamic>>(
      ApiEndpoints.battlefieldById(battlefieldId),
      data: BattlefieldWriteInputModel(input).toJson(),
    );
    return BattlefieldDetailModel.fromJson(data);
  }

  @override
  Future<void> deleteBattlefield(String battlefieldId) async {
    await _dioClient.delete<dynamic>(
      ApiEndpoints.battlefieldById(battlefieldId),
    );
  }

  @override
  Future<BattleAiConfigModel> getAiConfig() async {
    final data = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.battlesAiConfig,
    );
    return BattleAiConfigModel.fromJson(data);
  }

  @override
  Future<GenerateBattleQuestionsResultModel> generateQuestions(
    GenerateBattleQuestionsInput input,
  ) async {
    final trimmedDesc = input.description?.trim();
    final data = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.battlesAiGenerateQuestions,
      data: {
        'topic': input.topic.trim(),
        'description':
            (trimmedDesc != null && trimmedDesc.isNotEmpty) ? trimmedDesc : null,
        'question_count': input.questionCount,
        'options_count': input.optionsCount,
        'difficulty': input.difficulty,
        'language': input.language,
      },
      options: _aiOptions,
    );
    return GenerateBattleQuestionsResultModel.fromJson(data);
  }

  @override
  Future<List<PublicBattleRoomModel>> getPublicRooms() async {
    final data = await _dioClient.get<List<dynamic>>(
      ApiEndpoints.battleRoomsPublic,
    );
    return data
        .whereType<Map>()
        .map((e) => PublicBattleRoomModel.fromJson(
              Map<String, dynamic>.from(e),
            ))
        .toList();
  }

  @override
  Future<BattleRoomCreatedModel> createRoom({
    required String battlefieldId,
    required bool isPublic,
    int maxPlayers = 10,
  }) async {
    final data = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.battleRooms,
      data: {
        'battlefield_id': battlefieldId,
        'is_public': isPublic,
        'max_players': maxPlayers,
      },
    );
    return BattleRoomCreatedModel.fromJson(data);
  }

  @override
  Future<BattleRoomCheckModel> checkRoom(String roomCode) async {
    final data = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.battleRoomByCode(roomCode),
    );
    return BattleRoomCheckModel.fromJson(data);
  }
}
