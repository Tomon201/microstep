import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/quizlet_entities.dart';
import '../../../domain/repositories/quizlet_repository.dart';
import 'smart_import_event.dart';
import 'smart_import_state.dart';

class SmartImportBloc extends Bloc<SmartImportEvent, SmartImportState> {
  SmartImportBloc({required QuizletRepository repository})
      : _repository = repository,
        super(const SmartImportState()) {
    on<SmartImportInputChanged>(_onInputChanged);
    on<SmartImportFileSelected>(_onFileSelected);
    on<SmartImportFileCleared>(_onFileCleared);
    on<SmartImportCommitted>(_onCommitted);
    on<SmartImportCreateModuleSubmitted>(_onCreateModuleSubmitted);
  }

  final QuizletRepository _repository;

  Future<void> _onInputChanged(
    SmartImportInputChanged event,
    Emitter<SmartImportState> emit,
  ) async {
    final nextText = event.rawText ?? state.rawText;
    final nextTermDelim = event.termDelimiter ?? state.termDelimiter;
    final nextCardDelim = event.cardDelimiter ?? state.cardDelimiter;
    final nextReplace = event.replaceExisting ?? state.replaceExisting;
    final nextCleanup = event.smartCleanup ?? state.smartCleanup;

    if (state.hasSelectedFile && event.rawText == null) {
      final updatedParams = SmartImportFileParams(
        fileBytes: state.selectedFileBytes!,
        fileName: state.selectedFileName!,
        termDelimiter: nextTermDelim,
        cardDelimiter: nextCardDelim,
        replaceExisting: nextReplace,
        smartCleanup: nextCleanup,
      );
      emit(
        state.copyWith(
          termDelimiter: nextTermDelim,
          cardDelimiter: nextCardDelim,
          replaceExisting: nextReplace,
          smartCleanup: nextCleanup,
          status: SmartImportStatus.previewingFile,
          clearError: true,
        ),
      );
      final res = await _repository.previewSmartImportFile(updatedParams);
      res.fold(
        onFailure: (failure) => emit(
          state.copyWith(
            status: SmartImportStatus.error,
            errorMessage: failure.message,
          ),
        ),
        onSuccess: (preview) => emit(
          state.copyWith(
            status: SmartImportStatus.editing,
            preview: preview,
            clearError: true,
          ),
        ),
      );
      return;
    }

    final livePreview = nextText.trim().isEmpty
        ? const SmartImportPreviewEntity(parsedCount: 0)
        : SmartImportPreviewEntity.parseLocally(
            rawText: nextText,
            termDelimiter: nextTermDelim,
            cardDelimiter: nextCardDelim,
            smartCleanup: nextCleanup,
          );

    emit(
      state.copyWith(
        rawText: nextText,
        termDelimiter: nextTermDelim,
        cardDelimiter: nextCardDelim,
        replaceExisting: nextReplace,
        smartCleanup: nextCleanup,
        clearSelectedFile: event.rawText != null,
        preview: livePreview,
        status: SmartImportStatus.editing,
        clearError: true,
      ),
    );
  }

  Future<void> _onFileSelected(
    SmartImportFileSelected event,
    Emitter<SmartImportState> emit,
  ) async {
    emit(
      state.copyWith(
        status: SmartImportStatus.previewingFile,
        selectedFileBytes: event.fileBytes,
        selectedFileName: event.fileName,
        clearError: true,
      ),
    );

    final res = await _repository.previewSmartImportFile(
      SmartImportFileParams(
        fileBytes: event.fileBytes,
        fileName: event.fileName,
        termDelimiter: state.termDelimiter,
        cardDelimiter: state.cardDelimiter,
        replaceExisting: state.replaceExisting,
        smartCleanup: state.smartCleanup,
      ),
    );

    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: SmartImportStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (preview) => emit(
        state.copyWith(
          status: SmartImportStatus.editing,
          preview: preview,
          clearError: true,
        ),
      ),
    );
  }

  void _onFileCleared(
    SmartImportFileCleared event,
    Emitter<SmartImportState> emit,
  ) {
    final livePreview = state.rawText.trim().isEmpty
        ? const SmartImportPreviewEntity(parsedCount: 0)
        : SmartImportPreviewEntity.parseLocally(
            rawText: state.rawText,
            termDelimiter: state.termDelimiter,
            cardDelimiter: state.cardDelimiter,
            smartCleanup: state.smartCleanup,
          );
    emit(
      state.copyWith(
        clearSelectedFile: true,
        preview: livePreview,
        status: SmartImportStatus.editing,
        clearError: true,
      ),
    );
  }

  Future<void> _onCommitted(
    SmartImportCommitted event,
    Emitter<SmartImportState> emit,
  ) async {
    if (!state.canCommit) return;

    emit(state.copyWith(status: SmartImportStatus.committing, clearError: true));

    final result = state.hasSelectedFile
        ? await _repository.commitSmartImportFile(
            moduleId: event.moduleId,
            params: SmartImportFileParams(
              fileBytes: state.selectedFileBytes!,
              fileName: state.selectedFileName!,
              termDelimiter: state.termDelimiter,
              cardDelimiter: state.cardDelimiter,
              replaceExisting: state.replaceExisting,
              smartCleanup: state.smartCleanup,
            ),
          )
        : await _repository.commitSmartImportText(
            moduleId: event.moduleId,
            rawText: state.rawText,
            termDelimiter: state.termDelimiter,
            cardDelimiter: state.cardDelimiter,
            replaceExisting: state.replaceExisting,
            smartCleanup: state.smartCleanup,
          );

    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: SmartImportStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (module) => emit(
        state.copyWith(
          status: SmartImportStatus.committed,
          updatedModule: module,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onCreateModuleSubmitted(
    SmartImportCreateModuleSubmitted event,
    Emitter<SmartImportState> emit,
  ) async {
    if (!state.canCommit || event.title.trim().isEmpty) return;

    emit(state.copyWith(status: SmartImportStatus.committing, clearError: true));

    final result = state.hasSelectedFile
        ? await _repository.createModuleViaSmartImportFile(
            title: event.title,
            description: event.description,
            folderId: event.folderId,
            isPublic: event.isPublic,
            params: SmartImportFileParams(
              fileBytes: state.selectedFileBytes!,
              fileName: state.selectedFileName!,
              termDelimiter: state.termDelimiter,
              cardDelimiter: state.cardDelimiter,
              smartCleanup: state.smartCleanup,
            ),
          )
        : await _repository.createModuleViaSmartImportText(
            title: event.title,
            description: event.description,
            folderId: event.folderId,
            isPublic: event.isPublic,
            rawText: state.rawText,
            termDelimiter: state.termDelimiter,
            cardDelimiter: state.cardDelimiter,
            smartCleanup: state.smartCleanup,
          );

    result.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: SmartImportStatus.error,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (module) => emit(
        state.copyWith(
          status: SmartImportStatus.committed,
          updatedModule: module,
          clearError: true,
        ),
      ),
    );
  }
}
