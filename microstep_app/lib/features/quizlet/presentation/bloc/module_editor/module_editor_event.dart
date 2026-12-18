import 'package:equatable/equatable.dart';

import '../../../domain/entities/quizlet_entities.dart';

sealed class ModuleEditorEvent extends Equatable {
  const ModuleEditorEvent();

  @override
  List<Object?> get props => const [];
}

final class ModuleEditorStarted extends ModuleEditorEvent {
  const ModuleEditorStarted({this.moduleId, this.initialFolderId});

  final String? moduleId;
  final String? initialFolderId;

  @override
  List<Object?> get props => [moduleId, initialFolderId];
}

final class ModuleEditorMetadataChanged extends ModuleEditorEvent {
  const ModuleEditorMetadataChanged({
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

final class ModuleEditorCardAdded extends ModuleEditorEvent {
  const ModuleEditorCardAdded({this.term = '', this.definition = ''});

  final String term;
  final String definition;

  @override
  List<Object?> get props => [term, definition];
}

final class ModuleEditorCardsImported extends ModuleEditorEvent {
  const ModuleEditorCardsImported(this.terms);

  final List<TermDraftInput> terms;

  @override
  List<Object?> get props => [terms];
}

final class ModuleEditorCardUpdated extends ModuleEditorEvent {
  const ModuleEditorCardUpdated({
    required this.index,
    this.term,
    this.definition,
    this.imageUrl,
    this.clearImage = false,
  });

  final int index;
  final String? term;
  final String? definition;
  final String? imageUrl;
  final bool clearImage;

  @override
  List<Object?> get props => [index, term, definition, imageUrl, clearImage];
}

final class ModuleEditorCardRemoved extends ModuleEditorEvent {
  const ModuleEditorCardRemoved(this.index);
  final int index;

  @override
  List<Object?> get props => [index];
}

final class ModuleEditorCardSwapped extends ModuleEditorEvent {
  const ModuleEditorCardSwapped(this.index);
  final int index;

  @override
  List<Object?> get props => [index];
}

final class ModuleEditorSubmitted extends ModuleEditorEvent {
  const ModuleEditorSubmitted();
}
