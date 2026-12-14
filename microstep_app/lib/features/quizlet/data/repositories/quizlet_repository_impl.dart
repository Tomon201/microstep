import '../../../../core/config/app_config.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/quizlet_entities.dart';
import '../../domain/repositories/quizlet_repository.dart';
import '../datasources/quizlet_local_data_source.dart';
import '../datasources/quizlet_remote_data_source.dart';
import '../models/quizlet_models.dart';

final class QuizletRepositoryImpl implements QuizletRepository {
  const QuizletRepositoryImpl({
    required QuizletRemoteDataSource remoteDataSource,
    required QuizletLocalDataSource localDataSource,
  })  : _remote = remoteDataSource,
        _local = localDataSource;

  final QuizletRemoteDataSource _remote;
  final QuizletLocalDataSource _local;

  @override
  Future<Result<List<FolderEntity>>> getFolders({
    String tab = 'my',
    String? query,
  }) async {
    try {
      final folders = await _remote.getFolders(tab: tab, query: query);
      if (query == null || query.isEmpty) {
        await _local.cacheFolders(tab, folders);
      }
      return Success(folders);
    } on NetworkException catch (e) {
      final cached = _local.getCachedFolders(tab);
      if (cached.isNotEmpty) return Success(cached);
      return Err(Failure.fromException(e));
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<FolderDetailEntity>> getFolderDetail(String folderId) async {
    try {
      final raw = await _remote.getFolderDetailRaw(folderId);
      final cached = await _local.cacheFolderDetailRaw(folderId, raw);
      return Success(cached);
    } on NetworkException catch (e) {
      final offline = _local.getCachedFolderDetail(folderId);
      if (offline != null) return Success(offline);
      return Err(Failure.fromException(e));
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<FolderEntity>> createFolder({
    required String title,
    String description = '',
    String colorHex = '#0D9488',
    String iconName = 'folder',
    bool isPublic = true,
  }) async {
    try {
      final created = await _remote.createFolder(
        title: title,
        description: description,
        colorHex: colorHex,
        iconName: iconName,
        isPublic: isPublic,
      );
      return Success(created);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<FolderEntity>> updateFolder({
    required String folderId,
    String? title,
    String? description,
    String? colorHex,
    String? iconName,
    bool? isPublic,
  }) async {
    try {
      final updated = await _remote.updateFolder(folderId, {
        if (title != null) 'title': title.trim(),
        if (description != null) 'description': description.trim(),
        if (colorHex != null) 'color_hex': colorHex.trim(),
        if (iconName != null) 'icon_name': iconName.trim(),
        'is_public': ?isPublic,
      });
      return Success(updated);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<void>> deleteFolder(String folderId) async {
    try {
      await _remote.deleteFolder(folderId);
      await _local.removeCachedFolderDetail(folderId);
      return const Success(null);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<void>> toggleSaveFolder({
    required String folderId,
    required bool save,
  }) async {
    try {
      if (save) {
        await _remote.saveFolder(folderId);
      } else {
        await _remote.unsaveFolder(folderId);
      }
      return const Success(null);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<List<ModuleSummaryEntity>>> getModules({
    String? folderId,
    bool mineOnly = false,
    String? query,
  }) async {
    try {
      final modules = await _remote.getModules(
        folderId: folderId,
        mineOnly: mineOnly,
        query: query,
      );
      return Success(modules);
    } on NetworkException catch (e) {
      final cached = _local.getAllCachedModuleSummaries();
      if (cached.isNotEmpty) {
        final filtered = folderId == null
            ? cached
            : cached.where((m) => m.folderId == folderId).toList();
        return Success(filtered);
      }
      return Err(Failure.fromException(e));
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<ModuleDetailEntity>> getModuleDetail(
    String moduleId, {
    bool onlyFavorites = false,
    bool shuffle = false,
  }) async {
    try {
      final raw = await _remote.getModuleDetailRaw(
        moduleId,
        onlyFavorites: onlyFavorites,
        shuffle: shuffle,
      );
      if (!onlyFavorites && !shuffle) {
        final cached = await _local.cacheModuleDetailRaw(moduleId, raw);
        return Success(cached);
      }
      return Success(ModuleDetailModel.fromJson(raw));
    } on NetworkException catch (e) {
      final offline = _local.getCachedModuleDetail(
        moduleId,
        onlyFavorites: onlyFavorites,
        shuffle: shuffle,
      );
      if (offline != null) return Success(offline);
      return Err(Failure.fromException(e));
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<ModuleDetailEntity>> createModule({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = true,
    List<TermDraftInput> initialTerms = const [],
  }) async {
    try {
      final raw = await _remote.createModuleRaw(
        title: title,
        description: description,
        folderId: folderId,
        isPublic: isPublic,
        initialTerms: initialTerms,
      );
      final cached = await _local.cacheModuleDetailRaw(
        raw['id'] as String,
        raw,
      );
      return Success(cached);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<ModuleSummaryEntity>> updateModule({
    required String moduleId,
    String? title,
    String? description,
    String? folderId,
    bool clearFolderId = false,
    bool? isPublic,
  }) async {
    try {
      final updated = await _remote.updateModule(moduleId, {
        if (title != null) 'title': title.trim(),
        if (description != null) 'description': description.trim(),
        if (clearFolderId)
          'folder_id': null
        else
          'folder_id': ?folderId,
        'is_public': ?isPublic,
      });
      return Success(updated);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<void>> deleteModule(String moduleId) async {
    try {
      await _remote.deleteModule(moduleId);
      await _local.removeCachedModuleDetail(moduleId);
      return const Success(null);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<FlashcardTermEntity>> addTerm({
    required String moduleId,
    required TermDraftInput draft,
  }) async {
    try {
      final term = await _remote.addTerm(moduleId, draft);
      return Success(term);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<FlashcardTermEntity>> updateTerm({
    required String moduleId,
    required String termId,
    required TermDraftInput draft,
  }) async {
    try {
      final term = await _remote.updateTerm(moduleId, termId, draft);
      return Success(term);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<void>> deleteTerm({
    required String moduleId,
    required String termId,
  }) async {
    try {
      await _remote.deleteTerm(moduleId, termId);
      return const Success(null);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<bool>> toggleFavoriteTerm({
    required String moduleId,
    required String termId,
  }) async {
    try {
      final isFav = await _remote.toggleFavoriteTerm(moduleId, termId);
      return Success(isFav);
    } on NetworkException catch (e) {
      final offlineFav = await _local.toggleFavoriteOffline(
        moduleId: moduleId,
        termId: termId,
      );
      if (offlineFav != null) return Success(offlineFav);
      return Err(Failure.fromException(e));
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<FlashcardTermEntity>> updateTermStatus({
    required String moduleId,
    required String termId,
    required TermMasteryStatus status,
  }) async {
    try {
      final updated = await _remote.updateTermStatus(moduleId, termId, status);
      return Success(updated);
    } on NetworkException catch (e) {
      final offlineUpdated = await _local.updateTermStatusOffline(
        moduleId: moduleId,
        termId: termId,
        status: status,
      );
      if (offlineUpdated != null) return Success(offlineUpdated);
      return Err(Failure.fromException(e));
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<SmartImportPreviewEntity>> previewSmartImportText({
    required String rawText,
    String termDelimiter = AppConfig.defaultTermDelimiter,
    String cardDelimiter = AppConfig.defaultCardDelimiter,
    bool smartCleanup = true,
  }) async {
    try {
      final preview = await _remote.previewSmartImportText(
        rawText: rawText,
        termDelimiter: termDelimiter,
        cardDelimiter: cardDelimiter,
        smartCleanup: smartCleanup,
      );
      return Success(preview);
    } on NetworkException {
      return Success(
        SmartImportPreviewEntity.parseLocally(
          rawText: rawText,
          termDelimiter: termDelimiter,
          cardDelimiter: cardDelimiter,
          smartCleanup: smartCleanup,
        ),
      );
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<SmartImportPreviewEntity>> previewSmartImportFile(
    SmartImportFileParams params,
  ) async {
    try {
      final preview = await _remote.previewSmartImportFile(params);
      return Success(preview);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<ModuleDetailEntity>> createModuleViaSmartImportText({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = false,
    required String rawText,
    String termDelimiter = AppConfig.defaultTermDelimiter,
    String cardDelimiter = AppConfig.defaultCardDelimiter,
    bool smartCleanup = true,
  }) async {
    try {
      final raw = await _remote.createModuleViaSmartImportTextRaw(
        title: title,
        description: description,
        folderId: folderId,
        isPublic: isPublic,
        rawText: rawText,
        termDelimiter: termDelimiter,
        cardDelimiter: cardDelimiter,
        smartCleanup: smartCleanup,
      );
      final cached = await _local.cacheModuleDetailRaw(
        raw['id'] as String,
        raw,
      );
      return Success(cached);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<ModuleDetailEntity>> createModuleViaSmartImportFile({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = false,
    required SmartImportFileParams params,
  }) async {
    try {
      final raw = await _remote.createModuleViaSmartImportFileRaw(
        title: title,
        description: description,
        folderId: folderId,
        isPublic: isPublic,
        params: params,
      );
      final cached = await _local.cacheModuleDetailRaw(
        raw['id'] as String,
        raw,
      );
      return Success(cached);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<ModuleDetailEntity>> commitSmartImportText({
    required String moduleId,
    required String rawText,
    String termDelimiter = AppConfig.defaultTermDelimiter,
    String cardDelimiter = AppConfig.defaultCardDelimiter,
    bool replaceExisting = false,
    bool smartCleanup = true,
  }) async {
    try {
      final raw = await _remote.commitSmartImportTextRaw(
        moduleId: moduleId,
        rawText: rawText,
        termDelimiter: termDelimiter,
        cardDelimiter: cardDelimiter,
        replaceExisting: replaceExisting,
        smartCleanup: smartCleanup,
      );
      final cached = await _local.cacheModuleDetailRaw(moduleId, raw);
      return Success(cached);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<ModuleDetailEntity>> commitSmartImportFile({
    required String moduleId,
    required SmartImportFileParams params,
  }) async {
    try {
      final raw = await _remote.commitSmartImportFileRaw(
        moduleId: moduleId,
        params: params,
      );
      final cached = await _local.cacheModuleDetailRaw(moduleId, raw);
      return Success(cached);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<QuizletSessionResultEntity>> submitStudySession(
    QuizletSessionSubmitParams params,
  ) async {
    try {
      final res = await _remote.submitStudySession(params);
      return Success(res);
    } on NetworkException {
      final offlineRes = await _local.recordOfflineStudySession(params);
      return Success(offlineRes);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }
}
