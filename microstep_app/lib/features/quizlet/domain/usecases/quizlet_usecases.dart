import 'package:equatable/equatable.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/quizlet_entities.dart';
import '../repositories/quizlet_repository.dart';

// ---------------------------------------------------------------------------
// FOLDERS
// ---------------------------------------------------------------------------
final class GetFoldersQuery extends Equatable {
  const GetFoldersQuery({this.tab = 'my', this.query});

  final String tab;
  final String? query;

  @override
  List<Object?> get props => [tab, query];
}

class GetFoldersUseCase
    implements UseCase<List<FolderEntity>, GetFoldersQuery> {
  const GetFoldersUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<List<FolderEntity>>> call(GetFoldersQuery params) =>
      _repository.getFolders(tab: params.tab, query: params.query);
}

class GetFolderDetailUseCase implements UseCase<FolderDetailEntity, String> {
  const GetFolderDetailUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<FolderDetailEntity>> call(String folderId) =>
      _repository.getFolderDetail(folderId);
}

final class CreateFolderParams extends Equatable {
  const CreateFolderParams({
    required this.title,
    this.description = '',
    this.colorHex = '#0D9488',
    this.iconName = 'folder',
    this.isPublic = true,
  });

  final String title;
  final String description;
  final String colorHex;
  final String iconName;
  final bool isPublic;

  @override
  List<Object?> get props => [title, description, colorHex, iconName, isPublic];
}

class CreateFolderUseCase
    implements UseCase<FolderEntity, CreateFolderParams> {
  const CreateFolderUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<FolderEntity>> call(CreateFolderParams params) =>
      _repository.createFolder(
        title: params.title,
        description: params.description,
        colorHex: params.colorHex,
        iconName: params.iconName,
        isPublic: params.isPublic,
      );
}

final class UpdateFolderParams extends Equatable {
  const UpdateFolderParams({
    required this.folderId,
    this.title,
    this.description,
    this.colorHex,
    this.iconName,
    this.isPublic,
  });

  final String folderId;
  final String? title;
  final String? description;
  final String? colorHex;
  final String? iconName;
  final bool? isPublic;

  @override
  List<Object?> get props => [
        folderId,
        title,
        description,
        colorHex,
        iconName,
        isPublic,
      ];
}

class UpdateFolderUseCase
    implements UseCase<FolderEntity, UpdateFolderParams> {
  const UpdateFolderUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<FolderEntity>> call(UpdateFolderParams params) =>
      _repository.updateFolder(
        folderId: params.folderId,
        title: params.title,
        description: params.description,
        colorHex: params.colorHex,
        iconName: params.iconName,
        isPublic: params.isPublic,
      );
}

class DeleteFolderUseCase implements UseCase<void, String> {
  const DeleteFolderUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<void>> call(String folderId) =>
      _repository.deleteFolder(folderId);
}

final class ToggleSaveFolderParams extends Equatable {
  const ToggleSaveFolderParams({required this.folderId, required this.save});

  final String folderId;
  final bool save;

  @override
  List<Object?> get props => [folderId, save];
}

class ToggleSaveFolderUseCase
    implements UseCase<void, ToggleSaveFolderParams> {
  const ToggleSaveFolderUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<void>> call(ToggleSaveFolderParams params) =>
      _repository.toggleSaveFolder(
        folderId: params.folderId,
        save: params.save,
      );
}

// ---------------------------------------------------------------------------
// MODULES & FLASHCARD TERMS
// ---------------------------------------------------------------------------
final class GetModulesQuery extends Equatable {
  const GetModulesQuery({this.folderId, this.mineOnly = false, this.query});

  final String? folderId;
  final bool mineOnly;
  final String? query;

  @override
  List<Object?> get props => [folderId, mineOnly, query];
}

class GetModulesUseCase
    implements UseCase<List<ModuleSummaryEntity>, GetModulesQuery> {
  const GetModulesUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<List<ModuleSummaryEntity>>> call(GetModulesQuery params) =>
      _repository.getModules(
        folderId: params.folderId,
        mineOnly: params.mineOnly,
        query: params.query,
      );
}

class GetModuleDetailUseCase implements UseCase<ModuleDetailEntity, String> {
  const GetModuleDetailUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<ModuleDetailEntity>> call(String moduleId) =>
      _repository.getModuleDetail(moduleId);
}

final class CreateModuleParams extends Equatable {
  const CreateModuleParams({
    required this.title,
    this.description = '',
    this.folderId,
    this.isPublic = true,
    this.initialTerms = const [],
  });

  final String title;
  final String description;
  final String? folderId;
  final bool isPublic;
  final List<TermDraftInput> initialTerms;

  @override
  List<Object?> get props => [
        title,
        description,
        folderId,
        isPublic,
        initialTerms,
      ];
}

class CreateModuleUseCase
    implements UseCase<ModuleDetailEntity, CreateModuleParams> {
  const CreateModuleUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<ModuleDetailEntity>> call(CreateModuleParams params) =>
      _repository.createModule(
        title: params.title,
        description: params.description,
        folderId: params.folderId,
        isPublic: params.isPublic,
        initialTerms: params.initialTerms,
      );
}

final class UpdateModuleParams extends Equatable {
  const UpdateModuleParams({
    required this.moduleId,
    this.title,
    this.description,
    this.folderId,
    this.clearFolderId = false,
    this.isPublic,
  });

  final String moduleId;
  final String? title;
  final String? description;
  final String? folderId;
  final bool clearFolderId;
  final bool? isPublic;

  @override
  List<Object?> get props => [
        moduleId,
        title,
        description,
        folderId,
        clearFolderId,
        isPublic,
      ];
}

class UpdateModuleUseCase
    implements UseCase<ModuleSummaryEntity, UpdateModuleParams> {
  const UpdateModuleUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<ModuleSummaryEntity>> call(UpdateModuleParams params) =>
      _repository.updateModule(
        moduleId: params.moduleId,
        title: params.title,
        description: params.description,
        folderId: params.folderId,
        clearFolderId: params.clearFolderId,
        isPublic: params.isPublic,
      );
}

class DeleteModuleUseCase implements UseCase<void, String> {
  const DeleteModuleUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<void>> call(String moduleId) =>
      _repository.deleteModule(moduleId);
}

final class AddTermParams extends Equatable {
  const AddTermParams({required this.moduleId, required this.draft});

  final String moduleId;
  final TermDraftInput draft;

  @override
  List<Object?> get props => [moduleId, draft];
}

class AddTermUseCase implements UseCase<FlashcardTermEntity, AddTermParams> {
  const AddTermUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<FlashcardTermEntity>> call(AddTermParams params) =>
      _repository.addTerm(moduleId: params.moduleId, draft: params.draft);
}

final class UpdateTermParams extends Equatable {
  const UpdateTermParams({
    required this.moduleId,
    required this.termId,
    required this.draft,
  });

  final String moduleId;
  final String termId;
  final TermDraftInput draft;

  @override
  List<Object?> get props => [moduleId, termId, draft];
}

class UpdateTermUseCase
    implements UseCase<FlashcardTermEntity, UpdateTermParams> {
  const UpdateTermUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<FlashcardTermEntity>> call(UpdateTermParams params) =>
      _repository.updateTerm(
        moduleId: params.moduleId,
        termId: params.termId,
        draft: params.draft,
      );
}

final class DeleteTermParams extends Equatable {
  const DeleteTermParams({required this.moduleId, required this.termId});

  final String moduleId;
  final String termId;

  @override
  List<Object?> get props => [moduleId, termId];
}

class DeleteTermUseCase implements UseCase<void, DeleteTermParams> {
  const DeleteTermUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<void>> call(DeleteTermParams params) =>
      _repository.deleteTerm(moduleId: params.moduleId, termId: params.termId);
}

final class ToggleFavoriteTermParams extends Equatable {
  const ToggleFavoriteTermParams({
    required this.moduleId,
    required this.termId,
  });

  final String moduleId;
  final String termId;

  @override
  List<Object?> get props => [moduleId, termId];
}

class ToggleFavoriteTermUseCase
    implements UseCase<bool, ToggleFavoriteTermParams> {
  const ToggleFavoriteTermUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<bool>> call(ToggleFavoriteTermParams params) =>
      _repository.toggleFavoriteTerm(
        moduleId: params.moduleId,
        termId: params.termId,
      );
}

final class UpdateTermStatusParams extends Equatable {
  const UpdateTermStatusParams({
    required this.moduleId,
    required this.termId,
    required this.status,
  });

  final String moduleId;
  final String termId;
  final TermMasteryStatus status;

  @override
  List<Object?> get props => [moduleId, termId, status];
}

class UpdateTermStatusUseCase
    implements UseCase<FlashcardTermEntity, UpdateTermStatusParams> {
  const UpdateTermStatusUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<FlashcardTermEntity>> call(UpdateTermStatusParams params) =>
      _repository.updateTermStatus(
        moduleId: params.moduleId,
        termId: params.termId,
        status: params.status,
      );
}

// ---------------------------------------------------------------------------
// SMART IMPORT & STUDY SESSIONS
// ---------------------------------------------------------------------------
final class SmartImportTextParams extends Equatable {
  const SmartImportTextParams({
    required this.rawText,
    this.termDelimiter = AppConfig.defaultTermDelimiter,
    this.cardDelimiter = AppConfig.defaultCardDelimiter,
    this.smartCleanup = true,
  });

  final String rawText;
  final String termDelimiter;
  final String cardDelimiter;
  final bool smartCleanup;

  @override
  List<Object?> get props => [rawText, termDelimiter, cardDelimiter, smartCleanup];
}

class PreviewSmartImportTextUseCase
    implements UseCase<SmartImportPreviewEntity, SmartImportTextParams> {
  const PreviewSmartImportTextUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<SmartImportPreviewEntity>> call(SmartImportTextParams params) =>
      _repository.previewSmartImportText(
        rawText: params.rawText,
        termDelimiter: params.termDelimiter,
        cardDelimiter: params.cardDelimiter,
        smartCleanup: params.smartCleanup,
      );
}

class PreviewSmartImportFileUseCase
    implements UseCase<SmartImportPreviewEntity, SmartImportFileParams> {
  const PreviewSmartImportFileUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<SmartImportPreviewEntity>> call(SmartImportFileParams params) =>
      _repository.previewSmartImportFile(params);
}

final class SmartImportCreateTextParams extends Equatable {
  const SmartImportCreateTextParams({
    required this.title,
    this.description = '',
    this.folderId,
    this.isPublic = false,
    required this.rawText,
    this.termDelimiter = AppConfig.defaultTermDelimiter,
    this.cardDelimiter = AppConfig.defaultCardDelimiter,
    this.smartCleanup = true,
  });

  final String title;
  final String description;
  final String? folderId;
  final bool isPublic;
  final String rawText;
  final String termDelimiter;
  final String cardDelimiter;
  final bool smartCleanup;

  @override
  List<Object?> get props => [
        title,
        description,
        folderId,
        isPublic,
        rawText,
        termDelimiter,
        cardDelimiter,
        smartCleanup,
      ];
}

class CreateModuleViaSmartImportTextUseCase
    implements UseCase<ModuleDetailEntity, SmartImportCreateTextParams> {
  const CreateModuleViaSmartImportTextUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<ModuleDetailEntity>> call(SmartImportCreateTextParams params) =>
      _repository.createModuleViaSmartImportText(
        title: params.title,
        description: params.description,
        folderId: params.folderId,
        isPublic: params.isPublic,
        rawText: params.rawText,
        termDelimiter: params.termDelimiter,
        cardDelimiter: params.cardDelimiter,
        smartCleanup: params.smartCleanup,
      );
}

final class SmartImportCreateFileParams extends Equatable {
  const SmartImportCreateFileParams({
    required this.title,
    this.description = '',
    this.folderId,
    this.isPublic = false,
    required this.fileParams,
  });

  final String title;
  final String description;
  final String? folderId;
  final bool isPublic;
  final SmartImportFileParams fileParams;

  @override
  List<Object?> get props => [
        title,
        description,
        folderId,
        isPublic,
        fileParams,
      ];
}

class CreateModuleViaSmartImportFileUseCase
    implements UseCase<ModuleDetailEntity, SmartImportCreateFileParams> {
  const CreateModuleViaSmartImportFileUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<ModuleDetailEntity>> call(SmartImportCreateFileParams params) =>
      _repository.createModuleViaSmartImportFile(
        title: params.title,
        description: params.description,
        folderId: params.folderId,
        isPublic: params.isPublic,
        params: params.fileParams,
      );
}

final class SmartImportCommitTextParams extends Equatable {
  const SmartImportCommitTextParams({
    required this.moduleId,
    required this.rawText,
    this.termDelimiter = AppConfig.defaultTermDelimiter,
    this.cardDelimiter = AppConfig.defaultCardDelimiter,
    this.replaceExisting = false,
    this.smartCleanup = true,
  });

  final String moduleId;
  final String rawText;
  final String termDelimiter;
  final String cardDelimiter;
  final bool replaceExisting;
  final bool smartCleanup;

  @override
  List<Object?> get props => [
        moduleId,
        rawText,
        termDelimiter,
        cardDelimiter,
        replaceExisting,
        smartCleanup,
      ];
}

class CommitSmartImportTextUseCase
    implements UseCase<ModuleDetailEntity, SmartImportCommitTextParams> {
  const CommitSmartImportTextUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<ModuleDetailEntity>> call(SmartImportCommitTextParams params) =>
      _repository.commitSmartImportText(
        moduleId: params.moduleId,
        rawText: params.rawText,
        termDelimiter: params.termDelimiter,
        cardDelimiter: params.cardDelimiter,
        replaceExisting: params.replaceExisting,
        smartCleanup: params.smartCleanup,
      );
}

final class SmartImportCommitFileParams extends Equatable {
  const SmartImportCommitFileParams({
    required this.moduleId,
    required this.fileParams,
  });

  final String moduleId;
  final SmartImportFileParams fileParams;

  @override
  List<Object?> get props => [moduleId, fileParams];
}

class CommitSmartImportFileUseCase
    implements UseCase<ModuleDetailEntity, SmartImportCommitFileParams> {
  const CommitSmartImportFileUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<ModuleDetailEntity>> call(SmartImportCommitFileParams params) =>
      _repository.commitSmartImportFile(
        moduleId: params.moduleId,
        params: params.fileParams,
      );
}

class SubmitQuizletSessionUseCase
    implements UseCase<QuizletSessionResultEntity, QuizletSessionSubmitParams> {
  const SubmitQuizletSessionUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<QuizletSessionResultEntity>> call(
    QuizletSessionSubmitParams params,
  ) =>
      _repository.submitStudySession(params);
}
