import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/course_entities.dart';
import '../entities/lesson_entities.dart';
import '../repositories/courses_repository.dart';

final class LoadCourseForEditParams extends Equatable {
  const LoadCourseForEditParams({
    required this.courseId,
    required this.fallbackModuleTitle,
  });

  final String courseId;

  /// Title of the synthetic module that receives lessons without a module.
  final String fallbackModuleTitle;

  @override
  List<Object?> get props => [courseId, fallbackModuleTitle];
}

/// Loads a persisted course with full lessons and groups them by module so
/// that the course builder can edit it.
class LoadCourseForEditUseCase
    implements UseCase<CourseEditSnapshot, LoadCourseForEditParams> {
  const LoadCourseForEditUseCase(this._repository);

  final CoursesRepository _repository;

  @override
  Future<Result<CourseEditSnapshot>> call(LoadCourseForEditParams params) async {
    final detailResult = await _repository.getCourseDetail(params.courseId);
    final course = detailResult.dataOrNull;
    if (course == null) {
      return Err(detailResult.failureOrNull ?? const ServerFailure('Unknown'));
    }

    final summaries = [...course.lessons]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    final lessonResults = await Future.wait(
      summaries.map(
        (s) => _repository.getLesson(courseId: course.id, lessonId: s.id),
      ),
    );
    final lessons = <LessonEntity>[];
    for (final r in lessonResults) {
      final lesson = r.dataOrNull;
      if (lesson == null) {
        return Err(r.failureOrNull ?? const ServerFailure('Unknown'));
      }
      lessons.add(lesson);
    }

    final sortedModules = [...course.modules]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    final moduleIds = sortedModules.map((m) => m.id).toSet();

    final modules = <CourseModuleDraft>[];
    final orphans = lessons
        .where((l) => l.moduleId == null || !moduleIds.contains(l.moduleId))
        .map(LessonDraftInput.fromLesson)
        .toList();
    if (orphans.isNotEmpty) {
      modules.add(
        CourseModuleDraft(title: params.fallbackModuleTitle, lessons: orphans),
      );
    }
    for (final m in sortedModules) {
      modules.add(
        CourseModuleDraft(
          id: m.id,
          title: m.title,
          lessons: lessons
              .where((l) => l.moduleId == m.id)
              .map(LessonDraftInput.fromLesson)
              .toList(),
        ),
      );
    }
    return Success(CourseEditSnapshot(course: course, modules: modules));
  }
}

final class SaveCourseParams extends Equatable {
  const SaveCourseParams({
    required this.draft,
    this.courseId,
    this.original,
  });

  final CourseDraftInput draft;

  /// Null → create a new course; otherwise reconcile with the server.
  final String? courseId;
  final CourseEditSnapshot? original;

  @override
  List<Object?> get props => [draft, courseId, original];
}

/// Creates a course (nested modules in one request) or reconciles edits of an
/// existing one: PATCH course → delete/create/update lessons → PUT structure.
class SaveCourseUseCase
    implements UseCase<CourseDetailEntity, SaveCourseParams> {
  const SaveCourseUseCase(this._repository);

  final CoursesRepository _repository;

  @override
  Future<Result<CourseDetailEntity>> call(SaveCourseParams params) async {
    final courseId = params.courseId;
    if (courseId == null) return _repository.createCourse(params.draft);

    final draft = params.draft;
    final patch = await _repository.updateCourse(
      courseId,
      title: draft.title,
      description: draft.description,
      coverUrl: draft.coverUrl,
      category: draft.category,
      tags: draft.tags,
      difficulty: draft.difficulty,
      isPublic: draft.isPublic,
      isDraft: draft.isDraft,
      priceCoins: draft.priceCoins,
    );
    if (patch.isFailure) {
      return Err(patch.failureOrNull ?? const ServerFailure('Unknown'));
    }

    final originalLessons = <String, LessonDraftInput>{
      for (final m in params.original?.modules ?? const <CourseModuleDraft>[])
        for (final l in m.lessons)
          if (l.id != null) l.id!: l,
    };
    final keptIds = <String>{
      for (final m in draft.modules)
        for (final l in m.lessons)
          if (l.id != null) l.id!,
    };

    for (final id in originalLessons.keys.where((id) => !keptIds.contains(id))) {
      final res = await _repository.deleteLesson(
        courseId: courseId,
        lessonId: id,
      );
      if (res.isFailure) {
        return Err(res.failureOrNull ?? const ServerFailure('Unknown'));
      }
    }

    final syncedModules = <CourseModuleDraft>[];
    for (final module in draft.modules) {
      final syncedLessons = <LessonDraftInput>[];
      for (final lesson in module.lessons) {
        final id = lesson.id;
        if (id == null) {
          final created = await _repository.createLesson(
            courseId: courseId,
            draft: lesson,
          );
          final entity = created.dataOrNull;
          if (entity == null) {
            return Err(created.failureOrNull ?? const ServerFailure('Unknown'));
          }
          syncedLessons.add(LessonDraftInput.fromLesson(entity));
          continue;
        }
        final before = originalLessons[id];
        if (before == null || !_sameContent(before, lesson)) {
          final updated = await _repository.updateLesson(
            courseId: courseId,
            lessonId: id,
            draft: lesson,
          );
          if (updated.isFailure) {
            return Err(updated.failureOrNull ?? const ServerFailure('Unknown'));
          }
        }
        syncedLessons.add(lesson);
      }
      syncedModules.add(module.copyWith(lessons: syncedLessons));
    }

    return _repository.updateCourseStructure(courseId, modules: syncedModules);
  }

  bool _sameContent(LessonDraftInput a, LessonDraftInput b) =>
      a.copyWith(orderIndex: 0) == b.copyWith(orderIndex: 0);
}
