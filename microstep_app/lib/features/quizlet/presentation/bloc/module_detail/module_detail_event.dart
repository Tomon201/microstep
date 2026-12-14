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

final class ModuleTermsSearchChanged extends ModuleDetailEvent {
  const ModuleTermsSearchChanged(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

final class ModuleMasteryFilterChanged extends ModuleDetailEvent {
  const ModuleMasteryFilterChanged(this.status);
  final TermMasteryStatus? status;

  @override
  List<Object?> get props => [status];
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

final class ModuleTermUpdated extends ModuleDetailEvent {
  const ModuleTermUpdated({required this.termId, required this.draft});

  final String termId;
  final TermDraftInput draft;

  @override
  List<Object?> get props => [termId, draft];
}

final class ModuleTermDeleted extends ModuleDetailEvent {
  const ModuleTermDeleted(this.termId);
  final String termId;

  @override
  List<Object?> get props => [termId];
}

final class ModuleMetadataUpdated extends ModuleDetailEvent {
  const ModuleMetadataUpdated({
    this.title,
    this.description,
    this.folderId,
    this.clearFolderId = false,
    this.isPublic,
  });

  final String? title;
  final String? description;
  final String? folderId;
  final bool clearFolderId;
  final bool? isPublic;

  @override
  List<Object?> get props => [
        title,
        description,
        folderId,
        clearFolderId,
        isPublic,
      ];
}

final class ModuleDeleted extends ModuleDetailEvent {
  const ModuleDeleted();
}
