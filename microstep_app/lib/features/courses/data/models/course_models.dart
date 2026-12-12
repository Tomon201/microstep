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
    required super.priceCoins,
    required super.isAiGenerated,
    required super.averageRating,
    required super.reviewsCount,
    required super.lessonsCount,
    super.isEnrolled,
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
      priceCoins: (json['price_coins'] as num?)?.toInt() ?? 0,
      isAiGenerated: (json['is_ai_generated'] as bool?) ?? false,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      lessonsCount: (json['lessons_count'] as num?)?.toInt() ?? 0,
      isEnrolled: (json['is_enrolled'] as bool?) ?? false,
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
        'price_coins': priceCoins,
        'is_ai_generated': isAiGenerated,
        'average_rating': averageRating,
        'reviews_count': reviewsCount,
        'lessons_count': lessonsCount,
        'is_enrolled': isEnrolled,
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
    required super.priceCoins,
    required super.isAiGenerated,
    required super.averageRating,
    required super.reviewsCount,
    required super.lessonsCount,
    super.isEnrolled,
    super.progressPercent,
    required super.createdAt,
    super.isDownloadedOffline,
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
      priceCoins: base.priceCoins,
      isAiGenerated: base.isAiGenerated,
      averageRating: base.averageRating,
      reviewsCount: base.reviewsCount,
      lessonsCount: base.lessonsCount,
      isEnrolled: base.isEnrolled,
      progressPercent: base.progressPercent,
      createdAt: base.createdAt,
      isDownloadedOffline: base.isDownloadedOffline,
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
    required super.priceCoins,
    required super.isAiGenerated,
    required super.averageRating,
    required super.reviewsCount,
    required super.lessonsCount,
    super.isEnrolled,
    super.progressPercent,
    required super.createdAt,
    super.isDownloadedOffline = true,
    super.lessons,
  });

  factory CourseOfflineBundleModel.fromJson(Map<String, dynamic> json) {
    final base = CourseCardModel.fromJson(json, isDownloadedOffline: true);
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
      priceCoins: base.priceCoins,
      isAiGenerated: base.isAiGenerated,
      averageRating: base.averageRating,
      reviewsCount: base.reviewsCount,
      lessonsCount: base.lessonsCount,
      isEnrolled: base.isEnrolled,
      progressPercent: base.progressPercent,
      createdAt: base.createdAt,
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
      priceCoins: priceCoins,
      isAiGenerated: isAiGenerated,
      averageRating: averageRating,
      reviewsCount: reviewsCount,
      lessonsCount: lessons.length,
      isEnrolled: isEnrolled,
      progressPercent: progressPercent,
      createdAt: createdAt,
      isDownloadedOffline: true,
      lessons: lessons
          .map(
            (l) => LessonSummaryModel(
              id: l.id,
              orderIndex: l.orderIndex,
              title: l.title,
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
      'price_coins': draft.priceCoins,
      'is_ai_generated': draft.isAiGenerated,
      'lessons': draft.lessons.map(LessonModel.draftToJson).toList(),
    };
  }
}
