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

final class ModuleDetailLoaded extends ModuleDetailState {
  const ModuleDetailLoaded({
    required this.module,
    required this.displayedTerms,
    this.onlyFavorites = false,
    this.showTermFirst = true,
    this.shuffleTerms = false,
    this.actionError,
  });

  final ModuleDetailEntity module;
  final List<FlashcardTermEntity> displayedTerms;
  final bool onlyFavorites;
  final bool showTermFirst;
  final bool shuffleTerms;
  final String? actionError;

  ModuleDetailLoaded copyWith({
    ModuleDetailEntity? module,
    List<FlashcardTermEntity>? displayedTerms,
    bool? onlyFavorites,
    bool? showTermFirst,
    bool? shuffleTerms,
    String? actionError,
    bool clearActionError = false,
  }) {
    return ModuleDetailLoaded(
      module: module ?? this.module,
      displayedTerms: displayedTerms ?? this.displayedTerms,
      onlyFavorites: onlyFavorites ?? this.onlyFavorites,
      showTermFirst: showTermFirst ?? this.showTermFirst,
      shuffleTerms: shuffleTerms ?? this.shuffleTerms,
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
        actionError,
      ];
}
