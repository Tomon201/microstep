import '../../../../core/errors/failures.dart';
import '../entities/course_entities.dart';
import '../entities/lesson_entities.dart';
import '../entities/review_entities.dart';

abstract interface class CoursesRepository {
  Future<Result<CoursesFeedEntity>> getCoursesFeed({
    String? query,
    String? category,
    String? difficulty,
    String sort = 'newest',
    bool mineOnly = false,
    bool bookmarked = false,
    int limit = 20,
    int offset = 0,
  });

  Future<Result<bool>> toggleCourseBookmark({
    required String courseId,
    required bool bookmark,
  });

  Future<Result<CourseDetailEntity>> getCourseDetail(String courseId);

  Future<Result<CourseDetailEntity>> createCourse(CourseDraftInput draft);

  Future<Result<CourseCardEntity>> updateCourse(
    String courseId, {
    String? title,
    String? description,
    String? coverUrl,
    String? category,
    List<String>? tags,
    String? difficulty,
    bool? isPublic,
    bool? isDraft,
    int? priceCoins,
  });

  /// Reconciles modules and lesson ordering (PUT /courses/{id}/structure).
  /// Every lesson in [modules] must already be persisted (have an id).
  Future<Result<CourseDetailEntity>> updateCourseStructure(
    String courseId, {
    required List<CourseModuleDraft> modules,
  });

  Future<Result<void>> deleteCourse(String courseId);

  Future<Result<CourseCardEntity>> enrollCourse(String courseId);

  Future<Result<CourseOfflineBundleEntity>> downloadOfflineBundle(
    String courseId,
  );

  Future<Result<void>> removeOfflineBundle(String courseId);

  Future<Result<LessonEntity>> getLesson({
    required String courseId,
    required String lessonId,
  });

  Future<Result<LessonEntity>> createLesson({
    required String courseId,
    required LessonDraftInput draft,
  });

  Future<Result<LessonEntity>> updateLesson({
    required String courseId,
    required String lessonId,
    required LessonDraftInput draft,
  });

  Future<Result<void>> deleteLesson({
    required String courseId,
    required String lessonId,
  });

  Future<Result<LessonCompletionResultEntity>> completeLesson({
    required String courseId,
    required String lessonId,
    required int score,
    required int maxScore,
    required int timeSpentSeconds,
    List<LessonMistakeInputEntity> mistakes = const [],
  });

  /// v9 Stepik x Quizlet bridge: exports `lesson.key_terms` into a Quizlet module.
  Future<Result<ExportedTermsModuleEntity>> saveLessonTermsToModule({
    required String courseId,
    required String lessonId,
    String? targetModuleId,
    String? newModuleTitle,
    String? folderId,
    bool isPublic = false,
    List<LessonKeyTermEntity>? customTerms,
  });

  // --- Course Reviews (v8/v9) ---
  Future<Result<CourseReviewsListEntity>> getCourseReviews(String courseId);

  Future<Result<ReviewMutationResultEntity>> createReview({
    required String courseId,
    required int rating,
    required String comment,
  });

  Future<Result<ReviewMutationResultEntity>> updateMyReview({
    required String courseId,
    required int rating,
    required String comment,
  });

  Future<Result<ReviewMutationResultEntity>> deleteMyReview(String courseId);
}
