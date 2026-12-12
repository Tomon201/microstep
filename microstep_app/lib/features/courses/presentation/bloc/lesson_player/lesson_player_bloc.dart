import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/lesson_entities.dart';
import '../../../domain/repositories/courses_repository.dart';
import 'lesson_player_event.dart';
import 'lesson_player_state.dart';

class LessonPlayerBloc extends Bloc<LessonPlayerEvent, LessonPlayerState> {
  LessonPlayerBloc({required CoursesRepository repository})
      : _repository = repository,
        super(const LessonPlayerLoading()) {
    on<LessonPlayerStarted>(_onStarted);
    on<LessonProceedToQuizPressed>(_onProceedToQuiz);
    on<LessonQuizAnswerSubmitted>(_onQuizAnswerSubmitted);
    on<LessonNextQuestionPressed>(_onNextQuestionPressed);
    on<LessonFinishRequested>(_onFinishRequested);
    on<LessonSaveTermsToCardsRequested>(_onSaveTermsToCards);
  }

  final CoursesRepository _repository;
  DateTime _lessonOpenedAt = DateTime.now();

  Future<void> _onStarted(
    LessonPlayerStarted event,
    Emitter<LessonPlayerState> emit,
  ) async {
    emit(const LessonPlayerLoading());
    final res = await _repository.getLesson(
      courseId: event.courseId,
      lessonId: event.lessonId,
    );
    res.fold(
      onFailure: (failure) => emit(LessonPlayerError(failure.message)),
      onSuccess: (lesson) {
        _lessonOpenedAt = DateTime.now();
        emit(LessonPlayerInProgress(lesson: lesson));
      },
    );
  }

  void _onProceedToQuiz(
    LessonProceedToQuizPressed event,
    Emitter<LessonPlayerState> emit,
  ) {
    final current = state;
    if (current is! LessonPlayerInProgress) return;
    if (!current.hasQuizzes) {
      add(const LessonFinishRequested());
      return;
    }
    emit(
      current.copyWith(
        phase: LessonStudyPhase.quiz,
        currentQuizIndex: 0,
        isCurrentQuestionChecked: false,
        clearAnswerFeedback: true,
      ),
    );
  }

  void _onQuizAnswerSubmitted(
    LessonQuizAnswerSubmitted event,
    Emitter<LessonPlayerState> emit,
  ) {
    final current = state;
    if (current is! LessonPlayerInProgress ||
        current.isCurrentQuestionChecked) {
      return;
    }
    final question = current.currentQuestion;
    if (question == null) return;

    final isCorrect = question.evaluateAnswer(
      selectedOptionIndex: event.selectedOptionIndex,
      selectedOptionIndices: event.selectedOptionIndices,
      typedText: event.typedText,
    );

    final updatedMistakes = [...current.mistakes];
    if (!isCorrect) {
      String userAnswer = event.typedText.trim();
      if (event.selectedOptionIndex != null &&
          event.selectedOptionIndex! >= 0 &&
          event.selectedOptionIndex! < question.options.length) {
        userAnswer = question.options[event.selectedOptionIndex!];
      } else if (event.selectedOptionIndices.isNotEmpty) {
        userAnswer = event.selectedOptionIndices
            .where((i) => i >= 0 && i < question.options.length)
            .map((i) => question.options[i])
            .join(', ');
      }

      updatedMistakes.add(
        LessonMistakeInputEntity(
          prompt: question.question,
          correctAnswer: question.readableCorrectAnswer(),
          userAnswer: userAnswer,
          options: question.options,
          explanation: question.explanation,
        ),
      );
    }

    emit(
      current.copyWith(
        isCurrentQuestionChecked: true,
        isLastAnswerCorrect: isCorrect,
        score: isCorrect ? current.score + 1 : current.score,
        mistakes: updatedMistakes,
      ),
    );
  }

  void _onNextQuestionPressed(
    LessonNextQuestionPressed event,
    Emitter<LessonPlayerState> emit,
  ) {
    final current = state;
    if (current is! LessonPlayerInProgress) return;

    if (current.isLastQuestion) {
      add(const LessonFinishRequested());
      return;
    }

    emit(
      current.copyWith(
        currentQuizIndex: current.currentQuizIndex + 1,
        isCurrentQuestionChecked: false,
        clearAnswerFeedback: true,
      ),
    );
  }

  Future<void> _onFinishRequested(
    LessonFinishRequested event,
    Emitter<LessonPlayerState> emit,
  ) async {
    final current = state;
    if (current is! LessonPlayerInProgress) return;

    emit(current.copyWith(phase: LessonStudyPhase.submitting));
    final elapsedSeconds = DateTime.now()
        .difference(_lessonOpenedAt)
        .inSeconds
        .clamp(1, 7200);

    final res = await _repository.completeLesson(
      courseId: current.lesson.courseId,
      lessonId: current.lesson.id,
      score: current.score,
      maxScore: current.lesson.quizzes.length,
      timeSpentSeconds: elapsedSeconds,
      mistakes: current.mistakes,
    );

    res.fold(
      onFailure: (failure) => emit(LessonPlayerError(failure.message)),
      onSuccess: (completion) => emit(
        LessonPlayerCompleted(
          lesson: current.lesson.copyWith(isCompleted: true),
          result: completion,
          score: current.score,
          maxScore: current.lesson.quizzes.length,
        ),
      ),
    );
  }

  Future<void> _onSaveTermsToCards(
    LessonSaveTermsToCardsRequested event,
    Emitter<LessonPlayerState> emit,
  ) async {
    final current = state;
    if (current is! LessonPlayerCompleted) return;

    emit(current.copyWith(isExportingTerms: true, clearExportError: true));
    final res = await _repository.saveLessonTermsToModule(
      courseId: current.lesson.courseId,
      lessonId: current.lesson.id,
      targetModuleId: event.targetModuleId,
      newModuleTitle: event.newModuleTitle ?? 'Термины: ${current.lesson.title}',
      folderId: event.folderId,
      isPublic: event.isPublic,
      customTerms: event.customTerms,
    );

    res.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          isExportingTerms: false,
          exportError: failure.message,
        ),
      ),
      onSuccess: (module) => emit(
        current.copyWith(
          isExportingTerms: false,
          exportedModule: module,
          clearExportError: true,
        ),
      ),
    );
  }
}
