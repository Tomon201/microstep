import 'package:equatable/equatable.dart';

import '../../../domain/entities/lesson_entities.dart';

sealed class LessonPlayerEvent extends Equatable {
  const LessonPlayerEvent();

  @override
  List<Object?> get props => const [];
}

final class LessonPlayerStarted extends LessonPlayerEvent {
  const LessonPlayerStarted({
    required this.courseId,
    required this.lessonId,
    this.courseTitle,
    this.courseLessons,
    this.fetchCourseContextIfMissing = false,
  });

  final String courseId;
  final String lessonId;
  final String? courseTitle;
  final List<LessonSummaryEntity>? courseLessons;
  final bool fetchCourseContextIfMissing;

  @override
  List<Object?> get props => [
        courseId,
        lessonId,
        courseTitle,
        courseLessons,
        fetchCourseContextIfMissing,
      ];
}

final class LessonProceedToQuizPressed extends LessonPlayerEvent {
  const LessonProceedToQuizPressed();
}

final class LessonSelfCheckAnswerRevealed extends LessonPlayerEvent {
  const LessonSelfCheckAnswerRevealed({this.typedText = ''});

  final String typedText;

  @override
  List<Object?> get props => [typedText];
}

final class LessonQuizAnswerSubmitted extends LessonPlayerEvent {
  const LessonQuizAnswerSubmitted({
    this.selectedOptionIndex,
    this.selectedOptionIndices = const [],
    this.typedText = '',
    this.matchedPairIndices = const {},
    this.selfCheckPassed,
  });

  final int? selectedOptionIndex;
  final List<int> selectedOptionIndices;
  final String typedText;
  final Map<int, int> matchedPairIndices;
  final bool? selfCheckPassed;

  @override
  List<Object?> get props => [
        selectedOptionIndex,
        selectedOptionIndices,
        typedText,
        matchedPairIndices,
        selfCheckPassed,
      ];
}

final class LessonNextQuestionPressed extends LessonPlayerEvent {
  const LessonNextQuestionPressed();
}

final class LessonOverrideAnswerCorrectPressed extends LessonPlayerEvent {
  const LessonOverrideAnswerCorrectPressed();
}

final class LessonFinishRequested extends LessonPlayerEvent {
  const LessonFinishRequested();
}

/// v9 Stepik x Quizlet button: «Сохранить термины из урока в карточки».
final class LessonSaveTermsToCardsRequested extends LessonPlayerEvent {
  const LessonSaveTermsToCardsRequested({
    this.targetModuleId,
    this.newModuleTitle,
    this.folderId,
    this.isPublic = false,
    this.customTerms,
  });

  final String? targetModuleId;
  final String? newModuleTitle;
  final String? folderId;
  final bool isPublic;
  final List<LessonKeyTermEntity>? customTerms;

  @override
  List<Object?> get props => [
        targetModuleId,
        newModuleTitle,
        folderId,
        isPublic,
        customTerms,
      ];
}
