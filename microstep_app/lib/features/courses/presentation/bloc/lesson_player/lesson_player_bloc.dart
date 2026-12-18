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
    on<LessonSelfCheckAnswerRevealed>(_onSelfCheckAnswerRevealed);
    on<LessonQuizAnswerSubmitted>(_onQuizAnswerSubmitted);
    on<LessonNextQuestionPressed>(_onNextQuestionPressed);
    on<LessonOverrideAnswerCorrectPressed>(_onOverrideAnswerCorrect);
    on<LessonFinishRequested>(_onFinishRequested);
    on<LessonSaveTermsToCardsRequested>(_onSaveTermsToCards);
  }

  final CoursesRepository _repository;
  DateTime _lessonOpenedAt = DateTime.now();
  String _cachedCourseId = '';
  String _cachedCourseTitle = '';
  List<LessonSummaryEntity> _cachedCourseLessons = const [];

  LessonSummaryEntity? _resolveNextLesson(
    List<LessonSummaryEntity> lessons,
    String currentLessonId,
  ) {
    if (lessons.isEmpty) return null;
    final sorted = [...lessons]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    final currentIdx = sorted.indexWhere((l) => l.id == currentLessonId);
    if (currentIdx >= 0 && currentIdx + 1 < sorted.length) {
      return sorted[currentIdx + 1];
    }
    for (final item in sorted) {
      if (item.id != currentLessonId && !item.isCompleted) {
        return item;
      }
    }
    return null;
  }

  Future<void> _onStarted(
    LessonPlayerStarted event,
    Emitter<LessonPlayerState> emit,
  ) async {
    emit(const LessonPlayerLoading());

    if (event.courseId != _cachedCourseId) {
      _cachedCourseId = event.courseId;
      _cachedCourseTitle = event.courseTitle ?? '';
      _cachedCourseLessons = event.courseLessons ?? const [];
    } else {
      if (event.courseTitle != null && event.courseTitle!.isNotEmpty) {
        _cachedCourseTitle = event.courseTitle!;
      }
      if (event.courseLessons != null && event.courseLessons!.isNotEmpty) {
        _cachedCourseLessons = event.courseLessons!;
      }
    }

    final res = await _repository.getLesson(
      courseId: event.courseId,
      lessonId: event.lessonId,
    );

    if (res.isFailure) {
      emit(LessonPlayerError(res.failureOrNull!.message));
      return;
    }

    final lesson = res.dataOrNull!;
    if (_cachedCourseLessons.isEmpty && event.fetchCourseContextIfMissing) {
      try {
        final detailRes = await _repository.getCourseDetail(event.courseId);
        detailRes.fold(
          onFailure: (_) {},
          onSuccess: (detail) {
            if (_cachedCourseTitle.isEmpty) {
              _cachedCourseTitle = detail.title;
            }
            _cachedCourseLessons = detail.lessons;
          },
        );
      } catch (_) {}
    }

    _lessonOpenedAt = DateTime.now();

    if (!lesson.hasTheoryContent && lesson.quizzes.isEmpty) {
      emit(
        LessonPlayerEmpty(
          lesson: lesson,
          courseTitle: _cachedCourseTitle,
          nextLesson: _resolveNextLesson(_cachedCourseLessons, lesson.id),
        ),
      );
      return;
    }

    final initialPhase = lesson.hasTheoryContent
        ? LessonStudyPhase.theory
        : LessonStudyPhase.quiz;

    emit(
      LessonPlayerInProgress(
        lesson: lesson,
        courseTitle: _cachedCourseTitle,
        courseLessons: _cachedCourseLessons,
        phase: initialPhase,
      ),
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

  void _onSelfCheckAnswerRevealed(
    LessonSelfCheckAnswerRevealed event,
    Emitter<LessonPlayerState> emit,
  ) {
    final current = state;
    if (current is! LessonPlayerInProgress ||
        current.isCurrentQuestionChecked) {
      return;
    }
    emit(current.copyWith(isReferenceAnswerRevealed: true));
  }

  List<LessonMistakeInputEntity> _buildMistakesForQuestion(
    QuizQuestionEntity question,
    LessonQuizAnswerSubmitted event,
  ) {
    if (question.questionType == QuizQuestionType.matching) {
      final pairs = question.pairs;
      final rightOptions =
          pairs.map((p) => p.right.trim()).where((s) => s.isNotEmpty).toSet().toList();
      final mistakes = <LessonMistakeInputEntity>[];
      for (var i = 0; i < pairs.length; i++) {
        final chosenIdx = event.matchedPairIndices[i];
        final isPairOk = chosenIdx != null &&
            chosenIdx >= 0 &&
            chosenIdx < pairs.length &&
            pairs[i].right.trim() == pairs[chosenIdx].right.trim();
        if (!isPairOk) {
          final chosenText = (chosenIdx != null &&
                  chosenIdx >= 0 &&
                  chosenIdx < pairs.length)
              ? pairs[chosenIdx].right
              : '';
          mistakes.add(
            LessonMistakeInputEntity(
              prompt: '${question.question} — ${pairs[i].left}',
              correctAnswer: pairs[i].right,
              userAnswer: chosenText,
              options: rightOptions,
              explanation: question.explanation,
            ),
          );
        }
      }
      if (mistakes.isEmpty && pairs.isNotEmpty) {
        mistakes.add(
          LessonMistakeInputEntity(
            prompt: question.question,
            correctAnswer: question.readableCorrectAnswer(),
            explanation: question.explanation,
          ),
        );
      }
      return mistakes;
    }

    if (question.questionType == QuizQuestionType.selfCheck) {
      return [
        LessonMistakeInputEntity(
          prompt: question.question,
          correctAnswer: question.effectiveReferenceAnswer,
          userAnswer: event.typedText.trim(),
          options: const [],
          explanation: question.explanation,
        ),
      ];
    }

    var userAnswer = event.typedText.trim();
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

    final mistakeOptions =
        question.questionType == QuizQuestionType.multipleChoice &&
                question.correctOptionIndices.length > 1
            ? const <String>[]
            : question.options;

    return [
      LessonMistakeInputEntity(
        prompt: question.question,
        correctAnswer: question.readableCorrectAnswer(),
        userAnswer: userAnswer,
        options: mistakeOptions,
        explanation: question.explanation,
      ),
    ];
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
      matchedPairIndices: event.matchedPairIndices,
      selfCheckPassed: event.selfCheckPassed,
    );

    final updatedMistakes = [...current.mistakes];
    if (!isCorrect) {
      updatedMistakes.addAll(_buildMistakesForQuestion(question, event));
    }

    emit(
      current.copyWith(
        isCurrentQuestionChecked: true,
        isLastAnswerCorrect: isCorrect,
        lastMatchedPairIndices: event.matchedPairIndices,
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

  void _onOverrideAnswerCorrect(
    LessonOverrideAnswerCorrectPressed event,
    Emitter<LessonPlayerState> emit,
  ) {
    final current = state;
    if (current is! LessonPlayerInProgress ||
        !current.isCurrentQuestionChecked ||
        current.isLastAnswerCorrect != false) {
      return;
    }
    final question = current.currentQuestion;
    if (question == null) return;

    final updatedMistakes = [...current.mistakes];
    final idx = updatedMistakes.lastIndexWhere(
      (m) => m.prompt == question.question,
    );
    if (idx >= 0) {
      updatedMistakes.removeAt(idx);
    }

    final corrected = current.copyWith(
      isLastAnswerCorrect: true,
      score: current.score + 1,
      mistakes: updatedMistakes,
    );

    if (corrected.isLastQuestion) {
      emit(corrected);
      add(const LessonFinishRequested());
      return;
    }

    emit(
      corrected.copyWith(
        currentQuizIndex: corrected.currentQuizIndex + 1,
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
      onSuccess: (completion) {
        final updatedCourseLessons = current.courseLessons
            .map((l) => l.id == current.lesson.id
                ? l.copyWith(isCompleted: true)
                : l)
            .toList();
        _cachedCourseLessons = updatedCourseLessons;

        emit(
          LessonPlayerCompleted(
            lesson: current.lesson.copyWith(isCompleted: true),
            result: completion,
            score: current.score,
            maxScore: current.lesson.quizzes.length,
            courseTitle: current.courseTitle,
            courseLessons: updatedCourseLessons,
            nextLesson:
                _resolveNextLesson(updatedCourseLessons, current.lesson.id),
            elapsedSeconds: elapsedSeconds,
            mistakesCount: current.mistakes.length,
          ),
        );
      },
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
      customTerms: event.customTerms ??
          (current.lesson.keyTerms.isEmpty
              ? current.lesson.effectiveKeyTerms
              : null),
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
