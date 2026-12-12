import '../../domain/entities/mistake_entities.dart';

class MistakeItemModel extends MistakeItemEntity {
  const MistakeItemModel({
    required super.id,
    required super.sourceType,
    super.courseId,
    super.lessonId,
    super.moduleId,
    super.termId,
    required super.prompt,
    required super.correctAnswer,
    super.userAnswer,
    super.options,
    super.explanation,
    super.wrongCount,
    required super.createdAt,
  });

  factory MistakeItemModel.fromJson(Map<String, dynamic> json) {
    return MistakeItemModel(
      id: json['id'] as String,
      sourceType: MistakeSourceType.fromApi(json['source_type'] as String?),
      courseId: json['course_id'] as String?,
      lessonId: json['lesson_id'] as String?,
      moduleId: json['module_id'] as String?,
      termId: json['term_id'] as String?,
      prompt: (json['prompt'] as String?) ?? '',
      correctAnswer: (json['correct_answer'] as String?) ?? '',
      userAnswer: (json['user_answer'] as String?) ?? '',
      options: (json['options'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      explanation: (json['explanation'] as String?) ?? '',
      wrongCount: (json['wrong_count'] as num?)?.toInt() ?? 1,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  static Map<String, dynamic> entityToJson(MistakeItemEntity entity) => {
        'id': entity.id,
        'source_type': entity.sourceType.apiValue,
        'course_id': entity.courseId,
        'lesson_id': entity.lessonId,
        'module_id': entity.moduleId,
        'term_id': entity.termId,
        'prompt': entity.prompt,
        'correct_answer': entity.correctAnswer,
        'user_answer': entity.userAnswer,
        'options': entity.options,
        'explanation': entity.explanation,
        'wrong_count': entity.wrongCount,
        'created_at': entity.createdAt.toIso8601String(),
      };
}

class MistakesWorkoutQueueModel extends MistakesWorkoutQueueEntity {
  const MistakesWorkoutQueueModel({
    required super.totalUnresolved,
    super.estimatedMinutes,
    super.items,
    super.isFromOfflineCache,
  });

  factory MistakesWorkoutQueueModel.fromJson(
    Map<String, dynamic> json, {
    bool isFromOfflineCache = false,
  }) {
    final items = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((m) => MistakeItemModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();
    return MistakesWorkoutQueueModel(
      totalUnresolved:
          (json['total_unresolved'] as num?)?.toInt() ?? items.length,
      estimatedMinutes: (json['estimated_minutes'] as num?)?.toInt() ?? 2,
      items: items,
      isFromOfflineCache: isFromOfflineCache,
    );
  }
}

class MistakesSessionCompleteResultModel
    extends MistakesSessionCompleteResultEntity {
  const MistakesSessionCompleteResultModel({
    required super.resolvedCount,
    required super.remainingUnresolved,
    required super.xpAwarded,
    required super.newXpTotal,
    required super.level,
    required super.leveledUp,
    required super.rankCode,
    required super.rankTitle,
    required super.streakBonusAwarded,
    required super.currentStreak,
    required super.coinsBalance,
    super.queuedOffline,
  });

  factory MistakesSessionCompleteResultModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return MistakesSessionCompleteResultModel(
      resolvedCount: (json['resolved_count'] as num?)?.toInt() ?? 0,
      remainingUnresolved:
          (json['remaining_unresolved'] as num?)?.toInt() ?? 0,
      xpAwarded: (json['xp_awarded'] as num?)?.toInt() ?? 0,
      newXpTotal: (json['new_xp_total'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      leveledUp: (json['leveled_up'] as bool?) ?? false,
      rankCode: (json['rank_code'] as String?) ?? 'novice',
      rankTitle: (json['rank_title'] as String?) ?? 'Новичок',
      streakBonusAwarded: (json['streak_bonus_awarded'] as num?)?.toInt() ?? 0,
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      coinsBalance: (json['coins_balance'] as num?)?.toInt() ?? 0,
    );
  }
}
