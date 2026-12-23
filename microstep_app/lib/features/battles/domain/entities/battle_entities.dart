import 'package:equatable/equatable.dart';

/// Shared validation & AI limits mirroring `microstep_fastapi/app/schemas/battles.py`.
abstract final class BattleLimits {
  static const int minBattlefieldQuestions = 3;
  static const int maxBattlefieldQuestions = 100;
  static const int titleMaxChars = 150;
  static const int descriptionMaxChars = 1000;

  static const int questionMaxChars = 350;
  static const int questionMaxWords = 50;
  static const int minOptions = 2;
  static const int maxOptions = 4;
  static const int optionMaxChars = 400;
  static const int optionMaxWords = 50;
  static const int pickerLabelMaxChars = 25;
  static const int pickerLabelMaxWords = 3;

  static const List<int> answerTimeOptions = [5, 10, 15, 30];
  static const List<int> pickTimeOptions = [5, 7, 10];
  static const List<String> scoringModes = ['speed_bonus', 'fixed'];
  static const List<String> visibilityOptions = ['code', 'public'];
  static const List<String> questionDifficulties = ['easy', 'medium', 'hard'];
  static const List<String> aiDifficulties = [
    'mixed',
    'easy',
    'medium',
    'hard',
  ];

  static const int aiMinQuestions = 3;
  static const int aiMaxQuestions = 10;
  static const int aiDefaultQuestions = 5;
  static const int aiTopicMinChars = 3;
  static const int aiTopicMaxChars = 150;
  static const int aiDescriptionMaxChars = 250;

  static int countWords(String value) {
    final cleaned = value.trim();
    if (cleaned.isEmpty) return 0;
    return cleaned.split(RegExp(r'\s+')).length;
  }
}

class BattlefieldSummaryEntity extends Equatable {
  const BattlefieldSummaryEntity({
    required this.id,
    required this.ownerId,
    required this.ownerDisplayName,
    required this.isOwner,
    required this.title,
    required this.description,
    required this.visibility,
    required this.answerTimeSec,
    required this.pickTimeSec,
    required this.scoringMode,
    this.maxQuestions,
    required this.questionsCount,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String ownerDisplayName;
  final bool isOwner;
  final String title;
  final String description;
  final String visibility;
  final int answerTimeSec;
  final int pickTimeSec;
  final String scoringMode;
  final int? maxQuestions;
  final int questionsCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        id,
        ownerId,
        ownerDisplayName,
        isOwner,
        title,
        description,
        visibility,
        answerTimeSec,
        pickTimeSec,
        scoringMode,
        maxQuestions,
        questionsCount,
        createdAt,
        updatedAt,
      ];
}

class BattleQuestionEntity extends Equatable {
  const BattleQuestionEntity({
    required this.id,
    required this.text,
    required this.options,
    this.correctIndex,
    this.pickerLabel,
    required this.difficulty,
    required this.orderIndex,
  });

  final String id;
  final String text;
  final List<String> options;
  final int? correctIndex;
  final String? pickerLabel;
  final String difficulty;
  final int orderIndex;

  @override
  List<Object?> get props => [
        id,
        text,
        options,
        correctIndex,
        pickerLabel,
        difficulty,
        orderIndex,
      ];
}

class BattlefieldDetailEntity extends BattlefieldSummaryEntity {
  const BattlefieldDetailEntity({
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
    required this.questions,
  });

  final List<BattleQuestionEntity> questions;

  @override
  List<Object?> get props => [...super.props, questions];
}

class BattleQuestionInput extends Equatable {
  const BattleQuestionInput({
    required this.text,
    required this.options,
    required this.correctIndex,
    this.pickerLabel,
    this.difficulty = 'medium',
  });

  final String text;
  final List<String> options;
  final int correctIndex;
  final String? pickerLabel;
  final String difficulty;

  @override
  List<Object?> get props => [
        text,
        options,
        correctIndex,
        pickerLabel,
        difficulty,
      ];
}

class BattlefieldWriteInput extends Equatable {
  const BattlefieldWriteInput({
    required this.title,
    this.description = '',
    this.visibility = 'code',
    this.answerTimeSec = 15,
    this.pickTimeSec = 7,
    this.scoringMode = 'speed_bonus',
    this.maxQuestions,
    required this.questions,
  });

  final String title;
  final String description;
  final String visibility;
  final int answerTimeSec;
  final int pickTimeSec;
  final String scoringMode;
  final int? maxQuestions;
  final List<BattleQuestionInput> questions;

  @override
  List<Object?> get props => [
        title,
        description,
        visibility,
        answerTimeSec,
        pickTimeSec,
        scoringMode,
        maxQuestions,
        questions,
      ];
}

class BattleAiConfigEntity extends Equatable {
  const BattleAiConfigEntity({
    required this.cost,
    this.minQuestions = BattleLimits.aiMinQuestions,
    this.maxQuestions = BattleLimits.aiMaxQuestions,
    this.defaultQuestions = BattleLimits.aiDefaultQuestions,
    this.minOptions = BattleLimits.minOptions,
    this.maxOptions = BattleLimits.maxOptions,
    this.defaultOptions = BattleLimits.maxOptions,
    this.topicMinLength = BattleLimits.aiTopicMinChars,
    this.topicMaxLength = BattleLimits.aiTopicMaxChars,
    this.descriptionMaxLength = BattleLimits.aiDescriptionMaxChars,
    this.cooldownSec = 8,
    this.supportedDifficulties = BattleLimits.aiDifficulties,
    this.supportedLanguages = const ['ru', 'kk', 'en'],
    required this.available,
  });

  final int cost;
  final int minQuestions;
  final int maxQuestions;
  final int defaultQuestions;
  final int minOptions;
  final int maxOptions;
  final int defaultOptions;
  final int topicMinLength;
  final int topicMaxLength;
  final int descriptionMaxLength;
  final int cooldownSec;
  final List<String> supportedDifficulties;
  final List<String> supportedLanguages;
  final bool available;

  @override
  List<Object?> get props => [
        cost,
        minQuestions,
        maxQuestions,
        defaultQuestions,
        minOptions,
        maxOptions,
        defaultOptions,
        topicMinLength,
        topicMaxLength,
        descriptionMaxLength,
        cooldownSec,
        supportedDifficulties,
        supportedLanguages,
        available,
      ];
}

class GenerateBattleQuestionsInput extends Equatable {
  const GenerateBattleQuestionsInput({
    required this.topic,
    this.description,
    this.questionCount = BattleLimits.aiDefaultQuestions,
    this.optionsCount = BattleLimits.maxOptions,
    this.difficulty = 'mixed',
    this.language = 'ru',
  });

  final String topic;
  final String? description;
  final int questionCount;
  final int optionsCount;
  final String difficulty;
  final String language;

  @override
  List<Object?> get props => [
        topic,
        description,
        questionCount,
        optionsCount,
        difficulty,
        language,
      ];
}

class GenerateBattleQuestionsResultEntity extends Equatable {
  const GenerateBattleQuestionsResultEntity({
    required this.questions,
    required this.costCharged,
    required this.balanceAfter,
  });

  final List<BattleQuestionInput> questions;
  final int costCharged;
  final int balanceAfter;

  @override
  List<Object?> get props => [questions, costCharged, balanceAfter];
}

class PublicBattleRoomEntity extends Equatable {
  const PublicBattleRoomEntity({
    required this.roomCode,
    required this.battlefieldId,
    required this.battlefieldTitle,
    required this.battlefieldDescription,
    required this.hostDisplayName,
    required this.participantsCount,
    required this.maxPlayers,
    required this.answerTimeSec,
    required this.scoringMode,
    required this.expiresAt,
  });

  final String roomCode;
  final String battlefieldId;
  final String battlefieldTitle;
  final String battlefieldDescription;
  final String hostDisplayName;
  final int participantsCount;
  final int maxPlayers;
  final int answerTimeSec;
  final String scoringMode;
  final DateTime expiresAt;

  @override
  List<Object?> get props => [
        roomCode,
        battlefieldId,
        battlefieldTitle,
        battlefieldDescription,
        hostDisplayName,
        participantsCount,
        maxPlayers,
        answerTimeSec,
        scoringMode,
        expiresAt,
      ];
}

class BattleRoomCreatedEntity extends Equatable {
  const BattleRoomCreatedEntity({
    required this.id,
    required this.roomCode,
    required this.battlefieldId,
    required this.hostId,
    required this.isPublic,
    required this.status,
    required this.maxPlayers,
    required this.createdAt,
    required this.expiresAt,
  });

  final String id;
  final String roomCode;
  final String battlefieldId;
  final String hostId;
  final bool isPublic;
  final String status;
  final int maxPlayers;
  final DateTime createdAt;
  final DateTime expiresAt;

  @override
  List<Object?> get props => [
        id,
        roomCode,
        battlefieldId,
        hostId,
        isPublic,
        status,
        maxPlayers,
        createdAt,
        expiresAt,
      ];
}

class BattleRoomCheckEntity extends Equatable {
  const BattleRoomCheckEntity({
    required this.roomCode,
    required this.battlefieldId,
    required this.battlefieldTitle,
    required this.battlefieldDescription,
    required this.hostId,
    required this.hostDisplayName,
    required this.isPublic,
    required this.status,
    required this.participantsCount,
    required this.maxPlayers,
    required this.answerTimeSec,
    required this.pickTimeSec,
    required this.scoringMode,
    required this.expiresAt,
    required this.canJoin,
    this.errorCode,
  });

  final String roomCode;
  final String battlefieldId;
  final String battlefieldTitle;
  final String battlefieldDescription;
  final String hostId;
  final String hostDisplayName;
  final bool isPublic;
  final String status;
  final int participantsCount;
  final int maxPlayers;
  final int answerTimeSec;
  final int pickTimeSec;
  final String scoringMode;
  final DateTime expiresAt;
  final bool canJoin;
  final String? errorCode;

  @override
  List<Object?> get props => [
        roomCode,
        battlefieldId,
        battlefieldTitle,
        battlefieldDescription,
        hostId,
        hostDisplayName,
        isPublic,
        status,
        participantsCount,
        maxPlayers,
        answerTimeSec,
        pickTimeSec,
        scoringMode,
        expiresAt,
        canJoin,
        errorCode,
      ];
}
