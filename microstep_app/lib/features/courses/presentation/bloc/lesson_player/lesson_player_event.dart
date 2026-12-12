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
  });

  final String courseId;
  final String lessonId;

  @override
  List<Object?> get props => [courseId, lessonId];
}

final class LessonProceedToQuizPressed extends LessonPlayerEvent {
  const LessonProceedToQuizPressed();
}

final class LessonQuizAnswerSubmitted extends LessonPlayerEvent {
  const LessonQuizAnswerSubmitted({
    this.selectedOptionIndex,
    this.selectedOptionIndices = const [],
    this.typedText = '',
  });

  final int? selectedOptionIndex;
  final List<int> selectedOptionIndices;
  final String typedText;

  @override
  List<Object?> get props => [
        selectedOptionIndex,
        selectedOptionIndices,
        typedText,
      ];
}

final class LessonNextQuestionPressed extends LessonPlayerEvent {
  const LessonNextQuestionPressed();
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
