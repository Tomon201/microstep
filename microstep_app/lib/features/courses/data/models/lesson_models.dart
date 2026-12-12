import '../../domain/entities/lesson_entities.dart';

class QuizQuestionModel extends QuizQuestionEntity {
  const QuizQuestionModel({
    required super.question,
    super.questionType,
    super.options,
    super.correctOptionIndex,
    super.correctOptionIndices,
    super.correctText,
    super.explanation,
  });

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) {
    return QuizQuestionModel(
      question: (json['question'] as String?) ?? '',
      questionType: QuizQuestionType.fromApi(json['question_type'] as String?),
      options: (json['options'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      correctOptionIndex: (json['correct_option_index'] as num?)?.toInt(),
      correctOptionIndices:
          (json['correct_option_indices'] as List<dynamic>? ?? const [])
              .whereType<num>()
              .map((e) => e.toInt())
              .toList(),
      correctText: json['correct_text'] as String?,
      explanation: (json['explanation'] as String?) ?? '',
    );
  }

  static Map<String, dynamic> entityToJson(QuizQuestionEntity entity) {
    return {
      'question': entity.question,
      'question_type': entity.questionType.apiValue,
      'options': entity.options,
      'correct_option_index': entity.correctOptionIndex,
      'correct_option_indices': entity.correctOptionIndices,
      'correct_text': entity.correctText,
      'explanation': entity.explanation,
    };
  }
}

class LessonKeyTermModel extends LessonKeyTermEntity {
  const LessonKeyTermModel({
    required super.term,
    required super.definition,
  });

  factory LessonKeyTermModel.fromJson(Map<String, dynamic> json) {
    return LessonKeyTermModel(
      term: (json['term'] as String?) ?? '',
      definition: (json['definition'] as String?) ?? '',
    );
  }

  static Map<String, dynamic> entityToJson(LessonKeyTermEntity entity) => {
        'term': entity.term,
        'definition': entity.definition,
      };
}

class LessonSummaryModel extends LessonSummaryEntity {
  const LessonSummaryModel({
    required super.id,
    super.moduleId,
    required super.orderIndex,
    required super.title,
    super.lessonType,
    required super.estimatedMinutes,
    required super.rewardCoins,
    required super.quizzesCount,
    super.keyTermsCount,
    super.isCompleted,
  });

  factory LessonSummaryModel.fromJson(Map<String, dynamic> json) {
    return LessonSummaryModel(
      id: json['id'] as String,
      moduleId: json['module_id'] as String?,
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 1,
      title: (json['title'] as String?) ?? '',
      lessonType: (json['lesson_type'] as String?) ?? 'theory',
      estimatedMinutes: (json['estimated_minutes'] as num?)?.toInt() ?? 5,
      rewardCoins: (json['reward_coins'] as num?)?.toInt() ?? 10,
      quizzesCount: (json['quizzes_count'] as num?)?.toInt() ?? 0,
      keyTermsCount: (json['key_terms_count'] as num?)?.toInt() ?? 0,
      isCompleted: (json['is_completed'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'module_id': moduleId,
        'order_index': orderIndex,
        'title': title,
        'lesson_type': lessonType,
        'estimated_minutes': estimatedMinutes,
        'reward_coins': rewardCoins,
        'quizzes_count': quizzesCount,
        'key_terms_count': keyTermsCount,
        'is_completed': isCompleted,
      };
}

class LessonModel extends LessonEntity {
  const LessonModel({
    required super.id,
    required super.courseId,
    super.moduleId,
    required super.orderIndex,
    required super.title,
    super.lessonType,
    required super.estimatedMinutes,
    required super.theoryMarkdown,
    super.imageUrls,
    super.quizzes,
    super.keyTerms,
    super.rewardCoins,
    super.isCompleted,
    required super.createdAt,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    return LessonModel(
      id: json['id'] as String,
      courseId: json['course_id'] as String,
      moduleId: json['module_id'] as String?,
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 1,
      title: (json['title'] as String?) ?? '',
      lessonType: (json['lesson_type'] as String?) ?? 'theory',
      estimatedMinutes: (json['estimated_minutes'] as num?)?.toInt() ?? 5,
      theoryMarkdown: (json['theory_markdown'] as String?) ?? '',
      imageUrls: (json['image_urls'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      quizzes: (json['quizzes'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((q) => QuizQuestionModel.fromJson(Map<String, dynamic>.from(q)))
          .toList(),
      keyTerms: (json['key_terms'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((t) => LessonKeyTermModel.fromJson(Map<String, dynamic>.from(t)))
          .toList(),
      rewardCoins: (json['reward_coins'] as num?)?.toInt() ?? 10,
      isCompleted: (json['is_completed'] as bool?) ?? false,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'course_id': courseId,
        'module_id': moduleId,
        'order_index': orderIndex,
        'title': title,
        'lesson_type': lessonType,
        'estimated_minutes': estimatedMinutes,
        'theory_markdown': theoryMarkdown,
        'image_urls': imageUrls,
        'quizzes': quizzes.map(QuizQuestionModel.entityToJson).toList(),
        'key_terms': keyTerms.map(LessonKeyTermModel.entityToJson).toList(),
        'reward_coins': rewardCoins,
        'is_completed': isCompleted,
        'created_at': createdAt.toIso8601String(),
      };

  static Map<String, dynamic> draftToJson(LessonDraftInput draft) {
    return {
      'title': draft.title.trim(),
      if (draft.orderIndex != null) 'order_index': draft.orderIndex,
      'estimated_minutes': draft.estimatedMinutes,
      'theory_markdown': draft.theoryMarkdown,
      'image_urls': draft.imageUrls,
      'quizzes': draft.quizzes.map(QuizQuestionModel.entityToJson).toList(),
      'key_terms': draft.keyTerms.map(LessonKeyTermModel.entityToJson).toList(),
      'reward_coins': draft.rewardCoins,
    };
  }
}

class LessonMistakeInputModel {
  const LessonMistakeInputModel._();

  static Map<String, dynamic> toJson(LessonMistakeInputEntity entity) => {
        'prompt': entity.prompt,
        'correct_answer': entity.correctAnswer,
        'user_answer': entity.userAnswer,
        'options': entity.options,
        'explanation': entity.explanation,
      };
}

class LessonCompletionResultModel extends LessonCompletionResultEntity {
  const LessonCompletionResultModel({
    required super.lessonId,
    required super.courseId,
    required super.firstTimeCompleted,
    required super.xpAwarded,
    required super.newXpTotal,
    required super.level,
    required super.leveledUp,
    required super.rankCode,
    required super.rankTitle,
    required super.coinsAwarded,
    required super.streakBonusAwarded,
    required super.newCoinsBalance,
    required super.currentStreak,
    required super.courseProgressPercent,
    required super.courseCompleted,
    super.mistakesRecorded,
    super.availableKeyTermsCount,
    super.queuedOffline,
  });

  factory LessonCompletionResultModel.fromJson(Map<String, dynamic> json) {
    return LessonCompletionResultModel(
      lessonId: json['lesson_id'] as String,
      courseId: json['course_id'] as String,
      firstTimeCompleted: (json['first_time_completed'] as bool?) ?? false,
      xpAwarded: (json['xp_awarded'] as num?)?.toInt() ?? 0,
      newXpTotal: (json['new_xp_total'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      leveledUp: (json['leveled_up'] as bool?) ?? false,
      rankCode: (json['rank_code'] as String?) ?? 'novice',
      rankTitle: (json['rank_title'] as String?) ?? 'Новичок',
      coinsAwarded: (json['coins_awarded'] as num?)?.toInt() ?? 0,
      streakBonusAwarded: (json['streak_bonus_awarded'] as num?)?.toInt() ?? 0,
      newCoinsBalance: (json['new_coins_balance'] as num?)?.toInt() ?? 0,
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      courseProgressPercent:
          (json['course_progress_percent'] as num?)?.toDouble() ?? 0.0,
      courseCompleted: (json['course_completed'] as bool?) ?? false,
      mistakesRecorded: (json['mistakes_recorded'] as num?)?.toInt() ?? 0,
      availableKeyTermsCount:
          (json['available_key_terms_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class ExportedTermsModuleModel extends ExportedTermsModuleEntity {
  const ExportedTermsModuleModel({
    required super.id,
    required super.title,
    super.folderId,
    required super.termsCount,
    required super.isPublic,
  });

  factory ExportedTermsModuleModel.fromJson(Map<String, dynamic> json) {
    return ExportedTermsModuleModel(
      id: json['id'] as String,
      title: (json['title'] as String?) ?? '',
      folderId: json['folder_id'] as String?,
      termsCount: (json['terms_count'] as num?)?.toInt() ?? 0,
      isPublic: (json['is_public'] as bool?) ?? false,
    );
  }
}
