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

final class LessonPlayerEmpty extends LessonPlayerState {
  const LessonPlayerEmpty({
    required this.lesson,
    this.courseTitle = '',
    this.nextLesson,
  });

  final LessonEntity lesson;
  final String courseTitle;
  final LessonSummaryEntity? nextLesson;

  @override
  List<Object?> get props => [lesson, courseTitle, nextLesson];
}

final class LessonPlayerInProgress extends LessonPlayerState {
  const LessonPlayerInProgress({
    required this.lesson,
    this.courseTitle = '',
    this.courseLessons = const [],
    this.phase = LessonStudyPhase.theory,
    this.currentQuizIndex = 0,
    this.isCurrentQuestionChecked = false,
    this.isReferenceAnswerRevealed = false,
    this.isLastAnswerCorrect,
    this.lastMatchedPairIndices = const {},
    this.score = 0,
    this.mistakes = const [],
  });

  final LessonEntity lesson;
  final String courseTitle;
  final List<LessonSummaryEntity> courseLessons;
  final LessonStudyPhase phase;
  final int currentQuizIndex;
  final bool isCurrentQuestionChecked;
  final bool isReferenceAnswerRevealed;
  final bool? isLastAnswerCorrect;
  final Map<int, int> lastMatchedPairIndices;
  final int score;
  final List<LessonMistakeInputEntity> mistakes;

  bool get hasQuizzes => lesson.quizzes.isNotEmpty;

  bool get hasTheoryStep => lesson.hasTheoryContent || lesson.quizzes.isEmpty;

  int get totalSteps => (hasTheoryStep ? 1 : 0) + lesson.quizzes.length;

  int get currentStep {
    if (phase == LessonStudyPhase.theory) return 1;
    final offset = hasTheoryStep ? 1 : 0;
    return (offset + currentQuizIndex + 1).clamp(1, totalSteps > 0 ? totalSteps : 1);
  }

  int? get lessonPositionInCourse {
    if (courseLessons.isEmpty) return null;
    final sorted = [...courseLessons]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    final idx = sorted.indexWhere((l) => l.id == lesson.id);
    return idx >= 0 ? idx + 1 : null;
  }

  int? get totalCourseLessons =>
      courseLessons.isEmpty ? null : courseLessons.length;

  QuizQuestionEntity? get currentQuestion =>
      (currentQuizIndex >= 0 && currentQuizIndex < lesson.quizzes.length)
          ? lesson.quizzes[currentQuizIndex]
          : null;

  bool get isLastQuestion => currentQuizIndex >= lesson.quizzes.length - 1;

  LessonPlayerInProgress copyWith({
    LessonStudyPhase? phase,
    int? currentQuizIndex,
    bool? isCurrentQuestionChecked,
    bool? isReferenceAnswerRevealed,
    bool? isLastAnswerCorrect,
    Map<int, int>? lastMatchedPairIndices,
    bool clearAnswerFeedback = false,
    int? score,
    List<LessonMistakeInputEntity>? mistakes,
  }) {
    return LessonPlayerInProgress(
      lesson: lesson,
      courseTitle: courseTitle,
      courseLessons: courseLessons,
      phase: phase ?? this.phase,
      currentQuizIndex: currentQuizIndex ?? this.currentQuizIndex,
      isCurrentQuestionChecked:
          isCurrentQuestionChecked ?? this.isCurrentQuestionChecked,
      isReferenceAnswerRevealed: clearAnswerFeedback
          ? false
          : (isReferenceAnswerRevealed ?? this.isReferenceAnswerRevealed),
      isLastAnswerCorrect: clearAnswerFeedback
          ? null
          : (isLastAnswerCorrect ?? this.isLastAnswerCorrect),
      lastMatchedPairIndices: clearAnswerFeedback
          ? const {}
          : (lastMatchedPairIndices ?? this.lastMatchedPairIndices),
      score: score ?? this.score,
      mistakes: mistakes ?? this.mistakes,
    );
  }

  @override
  List<Object?> get props => [
        lesson,
        courseTitle,
        courseLessons,
        phase,
        currentQuizIndex,
        isCurrentQuestionChecked,
        isReferenceAnswerRevealed,
        isLastAnswerCorrect,
        lastMatchedPairIndices,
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
    this.courseTitle = '',
    this.courseLessons = const [],
    this.nextLesson,
    this.elapsedSeconds = 60,
    this.mistakesCount = 0,
    this.isExportingTerms = false,
    this.exportedModule,
    this.exportError,
  });

  final LessonEntity lesson;
  final LessonCompletionResultEntity result;
  final int score;
  final int maxScore;
  final String courseTitle;
  final List<LessonSummaryEntity> courseLessons;
  final LessonSummaryEntity? nextLesson;
  final int elapsedSeconds;
  final int mistakesCount;
  final bool isExportingTerms;
  final ExportedTermsModuleEntity? exportedModule;
  final String? exportError;

  bool get canExportTermsToQuizlet => lesson.effectiveKeyTerms.isNotEmpty;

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
      courseTitle: courseTitle,
      courseLessons: courseLessons,
      nextLesson: nextLesson,
      elapsedSeconds: elapsedSeconds,
      mistakesCount: mistakesCount,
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
        courseTitle,
        courseLessons,
        nextLesson,
        elapsedSeconds,
        mistakesCount,
        isExportingTerms,
        exportedModule,
        exportError,
      ];
}
