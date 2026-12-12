import 'package:equatable/equatable.dart';

import '../../../domain/entities/quizlet_entities.dart';

sealed class ModuleDetailEvent extends Equatable {
  const ModuleDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class ModuleDetailRequested extends ModuleDetailEvent {
  const ModuleDetailRequested(this.moduleId);
  final String moduleId;

  @override
  List<Object?> get props => [moduleId];
}

final class ModuleOnlyFavoritesToggled extends ModuleDetailEvent {
  const ModuleOnlyFavoritesToggled(this.onlyFavorites);
  final bool onlyFavorites;

  @override
  List<Object?> get props => [onlyFavorites];
}

final class ModuleDisplayOrderChanged extends ModuleDetailEvent {
  const ModuleDisplayOrderChanged({
    this.showTermFirst,
    this.shuffleTerms,
  });

  final bool? showTermFirst;
  final bool? shuffleTerms;

  @override
  List<Object?> get props => [showTermFirst, shuffleTerms];
}

final class ModuleTermFavoriteToggled extends ModuleDetailEvent {
  const ModuleTermFavoriteToggled(this.termId);
  final String termId;

  @override
  List<Object?> get props => [termId];
}

final class ModuleTermMasteryChanged extends ModuleDetailEvent {
  const ModuleTermMasteryChanged({
    required this.termId,
    required this.status,
  });

  final String termId;
  final TermMasteryStatus status;

  @override
  List<Object?> get props => [termId, status];
}

final class ModuleTermAdded extends ModuleDetailEvent {
  const ModuleTermAdded(this.draft);
  final TermDraftInput draft;

  @override
  List<Object?> get props => [draft];
}

final class ModuleTermDeleted extends ModuleDetailEvent {
  const ModuleTermDeleted(this.termId);
  final String termId;

  @override
  List<Object?> get props => [termId];
}
