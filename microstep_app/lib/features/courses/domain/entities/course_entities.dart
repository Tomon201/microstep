import 'package:equatable/equatable.dart';

import 'lesson_entities.dart';

/// Pinned «Продолжить» card at the top of the Home feed (Plan v9).
class ContinueLearningEntity extends Equatable {
  const ContinueLearningEntity({
    required this.itemType,
    required this.id,
    required this.title,
    required this.subtitle,
    this.coverUrl,
    required this.progressPercent,
    this.nextLessonId,
  });

  final String itemType; // 'course' | 'module'
  final String id;
  final String title;
  final String subtitle;
  final String? coverUrl;
  final double progressPercent;
  final String? nextLessonId;

  bool get isCourse => itemType == 'course';

  @override
  List<Object?> get props => [
        itemType,
        id,
        title,
        subtitle,
        coverUrl,
        progressPercent,
        nextLessonId,
      ];
}

class CourseModuleEntity extends Equatable {
  const CourseModuleEntity({
    required this.id,
    required this.courseId,
    required this.title,
    required this.orderIndex,
    this.lessonsCount = 0,
    this.estimatedMinutes = 0,
  });

  final String id;
  final String courseId;
  final String title;
  final int orderIndex;
  final int lessonsCount;
  final int estimatedMinutes;

  @override
  List<Object?> get props => [
        id,
        courseId,
        title,
        orderIndex,
        lessonsCount,
        estimatedMinutes,
      ];
}

class CourseCardEntity extends Equatable {
  const CourseCardEntity({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.title,
    required this.description,
    this.coverUrl,
    required this.category,
    this.tags = const [],
    required this.difficulty,
    required this.isPublic,
    this.isDraft = false,
    required this.priceCoins,
    required this.isAiGenerated,
    required this.averageRating,
    required this.reviewsCount,
    required this.lessonsCount,
    this.enrolledCount = 0,
    this.isEnrolled = false,
    this.isBookmarked = false,
    this.progressPercent = 0.0,
    required this.createdAt,
    this.isDownloadedOffline = false,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String title;
  final String description;
  final String? coverUrl;
  final String category;
  final List<String> tags;
  final String difficulty; // 'beginner' | 'intermediate' | 'advanced'
  final bool isPublic;
  final bool isDraft;
  final int priceCoins;
  final bool isAiGenerated;
  final double averageRating;
  final int reviewsCount;
  final int lessonsCount;
  final int enrolledCount;
  final bool isEnrolled;
  final bool isBookmarked;
  final double progressPercent;
  final DateTime createdAt;
  final bool isDownloadedOffline;

  int get estimatedMinutes => lessonsCount * 5;

  CourseCardEntity copyWith({
    bool? isDraft,
    double? averageRating,
    int? reviewsCount,
    int? enrolledCount,
    bool? isEnrolled,
    bool? isBookmarked,
    double? progressPercent,
    bool? isDownloadedOffline,
  }) {
    return CourseCardEntity(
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
      isDraft: isDraft ?? this.isDraft,
      priceCoins: priceCoins,
      isAiGenerated: isAiGenerated,
      averageRating: averageRating ?? this.averageRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      lessonsCount: lessonsCount,
      enrolledCount: enrolledCount ?? this.enrolledCount,
      isEnrolled: isEnrolled ?? this.isEnrolled,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      progressPercent: progressPercent ?? this.progressPercent,
      createdAt: createdAt,
      isDownloadedOffline: isDownloadedOffline ?? this.isDownloadedOffline,
    );
  }

  @override
  List<Object?> get props => [
        id,
        authorId,
        authorName,
        authorAvatarUrl,
        title,
        description,
        coverUrl,
        category,
        tags,
        difficulty,
        isPublic,
        isDraft,
        priceCoins,
        isAiGenerated,
        averageRating,
        reviewsCount,
        lessonsCount,
        enrolledCount,
        isEnrolled,
        isBookmarked,
        progressPercent,
        createdAt,
        isDownloadedOffline,
      ];
}

class CoursesFeedEntity extends Equatable {
  const CoursesFeedEntity({
    this.continueItem,
    this.pendingMistakesCount = 0,
    this.topCourses = const [],
    this.items = const [],
    this.total = 0,
    this.isFromOfflineCache = false,
  });

  final ContinueLearningEntity? continueItem;
  final int pendingMistakesCount;
  final List<CourseCardEntity> topCourses;
  final List<CourseCardEntity> items;
  final int total;
  final bool isFromOfflineCache;

  CoursesFeedEntity copyWith({
    ContinueLearningEntity? continueItem,
    int? pendingMistakesCount,
    List<CourseCardEntity>? topCourses,
    List<CourseCardEntity>? items,
    int? total,
    bool? isFromOfflineCache,
  }) {
    return CoursesFeedEntity(
      continueItem: continueItem ?? this.continueItem,
      pendingMistakesCount: pendingMistakesCount ?? this.pendingMistakesCount,
      topCourses: topCourses ?? this.topCourses,
      items: items ?? this.items,
      total: total ?? this.total,
      isFromOfflineCache: isFromOfflineCache ?? this.isFromOfflineCache,
    );
  }

  @override
  List<Object?> get props => [
        continueItem,
        pendingMistakesCount,
        topCourses,
        items,
        total,
        isFromOfflineCache,
      ];
}

class CourseDetailEntity extends CourseCardEntity {
  const CourseDetailEntity({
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
    this.modules = const [],
    this.lessons = const [],
  });

  final List<CourseModuleEntity> modules;
  final List<LessonSummaryEntity> lessons;

  int get totalMinutes {
    final sum = lessons.fold<int>(0, (acc, l) => acc + l.estimatedMinutes);
    return sum > 0 ? sum : lessonsCount * 5;
  }

  int get completedLessonsCount => lessons.where((l) => l.isCompleted).length;

  CourseDetailEntity copyWithDetail({
    bool? isDraft,
    double? averageRating,
    int? reviewsCount,
    int? enrolledCount,
    bool? isEnrolled,
    bool? isBookmarked,
    double? progressPercent,
    bool? isDownloadedOffline,
    List<CourseModuleEntity>? modules,
    List<LessonSummaryEntity>? lessons,
  }) {
    return CourseDetailEntity(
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
      isDraft: isDraft ?? this.isDraft,
      priceCoins: priceCoins,
      isAiGenerated: isAiGenerated,
      averageRating: averageRating ?? this.averageRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      lessonsCount: lessons?.length ?? lessonsCount,
      enrolledCount: enrolledCount ?? this.enrolledCount,
      isEnrolled: isEnrolled ?? this.isEnrolled,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      progressPercent: progressPercent ?? this.progressPercent,
      createdAt: createdAt,
      isDownloadedOffline: isDownloadedOffline ?? this.isDownloadedOffline,
      modules: modules ?? this.modules,
      lessons: lessons ?? this.lessons,
    );
  }

  @override
  List<Object?> get props => [...super.props, modules, lessons];
}

class CourseOfflineBundleEntity extends CourseCardEntity {
  const CourseOfflineBundleEntity({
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
    this.modules = const [],
    this.lessons = const [],
  });

  final List<CourseModuleEntity> modules;
  final List<LessonEntity> lessons;

  @override
  List<Object?> get props => [...super.props, modules, lessons];
}

/// A module (section) of a course being built, holding its lesson drafts.
class CourseModuleDraft extends Equatable {
  const CourseModuleDraft({
    this.id,
    required this.title,
    this.lessons = const [],
  });

  /// Server id of an already persisted module (null for new ones).
  final String? id;
  final String title;
  final List<LessonDraftInput> lessons;

  int get totalMinutes =>
      lessons.fold<int>(0, (acc, l) => acc + l.estimatedMinutes);

  CourseModuleDraft copyWith({String? title, List<LessonDraftInput>? lessons}) {
    return CourseModuleDraft(
      id: id,
      title: title ?? this.title,
      lessons: lessons ?? this.lessons,
    );
  }

  @override
  List<Object?> get props => [id, title, lessons];
}

/// Everything the course builder needs to edit an already existing course.
class CourseEditSnapshot extends Equatable {
  const CourseEditSnapshot({required this.course, required this.modules});

  final CourseDetailEntity course;
  final List<CourseModuleDraft> modules;

  @override
  List<Object?> get props => [course, modules];
}

class CourseDraftInput extends Equatable {
  const CourseDraftInput({
    required this.title,
    this.description = '',
    this.coverUrl,
    this.category = 'General',
    this.tags = const [],
    this.difficulty = 'beginner',
    this.isPublic = true,
    this.isDraft = false,
    this.priceCoins = 0,
    this.isAiGenerated = false,
    this.lessons = const [],
    this.modules = const [],
  });

  final String title;
  final String description;
  final String? coverUrl;
  final String category;
  final List<String> tags;
  final String difficulty;
  final bool isPublic;
  final bool isDraft;
  final int priceCoins;
  final bool isAiGenerated;

  /// Flat lessons without a module (e.g. AI-generated courses).
  final List<LessonDraftInput> lessons;

  /// Modules with nested lessons (manual course builder).
  final List<CourseModuleDraft> modules;

  @override
  List<Object?> get props => [
        title,
        description,
        coverUrl,
        category,
        tags,
        difficulty,
        isPublic,
        isDraft,
        priceCoins,
        isAiGenerated,
        lessons,
        modules,
      ];
}