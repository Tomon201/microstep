import '../../domain/entities/lesson_entities.dart';

class MatchingPairModel extends MatchingPairEntity {
  const MatchingPairModel({
    required super.left,
    required super.right,
  });

  factory MatchingPairModel.fromJson(Map<String, dynamic> json) {
    return MatchingPairModel(
      left: (json['left'] as String?) ?? '',
      right: (json['right'] as String?) ?? '',
    );
  }

  static Map<String, dynamic> entityToJson(MatchingPairEntity entity) => {
        'left': entity.left,
        'right': entity.right,
      };
}

class LessonExampleModel extends LessonExampleEntity {
  const LessonExampleModel({
    super.title,
    super.code,
    super.language,
    super.explanation,
  });

  factory LessonExampleModel.fromJson(Map<String, dynamic> json) {
    return LessonExampleModel(
      title: (json['title'] as String?) ?? '',
      code: (json['code'] as String?) ?? '',
      language: (json['language'] as String?) ?? '',
      explanation: (json['explanation'] as String?) ?? '',
    );
  }

  static Map<String, dynamic> entityToJson(LessonExampleEntity entity) => {
        'title': entity.title,
        'code': entity.code,
        'language': entity.language,
        'explanation': entity.explanation,
      };
}

class QuizQuestionModel extends QuizQuestionEntity {
  const QuizQuestionModel({
    required super.question,
    super.questionType,
    super.codeSnippet,
    super.imageUrl,
    super.options,
    super.correctOptionIndex,
    super.correctOptionIndices,
    super.correctText,
    super.pairs,
    super.referenceAnswer,
    super.explanation,
  });

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) {
    return QuizQuestionModel(
      question: (json['question'] as String?) ?? '',
      questionType: QuizQuestionType.fromApi(json['question_type'] as String?),
      codeSnippet: json['code_snippet'] as String?,
      imageUrl: json['image_url'] as String?,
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
      pairs: (json['pairs'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((p) => MatchingPairModel.fromJson(Map<String, dynamic>.from(p)))
          .toList(),
      referenceAnswer: json['reference_answer'] as String?,
      explanation: (json['explanation'] as String?) ?? '',
    );
  }

  static Map<String, dynamic> entityToJson(QuizQuestionEntity entity) {
    return {
      'question': entity.question,
      'question_type': entity.questionType.apiValue,
      if (entity.codeSnippet != null) 'code_snippet': entity.codeSnippet,
      if (entity.imageUrl != null) 'image_url': entity.imageUrl,
      'options': entity.options,
      'correct_option_index': entity.correctOptionIndex,
      'correct_option_indices': entity.correctOptionIndices,
      'correct_text': entity.correctText,
      if (entity.pairs.isNotEmpty)
        'pairs': entity.pairs.map(MatchingPairModel.entityToJson).toList(),
      if (entity.referenceAnswer != null)
        'reference_answer': entity.referenceAnswer,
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
    super.hasVideo,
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
      hasVideo: (json['has_video'] as bool?) ?? false,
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
        'has_video': hasVideo,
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
    super.videoUrl,
    super.imageUrls,
    super.examples,
    super.quizzes,
    super.keyTerms,
    super.rewardCoins,
    super.isCompleted,
    required super.createdAt,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) {
    final rawVideoUrl = (json['video_url'] as String?)?.trim();
    return LessonModel(
      id: json['id'] as String,
      courseId: json['course_id'] as String,
      moduleId: json['module_id'] as String?,
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 1,
      title: (json['title'] as String?) ?? '',
      lessonType: (json['lesson_type'] as String?) ?? 'theory',
      estimatedMinutes: (json['estimated_minutes'] as num?)?.toInt() ?? 5,
      theoryMarkdown: (json['theory_markdown'] as String?) ?? '',
      videoUrl: (rawVideoUrl != null && rawVideoUrl.isNotEmpty)
          ? rawVideoUrl
          : null,
      imageUrls: (json['image_urls'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      examples: (json['examples'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((ex) => LessonExampleModel.fromJson(Map<String, dynamic>.from(ex)))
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
        'video_url': videoUrl,
        'image_urls': imageUrls,
        'examples': examples.map(LessonExampleModel.entityToJson).toList(),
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
      'lesson_type': draft.lessonType,
      'estimated_minutes': draft.estimatedMinutes,
      'theory_markdown': draft.theoryMarkdown,
      'video_url': draft.videoUrl?.trim() ?? '',
      'image_urls': draft.imageUrls,
      'examples': draft.examples.map(LessonExampleModel.entityToJson).toList(),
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
    super.accuracyPercent,
    super.streakUpdatedToday,
    super.unlockedAchievementTitles,
    super.mistakesRecorded,
    super.availableKeyTermsCount,
    super.queuedOffline,
  });

  factory LessonCompletionResultModel.fromJson(Map<String, dynamic> json) {
    final achievementTitles =
        (json['unlocked_achievements'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map((a) => (a['title'] as String?)?.trim() ?? '')
            .where((t) => t.isNotEmpty)
            .toList();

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
      accuracyPercent:
          (json['accuracy_percent'] as num?)?.toDouble() ?? 100.0,
      streakUpdatedToday: (json['streak_updated_today'] as bool?) ?? false,
      unlockedAchievementTitles: achievementTitles,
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
