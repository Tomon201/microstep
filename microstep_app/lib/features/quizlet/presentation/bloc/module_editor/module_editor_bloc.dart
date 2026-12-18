import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/quizlet_entities.dart';
import '../../../domain/repositories/quizlet_repository.dart';
import 'module_editor_event.dart';
import 'module_editor_state.dart';

class ModuleEditorBloc extends Bloc<ModuleEditorEvent, ModuleEditorState> {
  ModuleEditorBloc({required QuizletRepository repository})
      : _repository = repository,
        super(const ModuleEditorState()) {
    on<ModuleEditorStarted>(_onStarted);
    on<ModuleEditorMetadataChanged>(_onMetadataChanged);
    on<ModuleEditorCardAdded>(_onCardAdded);
    on<ModuleEditorCardsImported>(_onCardsImported);
    on<ModuleEditorCardUpdated>(_onCardUpdated);
    on<ModuleEditorCardRemoved>(_onCardRemoved);
    on<ModuleEditorCardSwapped>(_onCardSwapped);
    on<ModuleEditorSubmitted>(_onSubmitted);
  }

  final QuizletRepository _repository;
  int _keyCounter = 0;

  String _nextKey() {
    _keyCounter += 1;
    return 'card_$_keyCounter';
  }

  Future<void> _onStarted(
    ModuleEditorStarted event,
    Emitter<ModuleEditorState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ModuleEditorStatus.loading,
        moduleId: event.moduleId,
        clearValidationError: true,
        clearErrorMessage: true,
      ),
    );

    final foldersRes = await _repository.getFolders(tab: 'my');
    final folders = foldersRes.dataOrNull ?? const <FolderEntity>[];

    if (event.moduleId == null) {
      emit(
        ModuleEditorState(
          status: ModuleEditorStatus.editing,
          folderId: event.initialFolderId,
          isPublic: false,
          availableFolders: folders,
          cards: [
            EditableTermCard(localKey: _nextKey()),
            EditableTermCard(localKey: _nextKey()),
          ],
        ),
      );
      return;
    }

    final detailRes = await _repository.getModuleDetail(event.moduleId!);
    detailRes.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          status: ModuleEditorStatus.error,
          availableFolders: folders,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (module) {
        final cards = module.terms.isEmpty
            ? [EditableTermCard(localKey: _nextKey())]
            : module.terms
                .map(
                  (t) => EditableTermCard(
                    localKey: 'term_${t.id}',
                    termId: t.id,
                    term: t.term,
                    definition: t.definition,
                    imageUrl: t.imageUrl,
                  ),
                )
                .toList();
        emit(
          ModuleEditorState(
            status: ModuleEditorStatus.editing,
            moduleId: module.id,
            title: module.title,
            description: module.description,
            folderId: module.folderId,
            isPublic: module.isPublic,
            availableFolders: folders,
            cards: cards,
            originalTerms: module.terms,
          ),
        );
      },
    );
  }

  void _onMetadataChanged(
    ModuleEditorMetadataChanged event,
    Emitter<ModuleEditorState> emit,
  ) {
    emit(
      state.copyWith(
        title: event.title,
        description: event.description,
        folderId: event.folderId,
        clearFolderId: event.clearFolderId,
        isPublic: event.isPublic,
        clearValidationError: true,
        clearErrorMessage: true,
      ),
    );
  }

  void _onCardAdded(
    ModuleEditorCardAdded event,
    Emitter<ModuleEditorState> emit,
  ) {
    emit(
      state.copyWith(
        cards: [
          ...state.cards,
          EditableTermCard(
            localKey: _nextKey(),
            term: event.term,
            definition: event.definition,
          ),
        ],
        clearValidationError: true,
        clearErrorMessage: true,
      ),
    );
  }

  void _onCardsImported(
    ModuleEditorCardsImported event,
    Emitter<ModuleEditorState> emit,
  ) {
    if (event.terms.isEmpty) return;
    final nonEmptyExisting = state.cards.where(
      (c) =>
          c.term.trim().isNotEmpty ||
          c.definition.trim().isNotEmpty ||
          (c.imageUrl != null && c.imageUrl!.trim().isNotEmpty),
    );
    final imported = event.terms.map(
      (t) => EditableTermCard(
        localKey: _nextKey(),
        term: t.term,
        definition: t.definition,
        imageUrl: t.imageUrl,
      ),
    );
    emit(
      state.copyWith(
        cards: [...nonEmptyExisting, ...imported],
        clearValidationError: true,
        clearErrorMessage: true,
      ),
    );
  }

  void _onCardUpdated(
    ModuleEditorCardUpdated event,
    Emitter<ModuleEditorState> emit,
  ) {
    if (event.index < 0 || event.index >= state.cards.length) return;
    final updated = [...state.cards];
    updated[event.index] = updated[event.index].copyWith(
      term: event.term,
      definition: event.definition,
      imageUrl: event.imageUrl,
      clearImage: event.clearImage,
    );
    emit(
      state.copyWith(
        cards: updated,
        clearValidationError: true,
        clearErrorMessage: true,
      ),
    );
  }

  void _onCardRemoved(
    ModuleEditorCardRemoved event,
    Emitter<ModuleEditorState> emit,
  ) {
    if (event.index < 0 || event.index >= state.cards.length) return;
    final updated = [...state.cards]..removeAt(event.index);
    if (updated.isEmpty) {
      updated.add(EditableTermCard(localKey: _nextKey()));
    }
    emit(
      state.copyWith(
        cards: updated,
        clearValidationError: true,
        clearErrorMessage: true,
      ),
    );
  }

  void _onCardSwapped(
    ModuleEditorCardSwapped event,
    Emitter<ModuleEditorState> emit,
  ) {
    if (event.index < 0 || event.index >= state.cards.length) return;
    final card = state.cards[event.index];
    final updated = [...state.cards];
    updated[event.index] = card.copyWith(
      term: card.definition,
      definition: card.term,
    );
    emit(state.copyWith(cards: updated));
  }

  Future<void> _onSubmitted(
    ModuleEditorSubmitted event,
    Emitter<ModuleEditorState> emit,
  ) async {
    final trimmedTitle = state.title.trim();
    if (trimmedTitle.isEmpty) {
      emit(
        state.copyWith(
          validationError: ModuleEditorValidationError.titleRequired,
        ),
      );
      return;
    }

    final nonEmptyCards =
        state.cards.where((c) => !c.isCompletelyEmpty).toList();
    if (nonEmptyCards.isEmpty || nonEmptyCards.any((c) => !c.isValid)) {
      emit(
        state.copyWith(
          validationError: ModuleEditorValidationError.atLeastOneCard,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ModuleEditorStatus.saving,
        clearValidationError: true,
        clearErrorMessage: true,
      ),
    );

    if (!state.isEditingExisting) {
      final res = await _repository.createModule(
        title: trimmedTitle,
        description: state.description.trim(),
        folderId: state.folderId,
        isPublic: state.isPublic,
        initialTerms: nonEmptyCards
            .map(
              (c) => TermDraftInput(
                term: c.term.trim(),
                definition: c.definition.trim(),
                imageUrl: c.imageUrl,
              ),
            )
            .toList(),
      );
      res.fold(
        onFailure: (failure) => emit(
          state.copyWith(
            status: ModuleEditorStatus.editing,
            errorMessage: failure.message,
          ),
        ),
        onSuccess: (created) => emit(
          state.copyWith(
            status: ModuleEditorStatus.saved,
            savedModuleId: created.id,
          ),
        ),
      );
      return;
    }

    final moduleId = state.moduleId!;
    final updateMetaRes = await _repository.updateModule(
      moduleId: moduleId,
      title: trimmedTitle,
      description: state.description.trim(),
      folderId: state.folderId,
      clearFolderId: state.folderId == null,
      isPublic: state.isPublic,
    );
    if (updateMetaRes.isFailure) {
      emit(
        state.copyWith(
          status: ModuleEditorStatus.editing,
          errorMessage: updateMetaRes.failureOrNull!.message,
        ),
      );
      return;
    }

    final keptExistingIds = nonEmptyCards
        .map((c) => c.termId)
        .whereType<String>()
        .toSet();
    final originalMap = {
      for (final t in state.originalTerms) t.id: t,
    };

    for (final orig in state.originalTerms) {
      if (!keptExistingIds.contains(orig.id)) {
        final delRes = await _repository.deleteTerm(
          moduleId: moduleId,
          termId: orig.id,
        );
        if (delRes.isFailure) {
          emit(
            state.copyWith(
              status: ModuleEditorStatus.editing,
              errorMessage: delRes.failureOrNull!.message,
            ),
          );
          return;
        }
      }
    }

    for (final card in nonEmptyCards) {
      final termId = card.termId;
      if (termId == null) {
        final addRes = await _repository.addTerm(
          moduleId: moduleId,
          draft: TermDraftInput(
            term: card.term.trim(),
            definition: card.definition.trim(),
            imageUrl: card.imageUrl,
          ),
        );
        if (addRes.isFailure) {
          emit(
            state.copyWith(
              status: ModuleEditorStatus.editing,
              errorMessage: addRes.failureOrNull!.message,
            ),
          );
          return;
        }
      } else {
        final orig = originalMap[termId];
        final changed = orig == null ||
            orig.term != card.term.trim() ||
            orig.definition != card.definition.trim() ||
            orig.imageUrl != card.imageUrl ||
            card.clearImage;
        if (changed) {
          final updRes = await _repository.updateTerm(
            moduleId: moduleId,
            termId: termId,
            draft: TermDraftInput(
              term: card.term.trim(),
              definition: card.definition.trim(),
              imageUrl: card.imageUrl,
              clearImage: card.clearImage,
            ),
          );
          if (updRes.isFailure) {
            emit(
              state.copyWith(
                status: ModuleEditorStatus.editing,
                errorMessage: updRes.failureOrNull!.message,
              ),
            );
            return;
          }
        }
      }
    }

    await _repository.getModuleDetail(moduleId);
    emit(
      state.copyWith(
        status: ModuleEditorStatus.saved,
        savedModuleId: moduleId,
      ),
    );
  }
}
