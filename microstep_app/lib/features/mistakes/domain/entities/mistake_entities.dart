import 'package:equatable/equatable.dart';

enum MistakeSourceType {
  lessonQuiz('lesson_quiz'),
  flashcard('flashcard');

  const MistakeSourceType(this.apiValue);
  final String apiValue;

  static MistakeSourceType fromApi(String? raw) {
    return MistakeSourceType.values.firstWhere(
      (e) => e.apiValue == raw,
      orElse: () => MistakeSourceType.lessonQuiz,
    );
  }
}

class MistakeItemEntity extends Equatable {
  const MistakeItemEntity({
    required this.id,
    required this.sourceType,
    this.courseId,
    this.lessonId,
    this.moduleId,
    this.termId,
    required this.prompt,
    required this.correctAnswer,
    this.userAnswer = '',
    this.options = const [],
    this.explanation = '',
    this.wrongCount = 1,
    required this.createdAt,
  });

  final String id;
  final MistakeSourceType sourceType;
  final String? courseId;
  final String? lessonId;
  final String? moduleId;
  final String? termId;
  final String prompt;
  final String correctAnswer;
  final String userAnswer;
  final List<String> options;
  final String explanation;
  final int wrongCount;
  final DateTime createdAt;

  bool get hasMultipleChoiceOptions => options.length >= 2;

  bool checkAnswer(String submittedAnswer) =>
      submittedAnswer.trim().toLowerCase() ==
      correctAnswer.trim().toLowerCase();

  @override
  List<Object?> get props => [
        id,
        sourceType,
        courseId,
        lessonId,
        moduleId,
        termId,
        prompt,
        correctAnswer,
        userAnswer,
        options,
        explanation,
        wrongCount,
        createdAt,
      ];
}

class MistakesWorkoutQueueEntity extends Equatable {
  const MistakesWorkoutQueueEntity({
    required this.totalUnresolved,
    this.estimatedMinutes = 2,
    this.items = const [],
    this.isFromOfflineCache = false,
  });

  final int totalUnresolved;
  final int estimatedMinutes;
  final List<MistakeItemEntity> items;
  final bool isFromOfflineCache;

  @override
  List<Object?> get props => [
        totalUnresolved,
        estimatedMinutes,
        items,
        isFromOfflineCache,
      ];
}

class MistakesSessionCompleteResultEntity extends Equatable {
  const MistakesSessionCompleteResultEntity({
    required this.resolvedCount,
    required this.remainingUnresolved,
    required this.xpAwarded,
    required this.newXpTotal,
    required this.level,
    required this.leveledUp,
    required this.rankCode,
    required this.rankTitle,
    required this.streakBonusAwarded,
    required this.currentStreak,
    required this.coinsBalance,
    this.queuedOffline = false,
  });

  final int resolvedCount;
  final int remainingUnresolved;
  final int xpAwarded;
  final int newXpTotal;
  final int level;
  final bool leveledUp;
  final String rankCode;
  final String rankTitle;
  final int streakBonusAwarded;
  final int currentStreak;
  final int coinsBalance;
  final bool queuedOffline;

  @override
  List<Object?> get props => [
        resolvedCount,
        remainingUnresolved,
        xpAwarded,
        newXpTotal,
        level,
        leveledUp,
        rankCode,
        rankTitle,
        streakBonusAwarded,
        currentStreak,
        coinsBalance,
        queuedOffline,
      ];
}
