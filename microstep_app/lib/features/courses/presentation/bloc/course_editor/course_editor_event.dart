import 'package:equatable/equatable.dart';

import '../../../domain/entities/lesson_entities.dart';

sealed class CourseEditorEvent extends Equatable {
  const CourseEditorEvent();

  @override
  List<Object?> get props => const [];
}

final class CourseEditorMetadataUpdated extends CourseEditorEvent {
  const CourseEditorMetadataUpdated({
    this.title,
    this.description,
    this.coverUrl,
    this.category,
    this.tags,
    this.difficulty,
    this.isPublic,
    this.priceCoins,
  });

  final String? title;
  final String? description;
  final String? coverUrl;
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
        category,
        tags,
        difficulty,
        isPublic,
        priceCoins,
      ];
}

final class CourseEditorLessonAdded extends CourseEditorEvent {
  const CourseEditorLessonAdded(this.lesson);
  final LessonDraftInput lesson;

  @override
  List<Object?> get props => [lesson];
}

final class CourseEditorLessonUpdated extends CourseEditorEvent {
  const CourseEditorLessonUpdated({required this.index, required this.lesson});
  final int index;
  final LessonDraftInput lesson;

  @override
  List<Object?> get props => [index, lesson];
}

final class CourseEditorLessonRemoved extends CourseEditorEvent {
  const CourseEditorLessonRemoved(this.index);
  final int index;

  @override
  List<Object?> get props => [index];
}

final class CourseEditorSubmitted extends CourseEditorEvent {
  const CourseEditorSubmitted();
}
