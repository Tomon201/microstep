import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/course_entities.dart';
import '../entities/lesson_entities.dart';
import '../entities/review_entities.dart';
import '../repositories/courses_repository.dart';

final class CoursesFeedQuery extends Equatable {
  const CoursesFeedQuery({
    this.query,
    this.category,
    this.difficulty,
    this.sort = 'newest',
    this.mineOnly = false,
    this.bookmarked = false,
    this.limit = 20,
    this.offset = 0,
  });

  final String? query;
  final String? category;
  final String? difficulty;
  final String sort;
  final bool mineOnly;
  final bool bookmarked;
  final int limit;
  final int offset;

  @override
  List<Object?> get props => [
        query,
        category,
        difficulty,
        sort,
        mineOnly,
        bookmarked,
        limit,
        offset,
      ];
}

class GetCoursesFeedUseCase
    implements UseCase<CoursesFeedEntity, CoursesFeedQuery> {
  const GetCoursesFeedUseCase(this._repository);
  final CoursesRepository _repository;

  @override
  Future<Result<CoursesFeedEntity>> call(CoursesFeedQuery params) =>
      _repository.getCoursesFeed(
        query: params.query,
        category: params.category,
        difficulty: params.difficulty,
        sort: params.sort,
        mineOnly: params.mineOnly,
        bookmarked: params.bookmarked,
        limit: params.limit,
        offset: params.offset,
      );
}

final class ToggleCourseBookmarkParams extends Equatable {
  const ToggleCourseBookmarkParams({
    required this.courseId,
    required this.bookmark,
  });

  final String courseId;
  final bool bookmark;

  @override
  List<Object?> get props => [courseId, bookmark];
}

class ToggleCourseBookmarkUseCase
    implements UseCase<bool, ToggleCourseBookmarkParams> {
  const ToggleCourseBookmarkUseCase(this._repository);
  final CoursesRepository _repository;

  @override
  Future<Result<bool>> call(ToggleCourseBookmarkParams params) =>
      _repository.toggleCourseBookmark(
        courseId: params.courseId,
        bookmark: params.bookmark,
      );
}

class GetCourseDetailUseCase implements UseCase<CourseDetailEntity, String> {
  const GetCourseDetailUseCase(this._repository);
  final CoursesRepository _repository;

  @override
  Future<Result<CourseDetailEntity>> call(String courseId) =>
      _repository.getCourseDetail(courseId);
}

class EnrollCourseUseCase implements UseCase<CourseCardEntity, String> {
  const EnrollCourseUseCase(this._repository);
  final CoursesRepository _repository;

  @override
  Future<Result<CourseCardEntity>> call(String courseId) =>
      _repository.enrollCourse(courseId);
}

class DownloadCourseOfflineBundleUseCase
    implements UseCase<CourseOfflineBundleEntity, String> {
  const DownloadCourseOfflineBundleUseCase(this._repository);
  final CoursesRepository _repository;

  @override
  Future<Result<CourseOfflineBundleEntity>> call(String courseId) =>
      _repository.downloadOfflineBundle(courseId);
}

class CreateCourseUseCase
    implements UseCase<CourseDetailEntity, CourseDraftInput> {
  const CreateCourseUseCase(this._repository);
  final CoursesRepository _repository;

  @override
  Future<Result<CourseDetailEntity>> call(CourseDraftInput draft) =>
      _repository.createCourse(draft);
}

final class CompleteLessonParams extends Equatable {
  const CompleteLessonParams({
    required this.courseId,
    required this.lessonId,
    required this.score,
    required this.maxScore,
    required this.timeSpentSeconds,
    this.mistakes = const [],
  });

  final String courseId;
  final String lessonId;
  final int score;
  final int maxScore;
  final int timeSpentSeconds;
  final List<LessonMistakeInputEntity> mistakes;

  @override
  List<Object?> get props => [
        courseId,
        lessonId,
        score,
        maxScore,
        timeSpentSeconds,
        mistakes,
      ];
}

class CompleteLessonUseCase
    implements UseCase<LessonCompletionResultEntity, CompleteLessonParams> {
  const CompleteLessonUseCase(this._repository);
  final CoursesRepository _repository;

  @override
  Future<Result<LessonCompletionResultEntity>> call(
    CompleteLessonParams params,
  ) =>
      _repository.completeLesson(
        courseId: params.courseId,
        lessonId: params.lessonId,
        score: params.score,
        maxScore: params.maxScore,
        timeSpentSeconds: params.timeSpentSeconds,
        mistakes: params.mistakes,
      );
}

final class SaveLessonTermsParams extends Equatable {
  const SaveLessonTermsParams({
    required this.courseId,
    required this.lessonId,
    this.targetModuleId,
    this.newModuleTitle,
    this.folderId,
    this.isPublic = false,
    this.customTerms,
  });

  final String courseId;
  final String lessonId;
  final String? targetModuleId;
  final String? newModuleTitle;
  final String? folderId;
  final bool isPublic;
  final List<LessonKeyTermEntity>? customTerms;

  @override
  List<Object?> get props => [
        courseId,
        lessonId,
        targetModuleId,
        newModuleTitle,
        folderId,
        isPublic,
        customTerms,
      ];
}

class SaveLessonTermsToModuleUseCase
    implements UseCase<ExportedTermsModuleEntity, SaveLessonTermsParams> {
  const SaveLessonTermsToModuleUseCase(this._repository);
  final CoursesRepository _repository;

  @override
  Future<Result<ExportedTermsModuleEntity>> call(
    SaveLessonTermsParams params,
  ) =>
      _repository.saveLessonTermsToModule(
        courseId: params.courseId,
        lessonId: params.lessonId,
        targetModuleId: params.targetModuleId,
        newModuleTitle: params.newModuleTitle,
        folderId: params.folderId,
        isPublic: params.isPublic,
        customTerms: params.customTerms,
      );
}

class GetCourseReviewsUseCase
    implements UseCase<CourseReviewsListEntity, String> {
  const GetCourseReviewsUseCase(this._repository);
  final CoursesRepository _repository;

  @override
  Future<Result<CourseReviewsListEntity>> call(String courseId) =>
      _repository.getCourseReviews(courseId);
}
