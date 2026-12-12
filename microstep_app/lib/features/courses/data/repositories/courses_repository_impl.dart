import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/course_entities.dart';
import '../../domain/entities/lesson_entities.dart';
import '../../domain/entities/review_entities.dart';
import '../../domain/repositories/courses_repository.dart';
import '../datasources/courses_local_data_source.dart';
import '../datasources/courses_remote_data_source.dart';
import '../models/course_models.dart';

final class CoursesRepositoryImpl implements CoursesRepository {
  const CoursesRepositoryImpl({
    required CoursesRemoteDataSource remoteDataSource,
    required CoursesLocalDataSource localDataSource,
  })  : _remote = remoteDataSource,
        _local = localDataSource;

  final CoursesRemoteDataSource _remote;
  final CoursesLocalDataSource _local;

  @override
  Future<Result<CoursesFeedEntity>> getCoursesFeed({
    String? query,
    String? category,
    String? difficulty,
    String sort = 'newest',
    bool mineOnly = false,
    bool bookmarked = false,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final raw = await _remote.fetchCoursesFeedRaw(
        query: query,
        category: category,
        difficulty: difficulty,
        sort: sort,
        mineOnly: mineOnly,
        bookmarked: bookmarked,
        limit: limit,
        offset: offset,
      );
      final isDefaultFeed = (query == null || query.isEmpty) &&
          category == null &&
          difficulty == null &&
          !mineOnly &&
          !bookmarked &&
          offset == 0;
      if (isDefaultFeed) {
        await _local.cacheFeedRaw(raw);
      }
      final downloadedIds = _local.getDownloadedCourseIds();
      final parsedFeed =
          CoursesFeedModel.fromJson(raw, offlineCourseIds: downloadedIds);
      final localExtraMistakes = _local.countUnsyncedLocalMistakes();
      if (localExtraMistakes > 0) {
        return Success(
          parsedFeed.copyWith(
            pendingMistakesCount:
                parsedFeed.pendingMistakesCount + localExtraMistakes,
          ),
        );
      }
      return Success(parsedFeed);
    } on NetworkException catch (e) {
      final cached = _local.readOfflineFeed();
      if (cached != null) {
        return Success(cached);
      }
      return Err(Failure.fromException(e));
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<bool>> toggleCourseBookmark({
    required String courseId,
    required bool bookmark,
  }) async {
    try {
      final res = bookmark
          ? await _remote.bookmarkCourse(courseId)
          : await _remote.unbookmarkCourse(courseId);
      return Success(res);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<CourseDetailEntity>> getCourseDetail(String courseId) async {
    final isOfflineSaved = _local.isCourseDownloaded(courseId);
    try {
      final detail = await _remote.getCourseDetail(
        courseId,
        isDownloadedOffline: isOfflineSaved,
      );
      return Success(detail);
    } on NetworkException catch (e) {
      final offlineDetail = _local.getOfflineCourseDetail(courseId);
      if (offlineDetail != null) {
        return Success(offlineDetail);
      }
      return Err(Failure.fromException(e));
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<CourseDetailEntity>> createCourse(
    CourseDraftInput draft,
  ) async {
    try {
      final created = await _remote.createCourse(draft);
      return Success(created);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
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
  }) async {
    try {
      final patch = <String, dynamic>{
        if (title != null) 'title': title.trim(),
        if (description != null) 'description': description.trim(),
        'cover_url': ?coverUrl,
        'category': ?category,
        'tags': ?tags,
        'difficulty': ?difficulty,
        'is_public': ?isPublic,
        'is_draft': ?isDraft,
        'price_coins': ?priceCoins,
      };
      final updated = await _remote.updateCourse(courseId, patch);
      return Success(updated);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<CourseDetailEntity>> updateCourseStructure(
    String courseId, {
    required List<CourseModuleDraft> modules,
  }) async {
    try {
      final updated = await _remote.updateCourseStructure(courseId, modules);
      return Success(updated);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<void>> deleteCourse(String courseId) async {
    try {
      await _remote.deleteCourse(courseId);
      await _local.removeOfflineBundle(courseId);
      return const Success(null);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<CourseCardEntity>> enrollCourse(String courseId) async {
    try {
      final card = await _remote.enrollCourse(courseId);
      return Success(card);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<CourseOfflineBundleEntity>> downloadOfflineBundle(
    String courseId,
  ) async {
    try {
      final raw = await _remote.fetchOfflineBundleRaw(courseId);
      final cached = await _local.cacheOfflineBundleRaw(courseId, raw);
      return Success(cached);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<void>> removeOfflineBundle(String courseId) async {
    try {
      await _local.removeOfflineBundle(courseId);
      return const Success(null);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<LessonEntity>> getLesson({
    required String courseId,
    required String lessonId,
  }) async {
    try {
      final lesson = await _remote.getLesson(courseId, lessonId);
      return Success(lesson);
    } on NetworkException catch (e) {
      final offlineLesson = _local.getOfflineLesson(courseId, lessonId);
      if (offlineLesson != null) {
        return Success(offlineLesson);
      }
      return Err(Failure.fromException(e));
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<LessonEntity>> createLesson({
    required String courseId,
    required LessonDraftInput draft,
  }) async {
    try {
      final created = await _remote.createLesson(courseId, draft);
      return Success(created);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<LessonEntity>> updateLesson({
    required String courseId,
    required String lessonId,
    required LessonDraftInput draft,
  }) async {
    try {
      final updated = await _remote.updateLesson(courseId, lessonId, draft);
      return Success(updated);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<void>> deleteLesson({
    required String courseId,
    required String lessonId,
  }) async {
    try {
      await _remote.deleteLesson(courseId, lessonId);
      return const Success(null);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<LessonCompletionResultEntity>> completeLesson({
    required String courseId,
    required String lessonId,
    required int score,
    required int maxScore,
    required int timeSpentSeconds,
    List<LessonMistakeInputEntity> mistakes = const [],
  }) async {
    try {
      final result = await _remote.completeLesson(
        courseId: courseId,
        lessonId: lessonId,
        score: score,
        maxScore: maxScore,
        timeSpentSeconds: timeSpentSeconds,
        mistakes: mistakes,
      );
      return Success(result);
    } on NetworkException {
      final offlineResult = await _local.recordOfflineLessonCompletion(
        courseId: courseId,
        lessonId: lessonId,
        score: score,
        maxScore: maxScore,
        timeSpentSeconds: timeSpentSeconds,
        mistakes: mistakes,
      );
      return Success(offlineResult);
    } catch (e) {
      if (mistakes.isNotEmpty) {
        await _local.appendLocalMistakes(
          courseId: courseId,
          lessonId: lessonId,
          mistakes: mistakes,
        );
      }
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<ExportedTermsModuleEntity>> saveLessonTermsToModule({
    required String courseId,
    required String lessonId,
    String? targetModuleId,
    String? newModuleTitle,
    String? folderId,
    bool isPublic = false,
    List<LessonKeyTermEntity>? customTerms,
  }) async {
    try {
      final exported = await _remote.saveLessonTermsToModule(
        courseId: courseId,
        lessonId: lessonId,
        targetModuleId: targetModuleId,
        newModuleTitle: newModuleTitle,
        folderId: folderId,
        isPublic: isPublic,
        customTerms: customTerms,
      );
      return Success(exported);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<CourseReviewsListEntity>> getCourseReviews(
    String courseId,
  ) async {
    try {
      final reviews = await _remote.getCourseReviews(courseId);
      return Success(reviews);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<ReviewMutationResultEntity>> createReview({
    required String courseId,
    required int rating,
    required String comment,
  }) async {
    try {
      final res = await _remote.createReview(
        courseId: courseId,
        rating: rating,
        comment: comment,
      );
      return Success(res);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<ReviewMutationResultEntity>> updateMyReview({
    required String courseId,
    required int rating,
    required String comment,
  }) async {
    try {
      final res = await _remote.updateMyReview(
        courseId: courseId,
        rating: rating,
        comment: comment,
      );
      return Success(res);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<ReviewMutationResultEntity>> deleteMyReview(
    String courseId,
  ) async {
    try {
      final res = await _remote.deleteMyReview(courseId);
      return Success(res);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }
}
