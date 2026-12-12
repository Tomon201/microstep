import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/course_entities.dart';
import '../../domain/entities/lesson_entities.dart';
import '../models/course_models.dart';
import '../models/lesson_models.dart';
import '../models/review_models.dart';

abstract interface class CoursesRemoteDataSource {
  Future<Map<String, dynamic>> fetchCoursesFeedRaw({
    String? query,
    String? category,
    String? difficulty,
    String sort = 'newest',
    bool mineOnly = false,
    bool bookmarked = false,
    int limit = 20,
    int offset = 0,
  });

  Future<bool> bookmarkCourse(String courseId);

  Future<bool> unbookmarkCourse(String courseId);

  Future<CourseDetailModel> getCourseDetail(
    String courseId, {
    bool isDownloadedOffline = false,
  });

  Future<CourseDetailModel> createCourse(CourseDraftInput draft);

  Future<CourseCardModel> updateCourse(
    String courseId,
    Map<String, dynamic> patchData,
  );

  Future<CourseDetailModel> updateCourseStructure(
    String courseId,
    List<CourseModuleDraft> modules,
  );

  Future<void> deleteCourse(String courseId);

  Future<CourseCardModel> enrollCourse(String courseId);

  Future<Map<String, dynamic>> fetchOfflineBundleRaw(String courseId);

  Future<LessonModel> getLesson(String courseId, String lessonId);

  Future<LessonModel> createLesson(String courseId, LessonDraftInput draft);

  Future<LessonModel> updateLesson(
    String courseId,
    String lessonId,
    LessonDraftInput draft,
  );

  Future<void> deleteLesson(String courseId, String lessonId);

  Future<LessonCompletionResultModel> completeLesson({
    required String courseId,
    required String lessonId,
    required int score,
    required int maxScore,
    required int timeSpentSeconds,
    List<LessonMistakeInputEntity> mistakes = const [],
  });

  Future<ExportedTermsModuleModel> saveLessonTermsToModule({
    required String courseId,
    required String lessonId,
    String? targetModuleId,
    String? newModuleTitle,
    String? folderId,
    bool isPublic = false,
    List<LessonKeyTermEntity>? customTerms,
  });

  Future<CourseReviewsListModel> getCourseReviews(String courseId);

  Future<ReviewMutationResultModel> createReview({
    required String courseId,
    required int rating,
    required String comment,
  });

  Future<ReviewMutationResultModel> updateMyReview({
    required String courseId,
    required int rating,
    required String comment,
  });

  Future<ReviewMutationResultModel> deleteMyReview(String courseId);
}

final class CoursesRemoteDataSourceImpl implements CoursesRemoteDataSource {
  const CoursesRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<Map<String, dynamic>> fetchCoursesFeedRaw({
    String? query,
    String? category,
    String? difficulty,
    String sort = 'newest',
    bool mineOnly = false,
    bool bookmarked = false,
    int limit = 20,
    int offset = 0,
  }) {
    return _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.courses,
      queryParameters: {
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        if (category != null && category.trim().isNotEmpty)
          'category': category.trim(),
        if (difficulty != null && difficulty.trim().isNotEmpty)
          'difficulty': difficulty.trim(),
        'sort': sort,
        'mine_only': mineOnly,
        'bookmarked': bookmarked,
        'limit': limit,
        'offset': offset,
      },
    );
  }

  @override
  Future<bool> bookmarkCourse(String courseId) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.courseBookmark(courseId),
    );
    return (json['is_bookmarked'] as bool?) ?? true;
  }

  @override
  Future<bool> unbookmarkCourse(String courseId) async {
    final json = await _dioClient.delete<Map<String, dynamic>>(
      ApiEndpoints.courseBookmark(courseId),
    );
    return (json?['is_bookmarked'] as bool?) ?? false;
  }

  @override
  Future<CourseDetailModel> getCourseDetail(
    String courseId, {
    bool isDownloadedOffline = false,
  }) async {
    final json = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.courseById(courseId),
    );
    return CourseDetailModel.fromJson(
      json,
      isDownloadedOffline: isDownloadedOffline,
    );
  }

  @override
  Future<CourseDetailModel> createCourse(CourseDraftInput draft) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.courses,
      data: CourseOfflineBundleModel.draftToJson(draft),
    );
    return CourseDetailModel.fromJson(json);
  }

  @override
  Future<CourseCardModel> updateCourse(
    String courseId,
    Map<String, dynamic> patchData,
  ) async {
    final json = await _dioClient.patch<Map<String, dynamic>>(
      ApiEndpoints.courseById(courseId),
      data: patchData,
    );
    return CourseCardModel.fromJson(json);
  }

  @override
  Future<CourseDetailModel> updateCourseStructure(
    String courseId,
    List<CourseModuleDraft> modules,
  ) async {
    final lessonOrders = <Map<String, dynamic>>[];
    var order = 0;
    for (var m = 0; m < modules.length; m++) {
      for (final lesson in modules[m].lessons) {
        final id = lesson.id;
        if (id == null) continue;
        order++;
        lessonOrders.add({
          'lesson_id': id,
          'module_temp_index': m,
          'order_index': order,
        });
      }
    }
    final json = await _dioClient.put<Map<String, dynamic>>(
      ApiEndpoints.courseStructure(courseId),
      data: {
        'modules': [
          for (var m = 0; m < modules.length; m++)
            {
              if (modules[m].id != null) 'id': modules[m].id,
              'title': modules[m].title.trim(),
              'order_index': m + 1,
            },
        ],
        'lesson_orders': lessonOrders,
      },
    );
    return CourseDetailModel.fromJson(json);
  }

  @override
  Future<void> deleteCourse(String courseId) async {
    await _dioClient.delete<dynamic>(ApiEndpoints.courseById(courseId));
  }

  @override
  Future<CourseCardModel> enrollCourse(String courseId) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.courseEnroll(courseId),
    );
    return CourseCardModel.fromJson(json);
  }

  @override
  Future<Map<String, dynamic>> fetchOfflineBundleRaw(String courseId) {
    return _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.courseOfflineBundle(courseId),
    );
  }

  @override
  Future<LessonModel> getLesson(String courseId, String lessonId) async {
    final json = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.lessonById(courseId, lessonId),
    );
    return LessonModel.fromJson(json);
  }

  @override
  Future<LessonModel> createLesson(
    String courseId,
    LessonDraftInput draft,
  ) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.courseLessons(courseId),
      data: LessonModel.draftToJson(draft),
    );
    return LessonModel.fromJson(json);
  }

  @override
  Future<LessonModel> updateLesson(
    String courseId,
    String lessonId,
    LessonDraftInput draft,
  ) async {
    final json = await _dioClient.patch<Map<String, dynamic>>(
      ApiEndpoints.lessonById(courseId, lessonId),
      data: LessonModel.draftToJson(draft),
    );
    return LessonModel.fromJson(json);
  }

  @override
  Future<void> deleteLesson(String courseId, String lessonId) async {
    await _dioClient.delete<dynamic>(
      ApiEndpoints.lessonById(courseId, lessonId),
    );
  }

  @override
  Future<LessonCompletionResultModel> completeLesson({
    required String courseId,
    required String lessonId,
    required int score,
    required int maxScore,
    required int timeSpentSeconds,
    List<LessonMistakeInputEntity> mistakes = const [],
  }) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.completeLesson(courseId, lessonId),
      data: {
        'score': score,
        'max_score': maxScore,
        'time_spent_seconds': timeSpentSeconds,
        'mistakes': mistakes.map(LessonMistakeInputModel.toJson).toList(),
      },
    );
    return LessonCompletionResultModel.fromJson(json);
  }

  @override
  Future<ExportedTermsModuleModel> saveLessonTermsToModule({
    required String courseId,
    required String lessonId,
    String? targetModuleId,
    String? newModuleTitle,
    String? folderId,
    bool isPublic = false,
    List<LessonKeyTermEntity>? customTerms,
  }) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.saveLessonTermsToModule(courseId, lessonId),
      data: {
        'target_module_id': targetModuleId,
        'new_module_title': newModuleTitle,
        'folder_id': folderId,
        'is_public': isPublic,
        'terms': customTerms?.map(LessonKeyTermModel.entityToJson).toList(),
      },
    );
    return ExportedTermsModuleModel.fromJson(json);
  }

  @override
  Future<CourseReviewsListModel> getCourseReviews(String courseId) async {
    final json = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.courseReviews(courseId),
    );
    return CourseReviewsListModel.fromJson(json);
  }

  @override
  Future<ReviewMutationResultModel> createReview({
    required String courseId,
    required int rating,
    required String comment,
  }) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.courseReviews(courseId),
      data: {'rating': rating, 'comment': comment.trim()},
    );
    return ReviewMutationResultModel.fromJson(json);
  }

  @override
  Future<ReviewMutationResultModel> updateMyReview({
    required String courseId,
    required int rating,
    required String comment,
  }) async {
    final json = await _dioClient.put<Map<String, dynamic>>(
      ApiEndpoints.myCourseReview(courseId),
      data: {'rating': rating, 'comment': comment.trim()},
    );
    return ReviewMutationResultModel.fromJson(json);
  }

  @override
  Future<ReviewMutationResultModel> deleteMyReview(String courseId) async {
    final json = await _dioClient.delete<Map<String, dynamic>>(
      ApiEndpoints.myCourseReview(courseId),
    );
    return ReviewMutationResultModel.fromJson(json ?? const {});
  }
}
