import 'package:equatable/equatable.dart';

import '../../../domain/entities/quizlet_entities.dart';

enum ModuleEditorStatus { loading, editing, saving, saved, error }

enum ModuleEditorValidationError { titleRequired, atLeastOneCard }

class EditableTermCard extends Equatable {
  const EditableTermCard({
    required this.localKey,
    this.termId,
    this.term = '',
    this.definition = '',
    this.imageUrl,
    this.clearImage = false,
  });

  final String localKey;
  final String? termId;
  final String term;
  final String definition;
  final String? imageUrl;
  final bool clearImage;

  bool get isCompletelyEmpty =>
      term.trim().isEmpty && definition.trim().isEmpty;

  bool get isValid => term.trim().isNotEmpty && definition.trim().isNotEmpty;

  EditableTermCard copyWith({
    String? term,
    String? definition,
    String? imageUrl,
    bool clearImage = false,
  }) {
    return EditableTermCard(
      localKey: localKey,
      termId: termId,
      term: term ?? this.term,
      definition: definition ?? this.definition,
      imageUrl: clearImage ? null : (imageUrl ?? this.imageUrl),
      clearImage: clearImage,
    );
  }

  @override
  List<Object?> get props => [
        localKey,
        termId,
        term,
        definition,
        imageUrl,
        clearImage,
      ];
}

final class ModuleEditorState extends Equatable {
  const ModuleEditorState({
    this.status = ModuleEditorStatus.loading,
    this.moduleId,
    this.title = '',
    this.description = '',
    this.folderId,
    this.isPublic = false,
    this.availableFolders = const [],
    this.cards = const [],
    this.originalTerms = const [],
    this.savedModuleId,
    this.validationError,
    this.errorMessage,
  });

  final ModuleEditorStatus status;
  final String? moduleId;
  final String title;
  final String description;
  final String? folderId;
  final bool isPublic;
  final List<FolderEntity> availableFolders;
  final List<EditableTermCard> cards;
  final List<FlashcardTermEntity> originalTerms;
  final String? savedModuleId;
  final ModuleEditorValidationError? validationError;
  final String? errorMessage;

  bool get isEditingExisting => moduleId != null;

  int get validCardsCount => cards.where((c) => c.isValid).length;

  ModuleEditorState copyWith({
    ModuleEditorStatus? status,
    String? moduleId,
    String? title,
    String? description,
    String? folderId,
    bool clearFolderId = false,
    bool? isPublic,
    List<FolderEntity>? availableFolders,
    List<EditableTermCard>? cards,
    List<FlashcardTermEntity>? originalTerms,
    String? savedModuleId,
    ModuleEditorValidationError? validationError,
    bool clearValidationError = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return ModuleEditorState(
      status: status ?? this.status,
      moduleId: moduleId ?? this.moduleId,
      title: title ?? this.title,
      description: description ?? this.description,
      folderId: clearFolderId ? null : (folderId ?? this.folderId),
      isPublic: isPublic ?? this.isPublic,
      availableFolders: availableFolders ?? this.availableFolders,
      cards: cards ?? this.cards,
      originalTerms: originalTerms ?? this.originalTerms,
      savedModuleId: savedModuleId ?? this.savedModuleId,
      validationError: clearValidationError
          ? null
          : (validationError ?? this.validationError),
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        moduleId,
        title,
        description,
        folderId,
        isPublic,
        availableFolders,
        cards,
        originalTerms,
        savedModuleId,
        validationError,
        errorMessage,
      ];
}
