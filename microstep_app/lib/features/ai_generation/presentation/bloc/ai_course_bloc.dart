import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../../courses/domain/entities/course_entities.dart';
import '../../../courses/domain/usecases/courses_usecases.dart';
import '../../domain/entities/ai_course_entities.dart';
import '../../domain/usecases/ai_course_usecases.dart';
import 'ai_course_event.dart';
import 'ai_course_state.dart';

class AiCourseBloc extends Bloc<AiCourseEvent, AiCourseState> {
  AiCourseBloc({
    required GetAiConfigUseCase getAiConfig,
    required GenerateAiCourseUseCase generateAiCourse,
    required CreateCourseUseCase createCourse,
  })  : _getAiConfig = getAiConfig,
        _generateAiCourse = generateAiCourse,
        _createCourse = createCourse,
        super(const AiCourseState()) {
    on<AiCourseConfigRequested>(_onConfigRequested);
    on<AiCourseGenerationRequested>(_onGenerationRequested);
    on<AiCourseStepTicked>(_onStepTicked);
    on<AiCourseDraftEdited>(_onDraftEdited);
    on<AiCourseDraftPublishRequested>(_onPublishRequested);
  }

  final GetAiConfigUseCase _getAiConfig;
  final GenerateAiCourseUseCase _generateAiCourse;
  final CreateCourseUseCase _createCourse;
  Timer? _stepTimer;

  Future<void> _onConfigRequested(
    AiCourseConfigRequested event,
    Emitter<AiCourseState> emit,
  ) async {
    final res = await _getAiConfig(const NoParams());
    res.fold(
      onFailure: (_) {},
      onSuccess: (config) => emit(state.copyWith(config: config)),
    );
  }

  Future<void> _onGenerationRequested(
    AiCourseGenerationRequested event,
    Emitter<AiCourseState> emit,
  ) async {
    _stepTimer?.cancel();
    emit(
      state.copyWith(
        status: AiCourseStatus.generating,
        currentStepIndex: 0,
        clearError: true,
      ),
    );

    // Advance stepwise UI indicator («Составляем план…» -> «Пишем уроки 1–5…»)
    // while waiting 5–15s for FastAPI + LLM structured output.
    _stepTimer = Timer(const Duration(seconds: 3), () {
      if (!isClosed && state.status == AiCourseStatus.generating) {
        add(const AiCourseStepTicked(1));
      }
    });

    final res = await _generateAiCourse(
      AiCourseGenerateParams(
        topic: event.topic,
        difficulty: event.difficulty,
        language: event.language,
        lessonsCount: event.lessonsCount,
        extraPrompt: event.extraPrompt,
        sourceNotes: event.sourceNotes,
        fileBytes: event.fileBytes,
        fileName: event.fileName,
      ),
    );
    _stepTimer?.cancel();

    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: AiCourseStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (generated) => emit(
        state.copyWith(
          status: AiCourseStatus.previewReady,
          currentStepIndex: state.config.statusSteps.length - 1,
          draft: generated.draft,
          coinsCharged: generated.coinsCharged,
          remainingCoinsBalance: generated.remainingCoinsBalance,
          clearError: true,
        ),
      ),
    );
  }

  void _onStepTicked(
    AiCourseStepTicked event,
    Emitter<AiCourseState> emit,
  ) {
    if (state.status == AiCourseStatus.generating) {
      emit(state.copyWith(currentStepIndex: event.stepIndex));
    }
  }

  void _onDraftEdited(
    AiCourseDraftEdited event,
    Emitter<AiCourseState> emit,
  ) {
    final currentDraft = state.draft;
    if (currentDraft == null) return;

    var updatedLessons = currentDraft.lessons;
    if (event.lessonIndex != null &&
        event.updatedLesson != null &&
        event.lessonIndex! >= 0 &&
        event.lessonIndex! < updatedLessons.length) {
      updatedLessons = [...updatedLessons];
      updatedLessons[event.lessonIndex!] = event.updatedLesson!;
    }

    emit(
      state.copyWith(
        isPublic: event.isPublic ?? state.isPublic,
        draft: currentDraft.copyWith(
          title: event.title,
          description: event.description,
          lessons: updatedLessons,
        ),
      ),
    );
  }

  Future<void> _onPublishRequested(
    AiCourseDraftPublishRequested event,
    Emitter<AiCourseState> emit,
  ) async {
    final currentDraft = state.draft;
    if (currentDraft == null) return;

    emit(state.copyWith(status: AiCourseStatus.publishing, clearError: true));
    final res = await _createCourse(
      CourseDraftInput(
        title: currentDraft.title,
        description: currentDraft.description,
        category: currentDraft.category,
        tags: currentDraft.tags,
        difficulty: currentDraft.difficulty,
        isPublic: state.isPublic,
        priceCoins: 0,
        isAiGenerated: true,
        lessons: currentDraft.lessons,
      ),
    );

    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: AiCourseStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (course) => emit(
        state.copyWith(
          status: AiCourseStatus.published,
          publishedCourse: course,
          clearError: true,
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    _stepTimer?.cancel();
    return super.close();
  }
}
