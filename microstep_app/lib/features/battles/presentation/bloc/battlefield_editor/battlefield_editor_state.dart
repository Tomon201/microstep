import 'package:equatable/equatable.dart';

import '../../../domain/entities/battle_entities.dart';

final class BattlefieldEditorState extends Equatable {
  const BattlefieldEditorState({
    this.isLoadingInitial = false,
    this.initialDetail,
    this.loadError,
    this.loadOffline = false,
    this.isSaving = false,
    this.savedDetail,
    this.saveError,
    this.saveOffline = false,
    this.saveRevision = 0,
    this.isLoadingAiConfig = false,
    this.aiConfig,
    this.aiConfigError,
    this.aiConfigOffline = false,
    this.isGeneratingAi = false,
    this.lastAiResult,
    this.aiError,
    this.aiErrorOffline = false,
    this.aiRevision = 0,
  });

  final bool isLoadingInitial;
  final BattlefieldDetailEntity? initialDetail;
  final String? loadError;
  final bool loadOffline;

  final bool isSaving;
  final BattlefieldDetailEntity? savedDetail;
  final String? saveError;
  final bool saveOffline;
  final int saveRevision;

  final bool isLoadingAiConfig;
  final BattleAiConfigEntity? aiConfig;
  final String? aiConfigError;
  final bool aiConfigOffline;

  final bool isGeneratingAi;
  final GenerateBattleQuestionsResultEntity? lastAiResult;
  final String? aiError;
  final bool aiErrorOffline;
  final int aiRevision;

  BattlefieldEditorState copyWith({
    bool? isLoadingInitial,
    BattlefieldDetailEntity? initialDetail,
    String? loadError,
    bool clearLoadError = false,
    bool? loadOffline,
    bool? isSaving,
    BattlefieldDetailEntity? savedDetail,
    bool clearSavedDetail = false,
    String? saveError,
    bool clearSaveError = false,
    bool? saveOffline,
    int? saveRevision,
    bool? isLoadingAiConfig,
    BattleAiConfigEntity? aiConfig,
    String? aiConfigError,
    bool clearAiConfigError = false,
    bool? aiConfigOffline,
    bool? isGeneratingAi,
    GenerateBattleQuestionsResultEntity? lastAiResult,
    bool clearLastAiResult = false,
    String? aiError,
    bool clearAiError = false,
    bool? aiErrorOffline,
    int? aiRevision,
  }) {
    return BattlefieldEditorState(
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      initialDetail: initialDetail ?? this.initialDetail,
      loadError: clearLoadError ? null : (loadError ?? this.loadError),
      loadOffline: loadOffline ?? this.loadOffline,
      isSaving: isSaving ?? this.isSaving,
      savedDetail:
          clearSavedDetail ? null : (savedDetail ?? this.savedDetail),
      saveError: clearSaveError ? null : (saveError ?? this.saveError),
      saveOffline: saveOffline ?? this.saveOffline,
      saveRevision: saveRevision ?? this.saveRevision,
      isLoadingAiConfig: isLoadingAiConfig ?? this.isLoadingAiConfig,
      aiConfig: aiConfig ?? this.aiConfig,
      aiConfigError:
          clearAiConfigError ? null : (aiConfigError ?? this.aiConfigError),
      aiConfigOffline: aiConfigOffline ?? this.aiConfigOffline,
      isGeneratingAi: isGeneratingAi ?? this.isGeneratingAi,
      lastAiResult:
          clearLastAiResult ? null : (lastAiResult ?? this.lastAiResult),
      aiError: clearAiError ? null : (aiError ?? this.aiError),
      aiErrorOffline: aiErrorOffline ?? this.aiErrorOffline,
      aiRevision: aiRevision ?? this.aiRevision,
    );
  }

  @override
  List<Object?> get props => [
        isLoadingInitial,
        initialDetail,
        loadError,
        loadOffline,
        isSaving,
        savedDetail,
        saveError,
        saveOffline,
        saveRevision,
        isLoadingAiConfig,
        aiConfig,
        aiConfigError,
        aiConfigOffline,
        isGeneratingAi,
        lastAiResult,
        aiError,
        aiErrorOffline,
        aiRevision,
      ];
}
