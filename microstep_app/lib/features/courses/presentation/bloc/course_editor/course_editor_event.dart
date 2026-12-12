import 'package:equatable/equatable.dart';

import '../../../domain/entities/lesson_entities.dart';

sealed class CourseEditorEvent extends Equatable {
  const CourseEditorEvent();

  @override
  List<Object?> get props => const [];
}

/// Opens the builder: loads the course when [courseId] is set, otherwise
/// starts from an empty course.
final class CourseEditorStarted extends CourseEditorEvent {
  const CourseEditorStarted({this.courseId, this.fallbackModuleTitle = ''});

  final String? courseId;
  final String fallbackModuleTitle;

  @override
  List<Object?> get props => [courseId, fallbackModuleTitle];
}

final class CourseEditorMetadataUpdated extends CourseEditorEvent {
  const CourseEditorMetadataUpdated({
    this.title,
    this.description,
    this.coverUrl,
    this.clearCover = false,
    this.category,
    this.tags,
    this.difficulty,
    this.isPublic,
    this.priceCoins,
  });

  final String? title;
  final String? description;
  final String? coverUrl;
  final bool clearCover;
  final String? category;
  final List<String>? tags;
  final String? difficulty;
  final bool? isPublic;
  final int? priceCoins;

  @override
  List<Object?> get props => [
        title,
        description,
        coverUrl,
        clearCover,
        category,
        tags,
        difficulty,
        isPublic,
        priceCoins,
      ];
}

final class CourseEditorModuleAdded extends CourseEditorEvent {
  const CourseEditorModuleAdded(this.title);
  final String title;

  @override
  List<Object?> get props => [title];
}

final class CourseEditorModuleRenamed extends CourseEditorEvent {
  const CourseEditorModuleRenamed({required this.index, required this.title});
  final int index;
  final String title;

  @override
  List<Object?> get props => [index, title];
}

final class CourseEditorModuleRemoved extends CourseEditorEvent {
  const CourseEditorModuleRemoved(this.index);
  final int index;

  @override
  List<Object?> get props => [index];
}

/// Moves module [oldIndex] to [newIndex] (already adjusted for removal).
final class CourseEditorModuleReordered extends CourseEditorEvent {
  const CourseEditorModuleReordered({
    required this.oldIndex,
    required this.newIndex,
  });
  final int oldIndex;
  final int newIndex;

  @override
  List<Object?> get props => [oldIndex, newIndex];
}

final class CourseEditorLessonAdded extends CourseEditorEvent {
  const CourseEditorLessonAdded({
    required this.moduleIndex,
    required this.lesson,
  });
  final int moduleIndex;
  final LessonDraftInput lesson;

  @override
  List<Object?> get props => [moduleIndex, lesson];
}

final class CourseEditorLessonUpdated extends CourseEditorEvent {
  const CourseEditorLessonUpdated({
    required this.moduleIndex,
    required this.lessonIndex,
    required this.lesson,
  });
  final int moduleIndex;
  final int lessonIndex;
  final LessonDraftInput lesson;

  @override
  List<Object?> get props => [moduleIndex, lessonIndex, lesson];
}

final class CourseEditorLessonRemoved extends CourseEditorEvent {
  const CourseEditorLessonRemoved({
    required this.moduleIndex,
    required this.lessonIndex,
  });
  final int moduleIndex;
  final int lessonIndex;

  @override
  List<Object?> get props => [moduleIndex, lessonIndex];
}

final class CourseEditorLessonReordered extends CourseEditorEvent {
  const CourseEditorLessonReordered({
    required this.moduleIndex,
    required this.oldIndex,
    required this.newIndex,
  });
  final int moduleIndex;
  final int oldIndex;
  final int newIndex;

  @override
  List<Object?> get props => [moduleIndex, oldIndex, newIndex];
}

final class CourseEditorLessonMovedToModule extends CourseEditorEvent {
  const CourseEditorLessonMovedToModule({
    required this.fromModuleIndex,
    required this.lessonIndex,
    required this.toModuleIndex,
  });
  final int fromModuleIndex;
  final int lessonIndex;
  final int toModuleIndex;

  @override
  List<Object?> get props => [fromModuleIndex, lessonIndex, toModuleIndex];
}

/// Saves the course: `asDraft` keeps it hidden (`is_draft = true`), otherwise
/// the course is published.
final class CourseEditorSubmitted extends CourseEditorEvent {
  const CourseEditorSubmitted({required this.asDraft});
  final bool asDraft;

  @override
  List<Object?> get props => [asDraft];
}