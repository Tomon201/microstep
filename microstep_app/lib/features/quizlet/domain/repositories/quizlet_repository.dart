import '../../../../core/config/app_config.dart';
import '../../../../core/errors/failures.dart';
import '../entities/quizlet_entities.dart';

abstract interface class QuizletRepository {
  // --- Folders ---
  Future<Result<List<FolderEntity>>> getFolders({
    String tab = 'my', // 'my' | 'public'
    String? query,
  });

  Future<Result<FolderDetailEntity>> getFolderDetail(String folderId);

  Future<Result<FolderEntity>> createFolder({
    required String title,
    String description = '',
    String colorHex = '#0D9488',
    String iconName = 'folder',
    bool isPublic = true,
  });

  Future<Result<FolderEntity>> updateFolder({
    required String folderId,
    String? title,
    String? description,
    String? colorHex,
    String? iconName,
    bool? isPublic,
  });

  Future<Result<void>> deleteFolder(String folderId);

  Future<Result<void>> toggleSaveFolder({
    required String folderId,
    required bool save,
  });

  // --- Modules ---
  Future<Result<List<ModuleSummaryEntity>>> getModules({
    String? folderId,
    bool mineOnly = false,
    String? query,
  });

  Future<Result<ModuleDetailEntity>> getModuleDetail(
    String moduleId, {
    bool onlyFavorites = false,
    bool shuffle = false,
  });

  Future<Result<ModuleDetailEntity>> createModule({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = true,
    List<TermDraftInput> initialTerms = const [],
  });

  Future<Result<ModuleSummaryEntity>> updateModule({
    required String moduleId,
    String? title,
    String? description,
    String? folderId,
    bool clearFolderId = false,
    bool? isPublic,
  });

  Future<Result<void>> deleteModule(String moduleId);

  // --- Terms, Favorites & 3-Color Mastery Status ---
  Future<Result<FlashcardTermEntity>> addTerm({
    required String moduleId,
    required TermDraftInput draft,
  });

  Future<Result<FlashcardTermEntity>> updateTerm({
    required String moduleId,
    required String termId,
    required TermDraftInput draft,
  });

  Future<Result<void>> deleteTerm({
    required String moduleId,
    required String termId,
  });

  Future<Result<bool>> toggleFavoriteTerm({
    required String moduleId,
    required String termId,
  });

  Future<Result<FlashcardTermEntity>> updateTermStatus({
    required String moduleId,
    required String termId,
    required TermMasteryStatus status,
  });

  // --- Smart Import ([niko] / custom delimiter / .txt / .csv) ---
  Future<Result<SmartImportPreviewEntity>> previewSmartImportText({
    required String rawText,
    String termDelimiter = AppConfig.defaultTermDelimiter,
    String cardDelimiter = AppConfig.defaultCardDelimiter,
    bool smartCleanup = true,
  });

  Future<Result<SmartImportPreviewEntity>> previewSmartImportFile(
    SmartImportFileParams params,
  );

  Future<Result<ModuleDetailEntity>> createModuleViaSmartImportText({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = false,
    required String rawText,
    String termDelimiter = AppConfig.defaultTermDelimiter,
    String cardDelimiter = AppConfig.defaultCardDelimiter,
    bool smartCleanup = true,
  });

  Future<Result<ModuleDetailEntity>> createModuleViaSmartImportFile({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = false,
    required SmartImportFileParams params,
  });

  Future<Result<ModuleDetailEntity>> commitSmartImportText({
    required String moduleId,
    required String rawText,
    String termDelimiter = AppConfig.defaultTermDelimiter,
    String cardDelimiter = AppConfig.defaultCardDelimiter,
    bool replaceExisting = false,
    bool smartCleanup = true,
  });

  Future<Result<ModuleDetailEntity>> commitSmartImportFile({
    required String moduleId,
    required SmartImportFileParams params,
  });

  // --- Quizlet Study Sessions (Flashcards, Learn, Match) ---
  Future<Result<QuizletSessionResultEntity>> submitStudySession(
    QuizletSessionSubmitParams params,
  );
}
