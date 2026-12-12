import '../../domain/entities/course_entities.dart';
import 'lesson_models.dart';

class ContinueLearningModel extends ContinueLearningEntity {
  const ContinueLearningModel({
    required super.itemType,
    required super.id,
    required super.title,
    required super.subtitle,
    super.coverUrl,
    required super.progressPercent,
    super.nextLessonId,
  });

  factory ContinueLearningModel.fromJson(Map<String, dynamic> json) {
    return ContinueLearningModel(
      itemType: (json['item_type'] as String?) ?? 'course',
      id: json['id'] as String,
      title: (json['title'] as String?) ?? '',
      subtitle: (json['subtitle'] as String?) ?? '',
      coverUrl: json['cover_url'] as String?,
      progressPercent: (json['progress_percent'] as num?)?.toDouble() ?? 0.0,
      nextLessonId: json['next_lesson_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'item_type': itemType,
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'cover_url': coverUrl,
        'progress_percent': progressPercent,
        'next_lesson_id': nextLessonId,
      };
}

class CourseModuleModel extends CourseModuleEntity {
  const CourseModuleModel({
    required super.id,
    required super.courseId,
    required super.title,
    required super.orderIndex,
    super.lessonsCount,
    super.estimatedMinutes,
  });

  factory CourseModuleModel.fromJson(Map<String, dynamic> json) {
    return CourseModuleModel(
      id: json['id'] as String,
      courseId: (json['course_id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      orderIndex: (json['order_index'] as num?)?.toInt() ?? 1,
      lessonsCount: (json['lessons_count'] as num?)?.toInt() ?? 0,
      estimatedMinutes: (json['estimated_minutes'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'course_id': courseId,
        'title': title,
        'order_index': orderIndex,
        'lessons_count': lessonsCount,
        'estimated_minutes': estimatedMinutes,
      };
}

class CourseCardModel extends CourseCardEntity {
  const CourseCardModel({
    required super.id,
    required super.authorId,
    required super.authorName,
    super.authorAvatarUrl,
    required super.title,
    required super.description,
    super.coverUrl,
    required super.category,
    super.tags,
    required super.difficulty,
    required super.isPublic,
    super.isDraft,
    required super.priceCoins,
    required super.isAiGenerated,
    required super.averageRating,
    required super.reviewsCount,
    required super.lessonsCount,
    super.enrolledCount,
    super.isEnrolled,
    super.isBookmarked,
    super.progressPercent,
    required super.createdAt,
    super.isDownloadedOffline,
  });

  factory CourseCardModel.fromJson(
    Map<String, dynamic> json, {
    bool isDownloadedOffline = false,
  }) {
    return CourseCardModel(
      id: json['id'] as String,
      authorId: (json['author_id'] as String?) ?? '',
      authorName: (json['author_name'] as String?) ?? 'Автор',
      authorAvatarUrl: json['author_avatar_url'] as String?,
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      coverUrl: json['cover_url'] as String?,
      category: (json['category'] as String?) ?? 'General',
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      difficulty: (json['difficulty'] as String?) ?? 'beginner',
      isPublic: (json['is_public'] as bool?) ?? true,
      isDraft: (json['is_draft'] as bool?) ?? false,
      priceCoins: (json['price_coins'] as num?)?.toInt() ?? 0,
      isAiGenerated: (json['is_ai_generated'] as bool?) ?? false,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      lessonsCount: (json['lessons_count'] as num?)?.toInt() ?? 0,
      enrolledCount: (json['enrolled_count'] as num?)?.toInt() ?? 0,
      isEnrolled: (json['is_enrolled'] as bool?) ?? false,
      isBookmarked: (json['is_bookmarked'] as bool?) ?? false,
      progressPercent: (json['progress_percent'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
      isDownloadedOffline: isDownloadedOffline,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'author_id': authorId,
        'author_name': authorName,
        'author_avatar_url': authorAvatarUrl,
        'title': title,
        'description': description,
        'cover_url': coverUrl,
        'category': category,
        'tags': tags,
        'difficulty': difficulty,
        'is_public': isPublic,
        'is_draft': isDraft,
        'price_coins': priceCoins,
        'is_ai_generated': isAiGenerated,
        'average_rating': averageRating,
        'reviews_count': reviewsCount,
        'lessons_count': lessonsCount,
        'enrolled_count': enrolledCount,
        'is_enrolled': isEnrolled,
        'is_bookmarked': isBookmarked,
        'progress_percent': progressPercent,
        'created_at': createdAt.toIso8601String(),
      };
}

class CoursesFeedModel extends CoursesFeedEntity {
  const CoursesFeedModel({
    super.continueItem,
    super.pendingMistakesCount,
    super.topCourses,
    super.items,
    super.total,
    super.isFromOfflineCache,
  });

  factory CoursesFeedModel.fromJson(
    Map<String, dynamic> json, {
    Set<String> offlineCourseIds = const {},
    bool isFromOfflineCache = false,
  }) {
    final continueJson = json['continue_item'];
    return CoursesFeedModel(
      continueItem: continueJson is Map
          ? ContinueLearningModel.fromJson(
              Map<String, dynamic>.from(continueJson),
            )
          : null,
      pendingMistakesCount:
          (json['pending_mistakes_count'] as num?)?.toInt() ?? 0,
      topCourses: (json['top_courses'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((c) {
            final map = Map<String, dynamic>.from(c);
            return CourseCardModel.fromJson(
              map,
              isDownloadedOffline: offlineCourseIds.contains(map['id']),
            );
          })
          .toList(),
      items: (json['items'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((c) {
            final map = Map<String, dynamic>.from(c);
            return CourseCardModel.fromJson(
              map,
              isDownloadedOffline: offlineCourseIds.contains(map['id']),
            );
          })
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      isFromOfflineCache: isFromOfflineCache,
    );
  }
}

class CourseDetailModel extends CourseDetailEntity {
  const CourseDetailModel({
    required super.id,
    required super.authorId,
    required super.authorName,
    super.authorAvatarUrl,
    required super.title,
    required super.description,
    super.coverUrl,
    required super.category,
    super.tags,
    required super.difficulty,
    required super.isPublic,
    super.isDraft,
    required super.priceCoins,
    required super.isAiGenerated,
    required super.averageRating,
    required super.reviewsCount,
    required super.lessonsCount,
    super.enrolledCount,
    super.isEnrolled,
    super.isBookmarked,
    super.progressPercent,
    required super.createdAt,
    super.isDownloadedOffline,
    super.modules,
    super.lessons,
  });

  factory CourseDetailModel.fromJson(
    Map<String, dynamic> json, {
    bool isDownloadedOffline = false,
  }) {
    final base = CourseCardModel.fromJson(
      json,
      isDownloadedOffline: isDownloadedOffline,
    );
    final modulesList = (json['modules'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((m) => CourseModuleModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();
    final lessonsList = (json['lessons'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((l) => LessonSummaryModel.fromJson(Map<String, dynamic>.from(l)))
        .toList();

    return CourseDetailModel(
      id: base.id,
      authorId: base.authorId,
      authorName: base.authorName,
      authorAvatarUrl: base.authorAvatarUrl,
      title: base.title,
      description: base.description,
      coverUrl: base.coverUrl,
      category: base.category,
      tags: base.tags,
      difficulty: base.difficulty,
      isPublic: base.isPublic,
      isDraft: base.isDraft,
      priceCoins: base.priceCoins,
      isAiGenerated: base.isAiGenerated,
      averageRating: base.averageRating,
      reviewsCount: base.reviewsCount,
      lessonsCount: base.lessonsCount,
      enrolledCount: base.enrolledCount,
      isEnrolled: base.isEnrolled,
      isBookmarked: base.isBookmarked,
      progressPercent: base.progressPercent,
      createdAt: base.createdAt,
      isDownloadedOffline: base.isDownloadedOffline,
      modules: modulesList,
      lessons: lessonsList,
    );
  }
}

class CourseOfflineBundleModel extends CourseOfflineBundleEntity {
  const CourseOfflineBundleModel({
    required super.id,
    required super.authorId,
    required super.authorName,
    super.authorAvatarUrl,
    required super.title,
    required super.description,
    super.coverUrl,
    required super.category,
    super.tags,
    required super.difficulty,
    required super.isPublic,
    super.isDraft,
    required super.priceCoins,
    required super.isAiGenerated,
    required super.averageRating,
    required super.reviewsCount,
    required super.lessonsCount,
    super.enrolledCount,
    super.isEnrolled,
    super.isBookmarked,
    super.progressPercent,
    required super.createdAt,
    super.isDownloadedOffline = true,
    super.modules,
    super.lessons,
  });

  factory CourseOfflineBundleModel.fromJson(Map<String, dynamic> json) {
    final base = CourseCardModel.fromJson(json, isDownloadedOffline: true);
    final modulesList = (json['modules'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((m) => CourseModuleModel.fromJson(Map<String, dynamic>.from(m)))
        .toList();
    final lessonsList = (json['lessons'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((l) => LessonModel.fromJson(Map<String, dynamic>.from(l)))
        .toList();

    return CourseOfflineBundleModel(
      id: base.id,
      authorId: base.authorId,
      authorName: base.authorName,
      authorAvatarUrl: base.authorAvatarUrl,
      title: base.title,
      description: base.description,
      coverUrl: base.coverUrl,
      category: base.category,
      tags: base.tags,
      difficulty: base.difficulty,
      isPublic: base.isPublic,
      isDraft: base.isDraft,
      priceCoins: base.priceCoins,
      isAiGenerated: base.isAiGenerated,
      averageRating: base.averageRating,
      reviewsCount: base.reviewsCount,
      lessonsCount: base.lessonsCount,
      enrolledCount: base.enrolledCount,
      isEnrolled: base.isEnrolled,
      isBookmarked: base.isBookmarked,
      progressPercent: base.progressPercent,
      createdAt: base.createdAt,
      modules: modulesList,
      lessons: lessonsList,
    );
  }

  CourseDetailModel toCourseDetail() {
    return CourseDetailModel(
      id: id,
      authorId: authorId,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl,
      title: title,
      description: description,
      coverUrl: coverUrl,
      category: category,
      tags: tags,
      difficulty: difficulty,
      isPublic: isPublic,
      isDraft: isDraft,
      priceCoins: priceCoins,
      isAiGenerated: isAiGenerated,
      averageRating: averageRating,
      reviewsCount: reviewsCount,
      lessonsCount: lessons.length,
      enrolledCount: enrolledCount,
      isEnrolled: isEnrolled,
      isBookmarked: isBookmarked,
      progressPercent: progressPercent,
      createdAt: createdAt,
      isDownloadedOffline: true,
      modules: modules,
      lessons: lessons
          .map(
            (l) => LessonSummaryModel(
              id: l.id,
              moduleId: l.moduleId,
              orderIndex: l.orderIndex,
              title: l.title,
              lessonType: l.lessonType,
              estimatedMinutes: l.estimatedMinutes,
              rewardCoins: l.rewardCoins,
              quizzesCount: l.quizzes.length,
              keyTermsCount: l.keyTerms.length,
              isCompleted: l.isCompleted,
            ),
          )
          .toList(),
    );
  }

  static Map<String, dynamic> draftToJson(CourseDraftInput draft) {
    return {
      'title': draft.title.trim(),
      'description': draft.description.trim(),
      'cover_url': draft.coverUrl,
      'category': draft.category,
      'tags': draft.tags,
      'difficulty': draft.difficulty,
      'is_public': draft.isPublic,
      'is_draft': draft.isDraft,
      'price_coins': draft.priceCoins,
      'is_ai_generated': draft.isAiGenerated,
      'modules': [
        for (var i = 0; i < draft.modules.length; i++)
          {
            'title': draft.modules[i].title.trim(),
            'order_index': i + 1,
            'lessons':
                draft.modules[i].lessons.map(LessonModel.draftToJson).toList(),
          },
      ],
      'lessons': draft.lessons.map(LessonModel.draftToJson).toList(),
    };
  }
}
