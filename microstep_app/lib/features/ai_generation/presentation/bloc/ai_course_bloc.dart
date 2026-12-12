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
    on<AiCourseProgressTicked>(_onProgressTicked);
    on<AiCourseSaveRetryRequested>(_onSaveRetryRequested);
    on<AiCourseErrorDismissed>(
      (event, emit) => emit(
        state.copyWith(status: AiCourseStatus.idle, clearError: true),
      ),
    );
  }

  final GetAiConfigUseCase _getAiConfig;
  final GenerateAiCourseUseCase _generateAiCourse;
  final CreateCourseUseCase _createCourse;
  Timer? _progressTimer;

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

  void _startProgress() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(milliseconds: 600), (_) {
      if (!isClosed) add(const AiCourseProgressTicked());
    });
  }

  void _stopProgress() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  /// Asymptotic fake progress: fast at first, never reaches 100% on its own.
  void _onProgressTicked(
    AiCourseProgressTicked event,
    Emitter<AiCourseState> emit,
  ) {
    if (state.status != AiCourseStatus.generating) return;
    final next = state.progress + (0.94 - state.progress) * 0.045;
    emit(state.copyWith(progress: next));
  }

  Future<void> _onGenerationRequested(
    AiCourseGenerationRequested event,
    Emitter<AiCourseState> emit,
  ) async {
    if (state.isBusy) return;

    if (event.coinsBalance < state.config.costCoins) {
      emit(
        state.copyWith(
          status: AiCourseStatus.error,
          errorKind: AiCourseErrorKind.insufficientCoins,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: AiCourseStatus.generating,
        progress: 0.02,
        category: event.category,
        clearError: true,
      ),
    );
    _startProgress();

    final res = await _generateAiCourse(
      AiCourseGenerateParams(
        topic: event.topic,
        difficulty: event.difficulty,
        language: event.language,
        lessonsCount: event.lessonsCount,
        learningGoals: event.learningGoals,
        extraPrompt: event.extraPrompt,
        fileBytes: event.fileBytes,
        fileName: event.fileName,
      ),
    );
    _stopProgress();

    await res.fold<Future<void>>(
      onFailure: (failure) async => emit(
        state.copyWith(
          status: AiCourseStatus.error,
          errorKind: AiCourseErrorKind.generation,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (generated) async {
        emit(
          state.copyWith(
            status: AiCourseStatus.saving,
            progress: 0.97,
            draft: generated.draft,
            coinsCharged: generated.coinsCharged,
            remainingCoinsBalance: generated.remainingCoinsBalance,
            clearError: true,
          ),
        );
        await _saveDraft(emit);
      },
    );
  }

  Future<void> _onSaveRetryRequested(
    AiCourseSaveRetryRequested event,
    Emitter<AiCourseState> emit,
  ) async {
    if (state.draft == null || state.isBusy) return;
    emit(
      state.copyWith(
        status: AiCourseStatus.saving,
        progress: 0.97,
        clearError: true,
      ),
    );
    await _saveDraft(emit);
  }

  /// Persists the generated draft as a private course and finishes the flow.
  Future<void> _saveDraft(Emitter<AiCourseState> emit) async {
    final draft = state.draft;
    if (draft == null) return;
    final res = await _createCourse(
      CourseDraftInput(
        title: draft.title,
        description: draft.description,
        category: state.category,
        tags: draft.tags,
        difficulty: draft.difficulty,
        isPublic: false,
        isAiGenerated: true,
        lessons: draft.lessons,
      ),
    );
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: AiCourseStatus.error,
          errorKind: AiCourseErrorKind.save,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (course) => emit(
        state.copyWith(
          status: AiCourseStatus.success,
          progress: 1,
          createdCourse: course,
          clearError: true,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _stopProgress();
    return super.close();
  }
}