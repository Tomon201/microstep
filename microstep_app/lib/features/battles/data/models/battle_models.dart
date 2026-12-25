import '../../domain/entities/battle_entities.dart';
import '../../domain/entities/battle_ws_entities.dart';

DateTime _parseDateTime(Object? raw) {
  if (raw is String && raw.isNotEmpty) {
    return DateTime.tryParse(raw)?.toUtc() ?? DateTime.now().toUtc();
  }
  return DateTime.now().toUtc();
}

List<String> _parseStringList(Object? raw) {
  if (raw is List) {
    return raw.map((e) => e.toString()).toList();
  }
  return const [];
}

class BattlefieldSummaryModel extends BattlefieldSummaryEntity {
  const BattlefieldSummaryModel({
    required super.id,
    required super.ownerId,
    required super.ownerDisplayName,
    required super.isOwner,
    required super.title,
    required super.description,
    required super.visibility,
    required super.answerTimeSec,
    required super.pickTimeSec,
    required super.scoringMode,
    super.maxQuestions,
    required super.questionsCount,
    required super.createdAt,
    required super.updatedAt,
  });

  factory BattlefieldSummaryModel.fromJson(Map<String, dynamic> json) {
    return BattlefieldSummaryModel(
      id: (json['id'] ?? '').toString(),
      ownerId: (json['owner_id'] ?? '').toString(),
      ownerDisplayName: (json['owner_display_name'] ?? '').toString(),
      isOwner: json['is_owner'] == true,
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      visibility: (json['visibility'] ?? 'code').toString(),
      answerTimeSec: (json['answer_time_sec'] as num?)?.toInt() ?? 15,
      pickTimeSec: (json['pick_time_sec'] as num?)?.toInt() ?? 7,
      scoringMode: (json['scoring_mode'] ?? 'speed_bonus').toString(),
      maxQuestions: (json['max_questions'] as num?)?.toInt(),
      questionsCount: (json['questions_count'] as num?)?.toInt() ?? 0,
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
    );
  }
}

class BattleQuestionModel extends BattleQuestionEntity {
  const BattleQuestionModel({
    required super.id,
    required super.text,
    required super.options,
    super.correctIndex,
    super.pickerLabel,
    required super.difficulty,
    required super.orderIndex,
  });

  factory BattleQuestionModel.fromJson(Map<String, dynamic> json) {
    return BattleQuestionModel(
      id: (json['id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      options: _parseStringList(json['options']),
      correctIndex: (json['correct_index'] as num?)?.toInt(),
      pickerLabel: json['picker_label'] as String?,
      difficulty: (json['difficulty'] ?? 'medium').toString(),
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 0,
    );
  }
}

class BattlefieldDetailModel extends BattlefieldDetailEntity {
  const BattlefieldDetailModel({
    required super.id,
    required super.ownerId,
    required super.ownerDisplayName,
    required super.isOwner,
    required super.title,
    required super.description,
    required super.visibility,
    required super.answerTimeSec,
    required super.pickTimeSec,
    required super.scoringMode,
    super.maxQuestions,
    required super.questionsCount,
    required super.createdAt,
    required super.updatedAt,
    required super.questions,
  });

  factory BattlefieldDetailModel.fromJson(Map<String, dynamic> json) {
    final rawQuestions = json['questions'];
    final questions = rawQuestions is List
        ? rawQuestions
            .whereType<Map>()
            .map((e) => BattleQuestionModel.fromJson(
                  Map<String, dynamic>.from(e),
                ))
            .toList()
        : const <BattleQuestionModel>[];

    return BattlefieldDetailModel(
      id: (json['id'] ?? '').toString(),
      ownerId: (json['owner_id'] ?? '').toString(),
      ownerDisplayName: (json['owner_display_name'] ?? '').toString(),
      isOwner: json['is_owner'] == true,
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      visibility: (json['visibility'] ?? 'code').toString(),
      answerTimeSec: (json['answer_time_sec'] as num?)?.toInt() ?? 15,
      pickTimeSec: (json['pick_time_sec'] as num?)?.toInt() ?? 7,
      scoringMode: (json['scoring_mode'] ?? 'speed_bonus').toString(),
      maxQuestions: (json['max_questions'] as num?)?.toInt(),
      questionsCount:
          (json['questions_count'] as num?)?.toInt() ?? questions.length,
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
      questions: questions,
    );
  }
}

class BattleQuestionInputModel extends BattleQuestionInput {
  const BattleQuestionInputModel({
    required super.text,
    required super.options,
    required super.correctIndex,
    super.pickerLabel,
    super.difficulty,
  });

  factory BattleQuestionInputModel.fromEntity(BattleQuestionInput entity) {
    return BattleQuestionInputModel(
      text: entity.text,
      options: entity.options,
      correctIndex: entity.correctIndex,
      pickerLabel: entity.pickerLabel,
      difficulty: entity.difficulty,
    );
  }

  factory BattleQuestionInputModel.fromJson(Map<String, dynamic> json) {
    return BattleQuestionInputModel(
      text: (json['text'] ?? '').toString(),
      options: _parseStringList(json['options']),
      correctIndex: (json['correct_index'] as num?)?.toInt() ?? 0,
      pickerLabel: json['picker_label'] as String?,
      difficulty: (json['difficulty'] ?? 'medium').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final trimmedLabel = pickerLabel?.trim();
    return {
      'text': text.trim(),
      'options': options.map((o) => o.trim()).toList(),
      'correct_index': correctIndex,
      'picker_label':
          (trimmedLabel != null && trimmedLabel.isNotEmpty) ? trimmedLabel : null,
      'difficulty': difficulty,
    };
  }
}

class BattlefieldWriteInputModel {
  const BattlefieldWriteInputModel(this.input);

  final BattlefieldWriteInput input;

  /// Always includes `max_questions` (even when `null`) so `PUT` can clear it.
  Map<String, dynamic> toJson() {
    return {
      'title': input.title.trim(),
      'description': input.description.trim(),
      'visibility': input.visibility,
      'answer_time_sec': input.answerTimeSec,
      'pick_time_sec': input.pickTimeSec,
      'scoring_mode': input.scoringMode,
      'max_questions': input.maxQuestions,
      'questions': input.questions
          .map((q) => BattleQuestionInputModel.fromEntity(q).toJson())
          .toList(),
    };
  }
}

class BattleAiConfigModel extends BattleAiConfigEntity {
  const BattleAiConfigModel({
    required super.cost,
    super.minQuestions,
    super.maxQuestions,
    super.defaultQuestions,
    super.minOptions,
    super.maxOptions,
    super.defaultOptions,
    super.topicMinLength,
    super.topicMaxLength,
    super.descriptionMaxLength,
    super.cooldownSec,
    super.supportedDifficulties,
    super.supportedLanguages,
    required super.available,
  });

  factory BattleAiConfigModel.fromJson(Map<String, dynamic> json) {
    return BattleAiConfigModel(
      cost: (json['cost'] as num?)?.toInt() ?? 20,
      minQuestions: (json['min_questions'] as num?)?.toInt() ??
          BattleLimits.aiMinQuestions,
      maxQuestions: (json['max_questions'] as num?)?.toInt() ??
          BattleLimits.aiMaxQuestions,
      defaultQuestions: (json['default_questions'] as num?)?.toInt() ??
          BattleLimits.aiDefaultQuestions,
      minOptions: (json['min_options'] as num?)?.toInt() ??
          BattleLimits.minOptions,
      maxOptions: (json['max_options'] as num?)?.toInt() ??
          BattleLimits.maxOptions,
      defaultOptions: (json['default_options'] as num?)?.toInt() ??
          BattleLimits.maxOptions,
      topicMinLength: (json['topic_min_length'] as num?)?.toInt() ??
          BattleLimits.aiTopicMinChars,
      topicMaxLength: (json['topic_max_length'] as num?)?.toInt() ??
          BattleLimits.aiTopicMaxChars,
      descriptionMaxLength: (json['description_max_length'] as num?)?.toInt() ??
          BattleLimits.aiDescriptionMaxChars,
      cooldownSec: (json['cooldown_sec'] as num?)?.toInt() ?? 8,
      supportedDifficulties: json['supported_difficulties'] is List
          ? _parseStringList(json['supported_difficulties'])
          : BattleLimits.aiDifficulties,
      supportedLanguages: json['supported_languages'] is List
          ? _parseStringList(json['supported_languages'])
          : const ['ru', 'kk', 'en'],
      available: json['available'] == true,
    );
  }
}

class GenerateBattleQuestionsResultModel
    extends GenerateBattleQuestionsResultEntity {
  const GenerateBattleQuestionsResultModel({
    required super.questions,
    required super.costCharged,
    required super.balanceAfter,
  });

  factory GenerateBattleQuestionsResultModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawQuestions = json['questions'];
    final questions = rawQuestions is List
        ? rawQuestions
            .whereType<Map>()
            .map((e) => BattleQuestionInputModel.fromJson(
                  Map<String, dynamic>.from(e),
                ))
            .toList()
        : const <BattleQuestionInputModel>[];

    return GenerateBattleQuestionsResultModel(
      questions: questions,
      costCharged: (json['cost_charged'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balance_after'] as num?)?.toInt() ?? 0,
    );
  }
}

class PublicBattleRoomModel extends PublicBattleRoomEntity {
  const PublicBattleRoomModel({
    required super.roomCode,
    required super.battlefieldId,
    required super.battlefieldTitle,
    required super.battlefieldDescription,
    required super.hostDisplayName,
    required super.participantsCount,
    required super.maxPlayers,
    required super.answerTimeSec,
    required super.scoringMode,
    required super.expiresAt,
  });

  factory PublicBattleRoomModel.fromJson(Map<String, dynamic> json) {
    return PublicBattleRoomModel(
      roomCode: (json['room_code'] ?? '').toString(),
      battlefieldId: (json['battlefield_id'] ?? '').toString(),
      battlefieldTitle: (json['battlefield_title'] ?? '').toString(),
      battlefieldDescription:
          (json['battlefield_description'] ?? '').toString(),
      hostDisplayName: (json['host_display_name'] ?? '').toString(),
      participantsCount: (json['participants_count'] as num?)?.toInt() ?? 0,
      maxPlayers: (json['max_players'] as num?)?.toInt() ?? 10,
      answerTimeSec: (json['answer_time_sec'] as num?)?.toInt() ?? 15,
      scoringMode: (json['scoring_mode'] ?? 'speed_bonus').toString(),
      expiresAt: _parseDateTime(json['expires_at']),
    );
  }
}

class BattleRoomCreatedModel extends BattleRoomCreatedEntity {
  const BattleRoomCreatedModel({
    required super.id,
    required super.roomCode,
    required super.battlefieldId,
    required super.hostId,
    required super.isPublic,
    required super.status,
    required super.maxPlayers,
    required super.createdAt,
    required super.expiresAt,
  });

  factory BattleRoomCreatedModel.fromJson(Map<String, dynamic> json) {
    return BattleRoomCreatedModel(
      id: (json['id'] ?? '').toString(),
      roomCode: (json['room_code'] ?? '').toString(),
      battlefieldId: (json['battlefield_id'] ?? '').toString(),
      hostId: (json['host_id'] ?? '').toString(),
      isPublic: json['is_public'] == true,
      status: (json['status'] ?? 'lobby').toString(),
      maxPlayers: (json['max_players'] as num?)?.toInt() ?? 10,
      createdAt: _parseDateTime(json['created_at']),
      expiresAt: _parseDateTime(json['expires_at']),
    );
  }
}

class BattleRoomCheckModel extends BattleRoomCheckEntity {
  const BattleRoomCheckModel({
    required super.roomCode,
    required super.battlefieldId,
    required super.battlefieldTitle,
    required super.battlefieldDescription,
    required super.hostId,
    required super.hostDisplayName,
    required super.isPublic,
    required super.status,
    required super.participantsCount,
    required super.maxPlayers,
    required super.answerTimeSec,
    required super.pickTimeSec,
    required super.scoringMode,
    required super.expiresAt,
    required super.canJoin,
    super.errorCode,
  });

  factory BattleRoomCheckModel.fromJson(Map<String, dynamic> json) {
    return BattleRoomCheckModel(
      roomCode: (json['room_code'] ?? '').toString(),
      battlefieldId: (json['battlefield_id'] ?? '').toString(),
      battlefieldTitle: (json['battlefield_title'] ?? '').toString(),
      battlefieldDescription:
          (json['battlefield_description'] ?? '').toString(),
      hostId: (json['host_id'] ?? '').toString(),
      hostDisplayName: (json['host_display_name'] ?? '').toString(),
      isPublic: json['is_public'] == true,
      status: (json['status'] ?? 'lobby').toString(),
      participantsCount: (json['participants_count'] as num?)?.toInt() ?? 0,
      maxPlayers: (json['max_players'] as num?)?.toInt() ?? 10,
      answerTimeSec: (json['answer_time_sec'] as num?)?.toInt() ?? 15,
      pickTimeSec: (json['pick_time_sec'] as num?)?.toInt() ?? 7,
      scoringMode: (json['scoring_mode'] ?? 'speed_bonus').toString(),
      expiresAt: _parseDateTime(json['expires_at']),
      canJoin: json['can_join'] == true,
      errorCode: json['error_code'] as String?,
    );
  }
}

abstract final class BattleServerEventParser {
  static BattleServerEvent? tryParse(Map<String, dynamic> json) {
    final type = json['type']?.toString();
    switch (type) {
      case 'lobby_state':
        final rawParticipants = json['participants'];
        final participants = rawParticipants is List
            ? rawParticipants
                .whereType<Map>()
                .map((e) => _parseParticipant(Map<String, dynamic>.from(e)))
                .toList()
            : const <BattleParticipantEntity>[];
        return BattleLobbyStateEvent(
          roomCode: (json['room_code'] ?? '').toString(),
          battlefieldId: (json['battlefield_id'] ?? '').toString(),
          battlefieldTitle: (json['battlefield_title'] ?? '').toString(),
          battlefieldDescription:
              (json['battlefield_description'] ?? '').toString(),
          hostId: (json['host_id'] ?? '').toString(),
          isPublic: json['is_public'] == true,
          maxPlayers: (json['max_players'] as num?)?.toInt() ?? 10,
          answerTimeSec: (json['answer_time_sec'] as num?)?.toInt() ?? 15,
          pickTimeSec: (json['pick_time_sec'] as num?)?.toInt() ?? 7,
          scoringMode: (json['scoring_mode'] ?? 'speed_bonus').toString(),
          expiresAt: _parseDateTime(json['expires_at']),
          canStart: json['can_start'] == true,
          participants: participants,
        );

      case 'countdown':
        return BattleCountdownEvent(
          durationSec: (json['duration_sec'] as num?)?.toInt() ?? 3,
          totalRounds: (json['total_rounds'] as num?)?.toInt() ?? 0,
          totalPlayers: (json['total_players'] as num?)?.toInt() ?? 0,
          scoringMode: (json['scoring_mode'] ?? 'speed_bonus').toString(),
          answerTimeSec: (json['answer_time_sec'] as num?)?.toInt() ?? 15,
          pickTimeSec: (json['pick_time_sec'] as num?)?.toInt() ?? 7,
        );

      case 'round_question':
        final qMap = json['question'] is Map
            ? Map<String, dynamic>.from(json['question'] as Map)
            : const <String, dynamic>{};
        return BattleRoundQuestionEvent(
          roundNumber: (json['round_number'] as num?)?.toInt() ?? 1,
          totalRounds: (json['total_rounds'] as num?)?.toInt() ?? 1,
          totalPlayers: (json['total_players'] as num?)?.toInt() ?? 0,
          durationSec: (json['duration_sec'] as num?)?.toInt() ?? 15,
          pickedByPlayerId: json['picked_by_player_id'] as String?,
          wasAutoPicked: json['was_auto_picked'] == true,
          question: BattleRoundQuestionEntity(
            questionId: (qMap['question_id'] ?? '').toString(),
            text: (qMap['text'] ?? '').toString(),
            options: _parseStringList(qMap['options']),
            difficulty: (qMap['difficulty'] ?? 'medium').toString(),
          ),
        );

      case 'player_answered':
        return BattlePlayerAnsweredEvent(
          roundNumber: (json['round_number'] as num?)?.toInt() ?? 1,
          playerId: (json['player_id'] ?? '').toString(),
          answeredCount: (json['answered_count'] as num?)?.toInt() ?? 0,
          totalPlayers: (json['total_players'] as num?)?.toInt() ?? 0,
        );

      case 'round_result':
        final rawResults = json['player_results'];
        final playerResults = rawResults is List
            ? rawResults
                .whereType<Map>()
                .map((e) => _parsePlayerResult(Map<String, dynamic>.from(e)))
                .toList()
            : const <BattlePlayerResultEntity>[];
        return BattleRoundResultEvent(
          roundNumber: (json['round_number'] as num?)?.toInt() ?? 1,
          totalRounds: (json['total_rounds'] as num?)?.toInt() ?? 1,
          durationSec: (json['duration_sec'] as num?)?.toInt() ?? 3,
          questionId: (json['question_id'] ?? '').toString(),
          correctIndex: (json['correct_index'] as num?)?.toInt() ?? 0,
          scoringMode: (json['scoring_mode'] ?? 'speed_bonus').toString(),
          roundWinnerId: json['round_winner_id'] as String?,
          nextPickerId: json['next_picker_id'] as String?,
          playerResults: playerResults,
          leaderboard: _parseLeaderboard(json['leaderboard']),
        );

      case 'picking_next':
        final rawCards = json['cards'];
        final cards = rawCards is List
            ? rawCards
                .whereType<Map>()
                .map((e) => _parseClosedCard(Map<String, dynamic>.from(e)))
                .toList()
            : const <BattleClosedCardEntity>[];
        return BattlePickingNextEvent(
          nextRoundNumber: (json['next_round_number'] as num?)?.toInt() ?? 1,
          totalRounds: (json['total_rounds'] as num?)?.toInt() ?? 1,
          pickerId: (json['picker_id'] ?? '').toString(),
          pickerDisplayName: (json['picker_display_name'] ?? '').toString(),
          durationSec: (json['duration_sec'] as num?)?.toInt() ?? 7,
          isPicker: json['is_picker'] == true,
          cards: cards,
        );

      case 'match_finished':
        return BattleMatchFinishedEvent(
          totalRounds: (json['total_rounds'] as num?)?.toInt() ?? 0,
          scoringMode: (json['scoring_mode'] ?? 'speed_bonus').toString(),
          winnerIds: _parseStringList(json['winner_ids']),
          leaderboard: _parseLeaderboard(json['leaderboard']),
          canRematch: json['can_rematch'] == true,
          expiresAt: _parseDateTime(json['expires_at']),
        );

      case 'finished_state':
        final rawParticipants = json['participants'];
        final participants = rawParticipants is List
            ? rawParticipants
                .whereType<Map>()
                .map((e) => _parseParticipant(Map<String, dynamic>.from(e)))
                .toList()
            : const <BattleParticipantEntity>[];
        return BattleFinishedStateEvent(
          roomCode: (json['room_code'] ?? '').toString(),
          hostId: (json['host_id'] ?? '').toString(),
          canRematch: json['can_rematch'] == true,
          expiresAt: _parseDateTime(json['expires_at']),
          leftPlayerId: json['left_player_id'] as String?,
          leftDisplayName: json['left_display_name'] as String?,
          participants: participants,
        );

      case 'match_cancelled':
        return BattleMatchCancelledEvent(
          reason: (json['reason'] ?? 'match_cancelled_player_left').toString(),
          leftPlayerId: json['left_player_id'] as String?,
          leftDisplayName: json['left_display_name'] as String?,
        );

      case 'error':
        return BattleServerErrorEvent(
          code: (json['code'] ?? 'error_generic').toString(),
        );

      default:
        return null;
    }
  }

  static BattleParticipantEntity _parseParticipant(Map<String, dynamic> json) {
    return BattleParticipantEntity(
      playerId: (json['player_id'] ?? '').toString(),
      displayName: (json['display_name'] ?? '').toString(),
      joinedAt: _parseDateTime(json['joined_at']),
      isHost: json['is_host'] == true,
    );
  }

  static BattlePlayerResultEntity _parsePlayerResult(
    Map<String, dynamic> json,
  ) {
    return BattlePlayerResultEntity(
      playerId: (json['player_id'] ?? '').toString(),
      displayName: (json['display_name'] ?? '').toString(),
      answerIndex: (json['answer_index'] as num?)?.toInt(),
      isCorrect: json['is_correct'] == true,
      elapsedMs: (json['elapsed_ms'] as num?)?.toInt(),
      pointsEarned: (json['points_earned'] as num?)?.toInt() ?? 0,
      totalScore: (json['total_score'] as num?)?.toInt() ?? 0,
    );
  }

  static List<BattleLeaderboardRowEntity> _parseLeaderboard(Object? raw) {
    if (raw is! List) return const [];
    return raw.whereType<Map>().map((e) {
      final json = Map<String, dynamic>.from(e);
      return BattleLeaderboardRowEntity(
        rank: (json['rank'] as num?)?.toInt() ?? 1,
        playerId: (json['player_id'] ?? '').toString(),
        displayName: (json['display_name'] ?? '').toString(),
        score: (json['score'] as num?)?.toInt() ?? 0,
        correctCount: (json['correct_count'] as num?)?.toInt() ?? 0,
        totalTimeMs: (json['total_time_ms'] as num?)?.toInt() ?? 0,
        isHost: json['is_host'] == true,
      );
    }).toList();
  }

  static BattleClosedCardEntity _parseClosedCard(Map<String, dynamic> json) {
    return BattleClosedCardEntity(
      questionId: (json['question_id'] ?? '').toString(),
      difficulty: (json['difficulty'] ?? 'medium').toString(),
      pickerLabel: json['picker_label'] as String?,
      cardNumber: (json['card_number'] as num?)?.toInt() ?? 1,
    );
  }
}
