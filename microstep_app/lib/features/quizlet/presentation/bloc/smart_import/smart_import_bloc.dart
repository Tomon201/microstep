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
    on<SmartImportCommitted>(_onCommitted);
  }

  final QuizletRepository _repository;

  void _onInputChanged(
    SmartImportInputChanged event,
    Emitter<SmartImportState> emit,
  ) {
    final nextText = event.rawText ?? state.rawText;
    final nextTermDelim = event.termDelimiter ?? state.termDelimiter;
    final nextCardDelim = event.cardDelimiter ?? state.cardDelimiter;
    final nextReplace = event.replaceExisting ?? state.replaceExisting;

    final livePreview = nextText.trim().isEmpty
        ? const SmartImportPreviewEntity(parsedCount: 0)
        : SmartImportPreviewEntity.parseLocally(
            rawText: nextText,
            termDelimiter: nextTermDelim,
            cardDelimiter: nextCardDelim,
          );

    emit(
      state.copyWith(
        rawText: nextText,
        termDelimiter: nextTermDelim,
        cardDelimiter: nextCardDelim,
        replaceExisting: nextReplace,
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

  Future<void> _onCommitted(
    SmartImportCommitted event,
    Emitter<SmartImportState> emit,
  ) async {
    if (!state.canCommit) return;

    emit(state.copyWith(status: SmartImportStatus.committing, clearError: true));

    final result = (state.selectedFileBytes != null &&
            state.selectedFileName != null)
        ? await _repository.commitSmartImportFile(
            moduleId: event.moduleId,
            params: SmartImportFileParams(
              fileBytes: state.selectedFileBytes!,
              fileName: state.selectedFileName!,
              termDelimiter: state.termDelimiter,
              cardDelimiter: state.cardDelimiter,
              replaceExisting: state.replaceExisting,
            ),
          )
        : await _repository.commitSmartImportText(
            moduleId: event.moduleId,
            rawText: state.rawText,
            termDelimiter: state.termDelimiter,
            cardDelimiter: state.cardDelimiter,
            replaceExisting: state.replaceExisting,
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
