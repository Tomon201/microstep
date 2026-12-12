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
    on<ModuleTermFavoriteToggled>(_onTermFavoriteToggled);
    on<ModuleTermMasteryChanged>(_onTermMasteryChanged);
    on<ModuleTermAdded>(_onTermAdded);
    on<ModuleTermDeleted>(_onTermDeleted);
  }

  final QuizletRepository _repository;
  final PreferencesStorage _preferences;

  List<FlashcardTermEntity> _computeDisplayedTerms(
    List<FlashcardTermEntity> allTerms, {
    required bool onlyFavorites,
    required bool shuffle,
  }) {
    final filtered = onlyFavorites
        ? allTerms.where((t) => t.isFavorite).toList()
        : [...allTerms];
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
    );
    if (displayed.isEmpty && onlyFavorites) {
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
        actionError: actionError,
      ),
    );
  }

  Future<void> _onRequested(
    ModuleDetailRequested event,
    Emitter<ModuleDetailState> emit,
  ) async {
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
      ),
    );
  }

  Future<void> _onOnlyFavoritesToggled(
    ModuleOnlyFavoritesToggled event,
    Emitter<ModuleDetailState> emit,
  ) async {
    await _preferences.setStudyOnlyFavorites(event.onlyFavorites);
    final module = switch (state) {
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
        );
      },
    );
  }

  Future<void> _onTermAdded(
    ModuleTermAdded event,
    Emitter<ModuleDetailState> emit,
  ) async {
    final module = switch (state) {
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
        if (state is ModuleDetailLoaded) {
          emit((state as ModuleDetailLoaded).copyWith(actionError: failure.message));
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
        );
      },
    );
  }
}
