import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/storage/preferences_storage.dart';
import '../../../domain/entities/quizlet_entities.dart';
import '../../../domain/repositories/quizlet_repository.dart';
import 'module_detail_event.dart';
import 'module_detail_state.dart';

class ModuleDetailBloc extends Bloc<ModuleDetailEvent, ModuleDetailState> {
  ModuleDetailBloc({
    required QuizletRepository repository,
    required PreferencesStorage preferencesStorage,
  })  : _repository = repository,
        _preferences = preferencesStorage,
        super(const ModuleDetailLoading()) {
    on<ModuleDetailRequested>(_onRequested);
    on<ModuleOnlyFavoritesToggled>(_onOnlyFavoritesToggled);
    on<ModuleDisplayOrderChanged>(_onDisplayOrderChanged);
    on<ModuleTermsSearchChanged>(_onSearchChanged);
    on<ModuleMasteryFilterChanged>(_onMasteryFilterChanged);
    on<ModuleTermFavoriteToggled>(_onTermFavoriteToggled);
    on<ModuleTermMasteryChanged>(_onTermMasteryChanged);
    on<ModuleTermAdded>(_onTermAdded);
    on<ModuleTermUpdated>(_onTermUpdated);
    on<ModuleTermDeleted>(_onTermDeleted);
    on<ModuleMetadataUpdated>(_onMetadataUpdated);
    on<ModuleDeleted>(_onModuleDeleted);
  }

  final QuizletRepository _repository;
  final PreferencesStorage _preferences;

  List<FlashcardTermEntity> _computeDisplayedTerms(
    List<FlashcardTermEntity> allTerms, {
    required bool onlyFavorites,
    required bool shuffle,
    String searchQuery = '',
    TermMasteryStatus? masteryFilter,
  }) {
    var filtered = onlyFavorites
        ? allTerms.where((t) => t.isFavorite).toList()
        : [...allTerms];

    if (masteryFilter != null) {
      filtered =
          filtered.where((t) => t.masteryStatus == masteryFilter).toList();
    }

    final q = searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      filtered = filtered
          .where(
            (t) =>
                t.term.toLowerCase().contains(q) ||
                t.definition.toLowerCase().contains(q),
          )
          .toList();
    }

    if (shuffle) {
      filtered.shuffle(Random());
    }
    return filtered;
  }

  void _emitForModule(
    Emitter<ModuleDetailState> emit,
    ModuleDetailEntity module, {
    required bool onlyFavorites,
    required bool showTermFirst,
    required bool shuffleTerms,
    String searchQuery = '',
    TermMasteryStatus? masteryFilter,
    String? actionError,
  }) {
    if (module.terms.isEmpty) {
      emit(ModuleDetailEmpty(module: module));
      return;
    }
    final displayed = _computeDisplayedTerms(
      module.terms,
      onlyFavorites: onlyFavorites,
      shuffle: shuffleTerms,
      searchQuery: searchQuery,
      masteryFilter: masteryFilter,
    );
    if (displayed.isEmpty &&
        onlyFavorites &&
        searchQuery.trim().isEmpty &&
        masteryFilter == null) {
      emit(
        ModuleDetailEmpty(
          module: module,
          isFavoritesFilterActive: true,
        ),
      );
      return;
    }
    emit(
      ModuleDetailLoaded(
        module: module,
        displayedTerms: displayed,
        onlyFavorites: onlyFavorites,
        showTermFirst: showTermFirst,
        shuffleTerms: shuffleTerms,
        searchQuery: searchQuery,
        masteryFilter: masteryFilter,
        actionError: actionError,
      ),
    );
  }

  Future<void> _onRequested(
    ModuleDetailRequested event,
    Emitter<ModuleDetailState> emit,
  ) async {
    final prevQuery =
        state is ModuleDetailLoaded ? (state as ModuleDetailLoaded).searchQuery : '';
    final prevMastery = state is ModuleDetailLoaded
        ? (state as ModuleDetailLoaded).masteryFilter
        : null;

    emit(const ModuleDetailLoading());
    final onlyFavs = _preferences.getStudyOnlyFavorites();
    final termFirst = _preferences.getShowTermFirst();
    final shuffle = _preferences.getShuffleTerms();

    final res = await _repository.getModuleDetail(event.moduleId);
    res.fold(
      onFailure: (failure) => emit(ModuleDetailError(failure.message)),
      onSuccess: (module) => _emitForModule(
        emit,
        module,
        onlyFavorites: onlyFavs,
        showTermFirst: termFirst,
        shuffleTerms: shuffle,
        searchQuery: prevQuery,
        masteryFilter: prevMastery,
      ),
    );
  }

  Future<void> _onOnlyFavoritesToggled(
    ModuleOnlyFavoritesToggled event,
    Emitter<ModuleDetailState> emit,
  ) async {
    await _preferences.setStudyOnlyFavorites(event.onlyFavorites);
    final current = state;
    final module = switch (current) {
      ModuleDetailLoaded(:final module) => module,
      ModuleDetailEmpty(:final module) => module,
      _ => null,
    };
    if (module == null) return;
    _emitForModule(
      emit,
      module,
      onlyFavorites: event.onlyFavorites,
      showTermFirst: _preferences.getShowTermFirst(),
      shuffleTerms: _preferences.getShuffleTerms(),
      searchQuery: current is ModuleDetailLoaded ? current.searchQuery : '',
      masteryFilter: current is ModuleDetailLoaded ? current.masteryFilter : null,
    );
  }

  Future<void> _onDisplayOrderChanged(
    ModuleDisplayOrderChanged event,
    Emitter<ModuleDetailState> emit,
  ) async {
    if (event.showTermFirst != null) {
      await _preferences.setShowTermFirst(event.showTermFirst!);
    }
    if (event.shuffleTerms != null) {
      await _preferences.setShuffleTerms(event.shuffleTerms!);
    }

    final current = state;
    if (current is! ModuleDetailLoaded) return;

    final showTermFirst = event.showTermFirst ?? current.showTermFirst;
    final shuffleTerms = event.shuffleTerms ?? current.shuffleTerms;
    _emitForModule(
      emit,
      current.module,
      onlyFavorites: current.onlyFavorites,
      showTermFirst: showTermFirst,
      shuffleTerms: shuffleTerms,
      searchQuery: current.searchQuery,
      masteryFilter: current.masteryFilter,
    );
  }

  void _onSearchChanged(
    ModuleTermsSearchChanged event,
    Emitter<ModuleDetailState> emit,
  ) {
    final current = state;
    if (current is! ModuleDetailLoaded) return;

    _emitForModule(
      emit,
      current.module,
      onlyFavorites: current.onlyFavorites,
      showTermFirst: current.showTermFirst,
      shuffleTerms: current.shuffleTerms,
      searchQuery: event.query,
      masteryFilter: current.masteryFilter,
    );
  }

  void _onMasteryFilterChanged(
    ModuleMasteryFilterChanged event,
    Emitter<ModuleDetailState> emit,
  ) {
    final current = state;
    if (current is! ModuleDetailLoaded) return;

    _emitForModule(
      emit,
      current.module,
      onlyFavorites: current.onlyFavorites,
      showTermFirst: current.showTermFirst,
      shuffleTerms: current.shuffleTerms,
      searchQuery: current.searchQuery,
      masteryFilter: event.status,
    );
  }

  Future<void> _onTermFavoriteToggled(
    ModuleTermFavoriteToggled event,
    Emitter<ModuleDetailState> emit,
  ) async {
    final current = state;
    if (current is! ModuleDetailLoaded) return;

    final res = await _repository.toggleFavoriteTerm(
      moduleId: current.module.id,
      termId: event.termId,
    );
    res.fold(
      onFailure: (failure) =>
          emit(current.copyWith(actionError: failure.message)),
      onSuccess: (isFav) {
        final updatedAll = current.module.terms
            .map((t) => t.id == event.termId ? t.copyWith(isFavorite: isFav) : t)
            .toList();
        final updatedModule = current.module.copyWithTerms(updatedAll);
        _emitForModule(
          emit,
          updatedModule,
          onlyFavorites: current.onlyFavorites,
          showTermFirst: current.showTermFirst,
          shuffleTerms: current.shuffleTerms,
          searchQuery: current.searchQuery,
          masteryFilter: current.masteryFilter,
        );
      },
    );
  }

  Future<void> _onTermMasteryChanged(
    ModuleTermMasteryChanged event,
    Emitter<ModuleDetailState> emit,
  ) async {
    final current = state;
    if (current is! ModuleDetailLoaded) return;

    final res = await _repository.updateTermStatus(
      moduleId: current.module.id,
      termId: event.termId,
      status: event.status,
    );
    res.fold(
      onFailure: (failure) =>
          emit(current.copyWith(actionError: failure.message)),
      onSuccess: (updatedTerm) {
        final updatedAll = current.module.terms
            .map((t) => t.id == event.termId ? updatedTerm : t)
            .toList();
        final updatedModule = current.module.copyWithTerms(updatedAll);
        _emitForModule(
          emit,
          updatedModule,
          onlyFavorites: current.onlyFavorites,
          showTermFirst: current.showTermFirst,
          shuffleTerms: current.shuffleTerms,
          searchQuery: current.searchQuery,
          masteryFilter: current.masteryFilter,
        );
      },
    );
  }

  Future<void> _onTermAdded(
    ModuleTermAdded event,
    Emitter<ModuleDetailState> emit,
  ) async {
    final current = state;
    final module = switch (current) {
      ModuleDetailLoaded(:final module) => module,
      ModuleDetailEmpty(:final module) => module,
      _ => null,
    };
    if (module == null) return;

    final res = await _repository.addTerm(
      moduleId: module.id,
      draft: event.draft,
    );
    res.fold(
      onFailure: (failure) {
        if (current is ModuleDetailLoaded) {
          emit(current.copyWith(actionError: failure.message));
        } else {
          emit(ModuleDetailError(failure.message));
        }
      },
      onSuccess: (added) {
        final updatedModule = module.copyWithTerms([...module.terms, added]);
        _emitForModule(
          emit,
          updatedModule,
          onlyFavorites: _preferences.getStudyOnlyFavorites(),
          showTermFirst: _preferences.getShowTermFirst(),
          shuffleTerms: _preferences.getShuffleTerms(),
          searchQuery: current is ModuleDetailLoaded ? current.searchQuery : '',
          masteryFilter:
              current is ModuleDetailLoaded ? current.masteryFilter : null,
        );
      },
    );
  }

  Future<void> _onTermUpdated(
    ModuleTermUpdated event,
    Emitter<ModuleDetailState> emit,
  ) async {
    final current = state;
    if (current is! ModuleDetailLoaded) return;

    emit(current.copyWith(isMutating: true, clearActionError: true));
    final res = await _repository.updateTerm(
      moduleId: current.module.id,
      termId: event.termId,
      draft: event.draft,
    );
    res.fold(
      onFailure: (failure) => emit(
        current.copyWith(isMutating: false, actionError: failure.message),
      ),
      onSuccess: (updatedTerm) {
        final updatedAll = current.module.terms
            .map((t) => t.id == event.termId ? updatedTerm : t)
            .toList();
        final updatedModule = current.module.copyWithTerms(updatedAll);
        _emitForModule(
          emit,
          updatedModule,
          onlyFavorites: current.onlyFavorites,
          showTermFirst: current.showTermFirst,
          shuffleTerms: current.shuffleTerms,
          searchQuery: current.searchQuery,
          masteryFilter: current.masteryFilter,
        );
      },
    );
  }

  Future<void> _onTermDeleted(
    ModuleTermDeleted event,
    Emitter<ModuleDetailState> emit,
  ) async {
    final current = state;
    if (current is! ModuleDetailLoaded) return;

    final res = await _repository.deleteTerm(
      moduleId: current.module.id,
      termId: event.termId,
    );
    res.fold(
      onFailure: (failure) =>
          emit(current.copyWith(actionError: failure.message)),
      onSuccess: (_) {
        final remaining = current.module.terms
            .where((t) => t.id != event.termId)
            .toList();
        final updatedModule = current.module.copyWithTerms(remaining);
        _emitForModule(
          emit,
          updatedModule,
          onlyFavorites: current.onlyFavorites,
          showTermFirst: current.showTermFirst,
          shuffleTerms: current.shuffleTerms,
          searchQuery: current.searchQuery,
          masteryFilter: current.masteryFilter,
        );
      },
    );
  }

  Future<void> _onMetadataUpdated(
    ModuleMetadataUpdated event,
    Emitter<ModuleDetailState> emit,
  ) async {
    final current = state;
    final module = switch (current) {
      ModuleDetailLoaded(:final module) => module,
      ModuleDetailEmpty(:final module) => module,
      _ => null,
    };
    if (module == null) return;

    if (current is ModuleDetailLoaded) {
      emit(current.copyWith(isMutating: true, clearActionError: true));
    }

    final res = await _repository.updateModule(
      moduleId: module.id,
      title: event.title,
      description: event.description,
      folderId: event.folderId,
      clearFolderId: event.clearFolderId,
      isPublic: event.isPublic,
    );
    res.fold(
      onFailure: (failure) {
        if (current is ModuleDetailLoaded) {
          emit(
            current.copyWith(isMutating: false, actionError: failure.message),
          );
        }
      },
      onSuccess: (summary) {
        final updated = module.copyWithMetadata(
          title: summary.title,
          description: summary.description,
          folderId: summary.folderId,
          clearFolderId: summary.folderId == null,
          isPublic: summary.isPublic,
        );
        _emitForModule(
          emit,
          updated,
          onlyFavorites:
              current is ModuleDetailLoaded ? current.onlyFavorites : false,
          showTermFirst: _preferences.getShowTermFirst(),
          shuffleTerms: _preferences.getShuffleTerms(),
          searchQuery: current is ModuleDetailLoaded ? current.searchQuery : '',
          masteryFilter:
              current is ModuleDetailLoaded ? current.masteryFilter : null,
        );
      },
    );
  }

  Future<void> _onModuleDeleted(
    ModuleDeleted event,
    Emitter<ModuleDetailState> emit,
  ) async {
    final current = state;
    final module = switch (current) {
      ModuleDetailLoaded(:final module) => module,
      ModuleDetailEmpty(:final module) => module,
      _ => null,
    };
    if (module == null) return;

    if (current is ModuleDetailLoaded) {
      emit(current.copyWith(isMutating: true, clearActionError: true));
    }
    final res = await _repository.deleteModule(module.id);
    res.fold(
      onFailure: (failure) {
        if (current is ModuleDetailLoaded) {
          emit(
            current.copyWith(isMutating: false, actionError: failure.message),
          );
        } else {
          emit(ModuleDetailError(failure.message));
        }
      },
      onSuccess: (_) => emit(const ModuleDetailDeleted()),
    );
  }
}
