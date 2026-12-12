import '../../../courses/data/models/lesson_models.dart';
import '../../../courses/domain/entities/lesson_entities.dart';
import '../../domain/entities/ai_course_entities.dart';

class AiGenerationConfigModel extends AiGenerationConfigEntity {
  const AiGenerationConfigModel({
    required super.costCoins,
    super.defaultLessonsCount,
    super.supportedDifficulties,
    super.supportedLanguages,
    super.learningGoals,
    super.minLessonsCount,
    super.maxLessonsCount,
  });

  factory AiGenerationConfigModel.fromJson(Map<String, dynamic> json) {
    List<String> strings(String key, List<String> fallback) {
      final raw = json[key] as List<dynamic>?;
      if (raw == null || raw.isEmpty) return fallback;
      return raw.map((e) => e.toString()).toList();
    }

    return AiGenerationConfigModel(
      costCoins: (json['cost_coins'] as num?)?.toInt() ?? 50,
      defaultLessonsCount:
          (json['default_lessons_count'] as num?)?.toInt() ?? 5,
      supportedDifficulties: strings(
        'supported_difficulties',
        const ['beginner', 'intermediate', 'advanced'],
      ),
      supportedLanguages:
          strings('supported_languages', const ['ru', 'kk', 'en']),
      learningGoals: strings(
        'learning_goals',
        const ['understand_topic', 'practice', 'exam_prep', 'vocabulary'],
      ),
    );
  }
}
class AiGeneratedCourseDraftModel extends AiGeneratedCourseDraftEntity {
  const AiGeneratedCourseDraftModel({
    required super.title,
    required super.description,
    super.category,
    super.tags,
    super.difficulty,
    required super.lessons,
  });

  factory AiGeneratedCourseDraftModel.fromJson(Map<String, dynamic> json) {
    final lessonsRaw = (json['lessons'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) {
      final map = Map<String, dynamic>.from(item);
      return LessonDraftInput(
        title: (map['title'] as String?) ?? '',
        orderIndex: (map['order_index'] as num?)?.toInt(),
        lessonType: (map['lesson_type'] as String?) ?? 'theory',
        estimatedMinutes: (map['estimated_minutes'] as num?)?.toInt() ?? 5,
        theoryMarkdown: (map['theory_markdown'] as String?) ?? '',
        imageUrls: (map['image_urls'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        examples: (map['examples'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map((ex) =>
                LessonExampleModel.fromJson(Map<String, dynamic>.from(ex)))
            .toList(),
        quizzes: (map['quizzes'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map((q) => QuizQuestionModel.fromJson(Map<String, dynamic>.from(q)))
            .toList(),
        keyTerms: (map['key_terms'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map(
              (t) => LessonKeyTermModel.fromJson(Map<String, dynamic>.from(t)),
            )
            .toList(),
        rewardCoins: (map['reward_coins'] as num?)?.toInt() ?? 10,
      );
    }).toList();

    return AiGeneratedCourseDraftModel(
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'AI Course',
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      difficulty: (json['difficulty'] as String?) ?? 'beginner',
      lessons: lessonsRaw,
    );
  }
}

class AiCourseGenerateResultModel extends AiCourseGenerateResultEntity {
  const AiCourseGenerateResultModel({
    required super.draft,
    super.savedCourseId,
    required super.coinsCharged,
    required super.remainingCoinsBalance,
    super.generationSteps,
    super.usedFallback,
  });

  factory AiCourseGenerateResultModel.fromJson(Map<String, dynamic> json) {
    return AiCourseGenerateResultModel(
      draft: AiGeneratedCourseDraftModel.fromJson(
        Map<String, dynamic>.from(json['draft'] as Map),
      ),
      savedCourseId: json['saved_course_id'] as String?,
      coinsCharged: (json['coins_charged'] as num?)?.toInt() ?? 0,
      remainingCoinsBalance:
          (json['remaining_coins_balance'] as num?)?.toInt() ?? 0,
      generationSteps:
          (json['generation_steps'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toList(),
      usedFallback: (json['used_fallback'] as bool?) ?? false,
    );
  }
}
