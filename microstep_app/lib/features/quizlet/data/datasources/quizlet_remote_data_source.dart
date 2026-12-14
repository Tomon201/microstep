import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/quizlet_entities.dart';
import '../models/quizlet_models.dart';

abstract interface class QuizletRemoteDataSource {
  Future<List<FolderModel>> getFolders({String tab = 'my', String? query});
  Future<Map<String, dynamic>> getFolderDetailRaw(String folderId);
  Future<FolderModel> createFolder({
    required String title,
    String description = '',
    String colorHex = '#0D9488',
    String iconName = 'folder',
    bool isPublic = true,
  });
  Future<FolderModel> updateFolder(
    String folderId,
    Map<String, dynamic> patchData,
  );
  Future<void> deleteFolder(String folderId);
  Future<void> saveFolder(String folderId);
  Future<void> unsaveFolder(String folderId);

  Future<List<ModuleSummaryModel>> getModules({
    String? folderId,
    bool mineOnly = false,
    String? query,
  });
  Future<Map<String, dynamic>> getModuleDetailRaw(
    String moduleId, {
    bool onlyFavorites = false,
    bool shuffle = false,
  });
  Future<Map<String, dynamic>> createModuleRaw({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = true,
    List<TermDraftInput> initialTerms = const [],
  });
  Future<ModuleSummaryModel> updateModule(
    String moduleId,
    Map<String, dynamic> patchData,
  );
  Future<void> deleteModule(String moduleId);

  Future<FlashcardTermModel> addTerm(String moduleId, TermDraftInput draft);
  Future<FlashcardTermModel> updateTerm(
    String moduleId,
    String termId,
    TermDraftInput draft,
  );
  Future<void> deleteTerm(String moduleId, String termId);
  Future<bool> toggleFavoriteTerm(String moduleId, String termId);
  Future<FlashcardTermModel> updateTermStatus(
    String moduleId,
    String termId,
    TermMasteryStatus status,
  );

  Future<SmartImportPreviewModel> previewSmartImportText({
    required String rawText,
    required String termDelimiter,
    required String cardDelimiter,
    bool smartCleanup = true,
  });
  Future<SmartImportPreviewModel> previewSmartImportFile(
    SmartImportFileParams params,
  );
  Future<Map<String, dynamic>> createModuleViaSmartImportTextRaw({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = false,
    required String rawText,
    required String termDelimiter,
    required String cardDelimiter,
    bool smartCleanup = true,
  });
  Future<Map<String, dynamic>> createModuleViaSmartImportFileRaw({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = false,
    required SmartImportFileParams params,
  });
  Future<Map<String, dynamic>> commitSmartImportTextRaw({
    required String moduleId,
    required String rawText,
    required String termDelimiter,
    required String cardDelimiter,
    required bool replaceExisting,
    bool smartCleanup = true,
  });
  Future<Map<String, dynamic>> commitSmartImportFileRaw({
    required String moduleId,
    required SmartImportFileParams params,
  });

  Future<QuizletSessionResultModel> submitStudySession(
    QuizletSessionSubmitParams params,
  );
}

final class QuizletRemoteDataSourceImpl implements QuizletRemoteDataSource {
  const QuizletRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<FolderModel>> getFolders({
    String tab = 'my',
    String? query,
  }) async {
    final list = await _dioClient.get<List<dynamic>>(
      ApiEndpoints.folders,
      queryParameters: {
        'tab': tab,
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      },
    );
    return list
        .whereType<Map>()
        .map((item) => FolderModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Future<Map<String, dynamic>> getFolderDetailRaw(String folderId) =>
      _dioClient.get<Map<String, dynamic>>(ApiEndpoints.folderById(folderId));

  @override
  Future<FolderModel> createFolder({
    required String title,
    String description = '',
    String colorHex = '#0D9488',
    String iconName = 'folder',
    bool isPublic = true,
  }) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.folders,
      data: {
        'title': title.trim(),
        'description': description.trim(),
        'color_hex': colorHex,
        'icon_name': iconName,
        'is_public': isPublic,
      },
    );
    return FolderModel.fromJson(json);
  }

  @override
  Future<FolderModel> updateFolder(
    String folderId,
    Map<String, dynamic> patchData,
  ) async {
    final json = await _dioClient.patch<Map<String, dynamic>>(
      ApiEndpoints.folderById(folderId),
      data: patchData,
    );
    return FolderModel.fromJson(json);
  }

  @override
  Future<void> deleteFolder(String folderId) async {
    await _dioClient.delete<dynamic>(ApiEndpoints.folderById(folderId));
  }

  @override
  Future<void> saveFolder(String folderId) async {
    await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.folderSave(folderId),
    );
  }

  @override
  Future<void> unsaveFolder(String folderId) async {
    await _dioClient.delete<dynamic>(ApiEndpoints.folderSave(folderId));
  }

  @override
  Future<List<ModuleSummaryModel>> getModules({
    String? folderId,
    bool mineOnly = false,
    String? query,
  }) async {
    final list = await _dioClient.get<List<dynamic>>(
      ApiEndpoints.modules,
      queryParameters: {
        'folder_id': ?folderId,
        'mine_only': mineOnly,
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      },
    );
    return list
        .whereType<Map>()
        .map(
          (item) =>
              ModuleSummaryModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  @override
  Future<Map<String, dynamic>> getModuleDetailRaw(
    String moduleId, {
    bool onlyFavorites = false,
    bool shuffle = false,
  }) {
    return _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.moduleById(moduleId),
      queryParameters: {
        'only_favorites': onlyFavorites,
        'shuffle': shuffle,
      },
    );
  }

  @override
  Future<Map<String, dynamic>> createModuleRaw({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = true,
    List<TermDraftInput> initialTerms = const [],
  }) {
    return _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.modules,
      data: {
        'title': title.trim(),
        'description': description.trim(),
        'folder_id': folderId,
        'is_public': isPublic,
        'terms': initialTerms.map(FlashcardTermModel.draftToJson).toList(),
      },
    );
  }

  @override
  Future<ModuleSummaryModel> updateModule(
    String moduleId,
    Map<String, dynamic> patchData,
  ) async {
    final json = await _dioClient.patch<Map<String, dynamic>>(
      ApiEndpoints.moduleById(moduleId),
      data: patchData,
    );
    return ModuleSummaryModel.fromJson(json);
  }

  @override
  Future<void> deleteModule(String moduleId) async {
    await _dioClient.delete<dynamic>(ApiEndpoints.moduleById(moduleId));
  }

  @override
  Future<FlashcardTermModel> addTerm(
    String moduleId,
    TermDraftInput draft,
  ) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.moduleTerms(moduleId),
      data: FlashcardTermModel.draftToJson(draft),
    );
    return FlashcardTermModel.fromJson(json);
  }

  @override
  Future<FlashcardTermModel> updateTerm(
    String moduleId,
    String termId,
    TermDraftInput draft,
  ) async {
    final json = await _dioClient.patch<Map<String, dynamic>>(
      ApiEndpoints.moduleTermById(moduleId, termId),
      data: FlashcardTermModel.draftToJson(draft),
    );
    return FlashcardTermModel.fromJson(json);
  }

  @override
  Future<void> deleteTerm(String moduleId, String termId) async {
    await _dioClient.delete<dynamic>(
      ApiEndpoints.moduleTermById(moduleId, termId),
    );
  }

  @override
  Future<bool> toggleFavoriteTerm(String moduleId, String termId) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.moduleTermFavorite(moduleId, termId),
    );
    return (json['is_favorite'] as bool?) ?? false;
  }

  @override
  Future<FlashcardTermModel> updateTermStatus(
    String moduleId,
    String termId,
    TermMasteryStatus status,
  ) async {
    final json = await _dioClient.patch<Map<String, dynamic>>(
      ApiEndpoints.moduleTermStatus(moduleId, termId),
      data: {'status': status.apiValue},
    );
    return FlashcardTermModel.fromJson(json);
  }

  @override
  Future<SmartImportPreviewModel> previewSmartImportText({
    required String rawText,
    required String termDelimiter,
    required String cardDelimiter,
    bool smartCleanup = true,
  }) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.smartImportPreview,
      data: {
        'raw_text': rawText,
        'term_delimiter': termDelimiter,
        'card_delimiter': cardDelimiter,
        'smart_cleanup': smartCleanup,
      },
    );
    return SmartImportPreviewModel.fromJson(json);
  }

  @override
  Future<SmartImportPreviewModel> previewSmartImportFile(
    SmartImportFileParams params,
  ) async {
    final formData = FormData.fromMap({
      'term_delimiter': params.termDelimiter,
      'card_delimiter': params.cardDelimiter,
      'smart_cleanup': params.smartCleanup,
      'file': MultipartFile.fromBytes(
        params.fileBytes,
        filename: params.fileName,
      ),
    });
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.smartImportPreviewFile,
      data: formData,
    );
    return SmartImportPreviewModel.fromJson(json);
  }

  @override
  Future<Map<String, dynamic>> createModuleViaSmartImportTextRaw({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = false,
    required String rawText,
    required String termDelimiter,
    required String cardDelimiter,
    bool smartCleanup = true,
  }) {
    return _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.smartImportCreate,
      data: {
        'title': title.trim(),
        'description': description.trim(),
        'folder_id': folderId,
        'is_public': isPublic,
        'raw_text': rawText,
        'term_delimiter': termDelimiter,
        'card_delimiter': cardDelimiter,
        'smart_cleanup': smartCleanup,
      },
    );
  }

  @override
  Future<Map<String, dynamic>> createModuleViaSmartImportFileRaw({
    required String title,
    String description = '',
    String? folderId,
    bool isPublic = false,
    required SmartImportFileParams params,
  }) {
    final formData = FormData.fromMap({
      'title': title.trim(),
      'description': description.trim(),
      'folder_id': ?folderId,
      'is_public': isPublic,
      'term_delimiter': params.termDelimiter,
      'card_delimiter': params.cardDelimiter,
      'smart_cleanup': params.smartCleanup,
      'file': MultipartFile.fromBytes(
        params.fileBytes,
        filename: params.fileName,
      ),
    });
    return _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.smartImportCreateFile,
      data: formData,
    );
  }

  @override
  Future<Map<String, dynamic>> commitSmartImportTextRaw({
    required String moduleId,
    required String rawText,
    required String termDelimiter,
    required String cardDelimiter,
    required bool replaceExisting,
    bool smartCleanup = true,
  }) {
    return _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.moduleSmartImport(moduleId),
      data: {
        'raw_text': rawText,
        'term_delimiter': termDelimiter,
        'card_delimiter': cardDelimiter,
        'replace_existing': replaceExisting,
        'smart_cleanup': smartCleanup,
      },
    );
  }

  @override
  Future<Map<String, dynamic>> commitSmartImportFileRaw({
    required String moduleId,
    required SmartImportFileParams params,
  }) {
    final formData = FormData.fromMap({
      'term_delimiter': params.termDelimiter,
      'card_delimiter': params.cardDelimiter,
      'replace_existing': params.replaceExisting,
      'smart_cleanup': params.smartCleanup,
      'file': MultipartFile.fromBytes(
        params.fileBytes,
        filename: params.fileName,
      ),
    });
    return _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.moduleSmartImportFile(moduleId),
      data: formData,
    );
  }

  @override
  Future<QuizletSessionResultModel> submitStudySession(
    QuizletSessionSubmitParams params,
  ) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.moduleSessions(params.moduleId),
      data: {
        'mode': params.mode.apiValue,
        'only_favorites': params.onlyFavorites,
        'total_cards': params.totalCards,
        'learned_count': params.learnedCount,
        'mistakes_count': params.mistakesCount,
        'mastered_term_ids': params.masteredTermIds,
        'learning_term_ids': params.learningTermIds,
        'hard_term_ids': params.hardTermIds,
        'duration_seconds': params.durationSeconds,
      },
    );
    return QuizletSessionResultModel.fromJson(json);
  }
}
