import 'package:equatable/equatable.dart';

import '../../../domain/entities/lesson_entities.dart';

enum LessonStudyPhase { theory, quiz, submitting }

sealed class LessonPlayerState extends Equatable {
  const LessonPlayerState();

  @override
  List<Object?> get props => const [];
}

final class LessonPlayerLoading extends LessonPlayerState {
  const LessonPlayerLoading();
}

final class LessonPlayerError extends LessonPlayerState {
  const LessonPlayerError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class LessonPlayerInProgress extends LessonPlayerState {
  const LessonPlayerInProgress({
    required this.lesson,
    this.phase = LessonStudyPhase.theory,
    this.currentQuizIndex = 0,
    this.isCurrentQuestionChecked = false,
    this.isLastAnswerCorrect,
    this.score = 0,
    this.mistakes = const [],
  });

  final LessonEntity lesson;
  final LessonStudyPhase phase;
  final int currentQuizIndex;
  final bool isCurrentQuestionChecked;
  final bool? isLastAnswerCorrect;
  final int score;
  final List<LessonMistakeInputEntity> mistakes;

  bool get hasQuizzes => lesson.quizzes.isNotEmpty;

  QuizQuestionEntity? get currentQuestion =>
      (currentQuizIndex >= 0 && currentQuizIndex < lesson.quizzes.length)
          ? lesson.quizzes[currentQuizIndex]
          : null;

  bool get isLastQuestion => currentQuizIndex >= lesson.quizzes.length - 1;

  LessonPlayerInProgress copyWith({
    LessonStudyPhase? phase,
    int? currentQuizIndex,
    bool? isCurrentQuestionChecked,
    bool? isLastAnswerCorrect,
    bool clearAnswerFeedback = false,
    int? score,
    List<LessonMistakeInputEntity>? mistakes,
  }) {
    return LessonPlayerInProgress(
      lesson: lesson,
      phase: phase ?? this.phase,
      currentQuizIndex: currentQuizIndex ?? this.currentQuizIndex,
      isCurrentQuestionChecked:
          isCurrentQuestionChecked ?? this.isCurrentQuestionChecked,
      isLastAnswerCorrect: clearAnswerFeedback
          ? null
          : (isLastAnswerCorrect ?? this.isLastAnswerCorrect),
      score: score ?? this.score,
      mistakes: mistakes ?? this.mistakes,
    );
  }

  @override
  List<Object?> get props => [
        lesson,
        phase,
        currentQuizIndex,
        isCurrentQuestionChecked,
        isLastAnswerCorrect,
        score,
        mistakes,
      ];
}

final class LessonPlayerCompleted extends LessonPlayerState {
  const LessonPlayerCompleted({
    required this.lesson,
    required this.result,
    required this.score,
    required this.maxScore,
    this.isExportingTerms = false,
    this.exportedModule,
    this.exportError,
  });

  final LessonEntity lesson;
  final LessonCompletionResultEntity result;
  final int score;
  final int maxScore;
  final bool isExportingTerms;
  final ExportedTermsModuleEntity? exportedModule;
  final String? exportError;

  bool get canExportTermsToQuizlet => lesson.keyTerms.isNotEmpty;

  LessonPlayerCompleted copyWith({
    bool? isExportingTerms,
    ExportedTermsModuleEntity? exportedModule,
    String? exportError,
    bool clearExportError = false,
  }) {
    return LessonPlayerCompleted(
      lesson: lesson,
      result: result,
      score: score,
      maxScore: maxScore,
      isExportingTerms: isExportingTerms ?? this.isExportingTerms,
      exportedModule: exportedModule ?? this.exportedModule,
      exportError:
          clearExportError ? null : (exportError ?? this.exportError),
    );
  }

  @override
  List<Object?> get props => [
        lesson,
        result,
        score,
        maxScore,
        isExportingTerms,
        exportedModule,
        exportError,
      ];
}
