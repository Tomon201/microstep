import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../../domain/usecases/battles_usecases.dart';
import 'battlefield_editor_event.dart';
import 'battlefield_editor_state.dart';

class BattlefieldEditorBloc
    extends Bloc<BattlefieldEditorEvent, BattlefieldEditorState> {
  BattlefieldEditorBloc({
    required GetBattlefieldDetailUseCase getDetail,
    required CreateBattlefieldUseCase createBattlefield,
    required UpdateBattlefieldUseCase updateBattlefield,
    required GetBattleAiConfigUseCase getAiConfig,
    required GenerateBattleQuestionsUseCase generateQuestions,
  })  : _getDetail = getDetail,
        _createBattlefield = createBattlefield,
        _updateBattlefield = updateBattlefield,
        _getAiConfig = getAiConfig,
        _generateQuestions = generateQuestions,
        super(const BattlefieldEditorState()) {
    on<BattlefieldEditorLoadRequested>(_onLoadRequested);
    on<BattlefieldEditorSaveRequested>(_onSaveRequested);
    on<BattlefieldEditorAiConfigRequested>(_onAiConfigRequested);
    on<BattlefieldEditorAiGenerateRequested>(_onAiGenerateRequested);
    on<BattlefieldEditorAiErrorCleared>(
      (_, emit) => emit(
        state.copyWith(clearAiError: true, aiErrorOffline: false),
      ),
    );
  }

  final GetBattlefieldDetailUseCase _getDetail;
  final CreateBattlefieldUseCase _createBattlefield;
  final UpdateBattlefieldUseCase _updateBattlefield;
  final GetBattleAiConfigUseCase _getAiConfig;
  final GenerateBattleQuestionsUseCase _generateQuestions;

  Future<void> _onLoadRequested(
    BattlefieldEditorLoadRequested event,
    Emitter<BattlefieldEditorState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoadingInitial: true,
        clearLoadError: true,
        loadOffline: false,
      ),
    );
    final res = await _getDetail(event.battlefieldId);
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isLoadingInitial: false,
          loadError: failure.message,
          loadOffline: failure is NetworkFailure,
        ),
      ),
      onSuccess: (detail) => emit(
        state.copyWith(
          isLoadingInitial: false,
          initialDetail: detail,
          clearLoadError: true,
          loadOffline: false,
        ),
      ),
    );
  }

  Future<void> _onSaveRequested(
    BattlefieldEditorSaveRequested event,
    Emitter<BattlefieldEditorState> emit,
  ) async {
    if (state.isSaving) return;
    emit(
      state.copyWith(
        isSaving: true,
        clearSavedDetail: true,
        clearSaveError: true,
        saveOffline: false,
      ),
    );
    final id = event.battlefieldId;
    final res = id == null
        ? await _createBattlefield(event.input)
        : await _updateBattlefield(
            UpdateBattlefieldParams(battlefieldId: id, input: event.input),
          );
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isSaving: false,
          saveError: failure.message,
          saveOffline: failure is NetworkFailure,
          saveRevision: state.saveRevision + 1,
        ),
      ),
      onSuccess: (saved) => emit(
        state.copyWith(
          isSaving: false,
          savedDetail: saved,
          clearSaveError: true,
          saveOffline: false,
          saveRevision: state.saveRevision + 1,
        ),
      ),
    );
  }

  Future<void> _onAiConfigRequested(
    BattlefieldEditorAiConfigRequested event,
    Emitter<BattlefieldEditorState> emit,
  ) async {
    if (state.isLoadingAiConfig) return;
    emit(
      state.copyWith(
        isLoadingAiConfig: true,
        clearAiConfigError: true,
        aiConfigOffline: false,
      ),
    );
    final res = await _getAiConfig(const NoParams());
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isLoadingAiConfig: false,
          aiConfigError: failure.message,
          aiConfigOffline: failure is NetworkFailure,
        ),
      ),
      onSuccess: (config) => emit(
        state.copyWith(
          isLoadingAiConfig: false,
          aiConfig: config,
          clearAiConfigError: true,
          aiConfigOffline: false,
        ),
      ),
    );
  }

  Future<void> _onAiGenerateRequested(
    BattlefieldEditorAiGenerateRequested event,
    Emitter<BattlefieldEditorState> emit,
  ) async {
    // Guard against accidental double-clicks that would spend tokens twice.
    if (state.isGeneratingAi) return;
    emit(
      state.copyWith(
        isGeneratingAi: true,
        clearLastAiResult: true,
        clearAiError: true,
        aiErrorOffline: false,
      ),
    );
    final res = await _generateQuestions(event.input);
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isGeneratingAi: false,
          aiError: failure.message,
          aiErrorOffline: failure is NetworkFailure,
          aiRevision: state.aiRevision + 1,
        ),
      ),
      onSuccess: (result) => emit(
        state.copyWith(
          isGeneratingAi: false,
          lastAiResult: result,
          clearAiError: true,
          aiErrorOffline: false,
          aiRevision: state.aiRevision + 1,
        ),
      ),
    );
  }
}
