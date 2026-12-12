import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../courses/domain/entities/lesson_entities.dart';

sealed class AiCourseEvent extends Equatable {
  const AiCourseEvent();

  @override
  List<Object?> get props => const [];
}

final class AiCourseConfigRequested extends AiCourseEvent {
  const AiCourseConfigRequested();
}

final class AiCourseGenerationRequested extends AiCourseEvent {
  const AiCourseGenerationRequested({
    required this.topic,
    this.difficulty = 'beginner',
    this.language = 'ru',
    this.lessonsCount = 5,
    this.extraPrompt = '',
    this.sourceNotes = '',
    this.fileBytes,
    this.fileName,
  });

  final String topic;
  final String difficulty;
  final String language;
  final int lessonsCount;
  final String extraPrompt;
  final String sourceNotes;
  final Uint8List? fileBytes;
  final String? fileName;

  @override
  List<Object?> get props => [
        topic,
        difficulty,
        language,
        lessonsCount,
        extraPrompt,
        sourceNotes,
        fileBytes,
        fileName,
      ];
}

final class AiCourseStepTicked extends AiCourseEvent {
  const AiCourseStepTicked(this.stepIndex);
  final int stepIndex;

  @override
  List<Object?> get props => [stepIndex];
}

final class AiCourseDraftEdited extends AiCourseEvent {
  const AiCourseDraftEdited({
    this.title,
    this.description,
    this.isPublic,
    this.lessonIndex,
    this.updatedLesson,
  });

  final String? title;
  final String? description;
  final bool? isPublic;
  final int? lessonIndex;
  final LessonDraftInput? updatedLesson;

  @override
  List<Object?> get props => [
        title,
        description,
        isPublic,
        lessonIndex,
        updatedLesson,
      ];
}

final class AiCourseDraftPublishRequested extends AiCourseEvent {
  const AiCourseDraftPublishRequested();
}
