import 'package:equatable/equatable.dart';

import '../../../domain/entities/quizlet_entities.dart';

sealed class ModuleDetailState extends Equatable {
  const ModuleDetailState();

  @override
  List<Object?> get props => const [];
}

final class ModuleDetailLoading extends ModuleDetailState {
  const ModuleDetailLoading();
}

final class ModuleDetailEmpty extends ModuleDetailState {
  const ModuleDetailEmpty({
    required this.module,
    this.isFavoritesFilterActive = false,
  });

  final ModuleDetailEntity module;
  final bool isFavoritesFilterActive;

  @override
  List<Object?> get props => [module, isFavoritesFilterActive];
}

final class ModuleDetailError extends ModuleDetailState {
  const ModuleDetailError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class ModuleDetailDeleted extends ModuleDetailState {
  const ModuleDetailDeleted();
}

final class ModuleDetailLoaded extends ModuleDetailState {
  const ModuleDetailLoaded({
    required this.module,
    required this.displayedTerms,
    this.onlyFavorites = false,
    this.showTermFirst = true,
    this.shuffleTerms = false,
    this.searchQuery = '',
    this.masteryFilter,
    this.isMutating = false,
    this.actionError,
  });

  final ModuleDetailEntity module;
  final List<FlashcardTermEntity> displayedTerms;
  final bool onlyFavorites;
  final bool showTermFirst;
  final bool shuffleTerms;
  final String searchQuery;
  final TermMasteryStatus? masteryFilter;
  final bool isMutating;
  final String? actionError;

  ModuleDetailLoaded copyWith({
    ModuleDetailEntity? module,
    List<FlashcardTermEntity>? displayedTerms,
    bool? onlyFavorites,
    bool? showTermFirst,
    bool? shuffleTerms,
    String? searchQuery,
    TermMasteryStatus? masteryFilter,
    bool clearMasteryFilter = false,
    bool? isMutating,
    String? actionError,
    bool clearActionError = false,
  }) {
    return ModuleDetailLoaded(
      module: module ?? this.module,
      displayedTerms: displayedTerms ?? this.displayedTerms,
      onlyFavorites: onlyFavorites ?? this.onlyFavorites,
      showTermFirst: showTermFirst ?? this.showTermFirst,
      shuffleTerms: shuffleTerms ?? this.shuffleTerms,
      searchQuery: searchQuery ?? this.searchQuery,
      masteryFilter:
          clearMasteryFilter ? null : (masteryFilter ?? this.masteryFilter),
      isMutating: isMutating ?? this.isMutating,
      actionError:
          clearActionError ? null : (actionError ?? this.actionError),
    );
  }

  @override
  List<Object?> get props => [
        module,
        displayedTerms,
        onlyFavorites,
        showTermFirst,
        shuffleTerms,
        searchQuery,
        masteryFilter,
        isMutating,
        actionError,
      ];
}
