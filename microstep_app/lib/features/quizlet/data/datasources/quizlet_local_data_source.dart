import 'dart:math';

import '../../../../core/storage/hive_cache_storage.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../domain/entities/quizlet_entities.dart';
import '../models/quizlet_models.dart';

/// Local Hive + SharedPreferences DataSource enabling full offline Quizlet
/// flashcards, favorites filtering, 3-color mastery tracking, and offline sync queueing.
class QuizletLocalDataSource {
  const QuizletLocalDataSource({
    required HiveCacheStorage hiveCache,
    required PreferencesStorage preferences,
  })  : _hive = hiveCache,
        _prefs = preferences;

  final HiveCacheStorage _hive;
  final PreferencesStorage _prefs;

  Future<void> cacheFolders(String tab, List<FolderModel> folders) =>
      _hive.saveFoldersSnapshot(
        tab,
        folders.map((f) => f.toJson()).toList(),
      );

  List<FolderModel> getCachedFolders(String tab) =>
      _hive.getFoldersSnapshot(tab).map(FolderModel.fromJson).toList();

  Future<FolderDetailModel> cacheFolderDetailRaw(
    String folderId,
    Map<String, dynamic> raw,
  ) async {
    await _hive.saveFolderDetail(folderId, raw);
    return FolderDetailModel.fromJson(raw);
  }

  FolderDetailModel? getCachedFolderDetail(String folderId) {
    final raw = _hive.getFolderDetail(folderId);
    return raw != null ? FolderDetailModel.fromJson(raw) : null;
  }

  Future<void> removeCachedFolderDetail(String folderId) =>
      _hive.removeFolderDetail(folderId);

  Future<void> removeCachedModuleDetail(String moduleId) =>
      _hive.removeModuleDetail(moduleId);

  Future<ModuleDetailModel> cacheModuleDetailRaw(
    String moduleId,
    Map<String, dynamic> raw,
  ) async {
    await _hive.saveModuleDetail(moduleId, raw);
    await _prefs.setLastContinueItemJson({
      'item_type': 'module',
      'id': moduleId,
      'title': raw['title'] ?? '',
      'subtitle': 'Карточки: ${(raw['terms_count'] as num?)?.toInt() ?? 0} слов',
      'cover_url': null,
      'progress_percent':
          ((raw['mastery'] as Map?)?['mastered_percent'] as num?)?.toDouble() ??
              0.0,
      'next_lesson_id': null,
    });
    return ModuleDetailModel.fromJson(raw);
  }

  ModuleDetailModel? getCachedModuleDetail(
    String moduleId, {
    bool onlyFavorites = false,
    bool shuffle = false,
  }) {
    final raw = _hive.getModuleDetail(moduleId);
    if (raw == null) return null;
    final model = ModuleDetailModel.fromJson(raw, isFromOfflineCache: true);
    var filtered = onlyFavorites
        ? model.terms.where((t) => t.isFavorite).toList()
        : [...model.terms];
    if (shuffle) {
      filtered.shuffle(Random());
    }
    return ModuleDetailModel(
      id: model.id,
      ownerId: model.ownerId,
      ownerName: model.ownerName,
      folderId: model.folderId,
      title: model.title,
      description: model.description,
      isPublic: model.isPublic,
      termsCount: model.termsCount,
      favoritesCount: model.favoritesCount,
      mastery: model.mastery,
      createdAt: model.createdAt,
      terms: filtered,
      isFromOfflineCache: true,
    );
  }

  List<ModuleSummaryModel> getAllCachedModuleSummaries() =>
      _hive.getAllCachedModules().map(ModuleSummaryModel.fromJson).toList();

  Future<bool?> toggleFavoriteOffline({
    required String moduleId,
    required String termId,
  }) async {
    final raw = _hive.getModuleDetail(moduleId);
    if (raw == null) return null;
    final current = ModuleDetailModel.fromJson(raw);
    bool? newFavValue;
    final updatedTerms = current.terms.map((term) {
      if (term.id == termId) {
        newFavValue = !term.isFavorite;
        return term.copyWith(isFavorite: newFavValue);
      }
      return term;
    }).toList();

    if (newFavValue == null) return null;
    final updatedEntity = current.copyWithTerms(updatedTerms);
    await _hive.saveModuleDetail(
      moduleId,
      ModuleDetailModel.entityToJson(updatedEntity),
    );
    await _hive.enqueueFavoriteToggle(
      termId: termId,
      isFavorite: newFavValue!,
    );
    return newFavValue;
  }

  Future<FlashcardTermEntity?> updateTermStatusOffline({
    required String moduleId,
    required String termId,
    required TermMasteryStatus status,
  }) async {
    final raw = _hive.getModuleDetail(moduleId);
    if (raw == null) return null;
    final current = ModuleDetailModel.fromJson(raw);
    FlashcardTermEntity? modifiedTerm;
    final updatedTerms = current.terms.map((term) {
      if (term.id == termId) {
        modifiedTerm = term.copyWith(masteryStatus: status);
        return modifiedTerm!;
      }
      return term;
    }).toList();

    if (modifiedTerm == null) return null;
    final updatedEntity = current.copyWithTerms(updatedTerms);
    await _hive.saveModuleDetail(
      moduleId,
      ModuleDetailModel.entityToJson(updatedEntity),
    );
    await _hive.enqueueTermStatusUpdate(
      termId: termId,
      status: status.apiValue,
    );
    return modifiedTerm;
  }

  Future<QuizletSessionResultEntity> recordOfflineStudySession(
    QuizletSessionSubmitParams params,
  ) async {
    final masteredSet = params.masteredTermIds.toSet();
    final learningSet = {
      ...params.learningTermIds,
      ...params.hardTermIds,
    }..removeAll(masteredSet);

    final hardTerms = <FlashcardTermEntity>[];
    var mastery = const ModuleMasteryBreakdownEntity();

    final raw = _hive.getModuleDetail(params.moduleId);
    if (raw != null) {
      final current = ModuleDetailModel.fromJson(raw);
      final updatedTerms = current.terms.map((t) {
        if (masteredSet.contains(t.id)) {
          return t.copyWith(masteryStatus: TermMasteryStatus.mastered);
        }
        if (learningSet.contains(t.id)) {
          if (params.hardTermIds.contains(t.id)) {
            hardTerms.add(t.copyWith(masteryStatus: TermMasteryStatus.learning));
          }
          return t.copyWith(masteryStatus: TermMasteryStatus.learning);
        }
        return t;
      }).toList();

      final updatedModule = current.copyWithTerms(updatedTerms);
      mastery = updatedModule.mastery;
      await _hive.saveModuleDetail(
        params.moduleId,
        ModuleDetailModel.entityToJson(updatedModule),
      );
    }

    await _hive.enqueueQuizletSession({
      'module_id': params.moduleId,
      'mode': params.mode.apiValue,
      'only_favorites': params.onlyFavorites,
      'total_cards': params.totalCards,
      'learned_count': params.learnedCount,
      'mistakes_count': params.mistakesCount,
      'mastered_term_ids': params.masteredTermIds,
      'learning_term_ids': params.learningTermIds,
      'hard_term_ids': params.hardTermIds,
      'duration_seconds': params.durationSeconds,
    });

    return QuizletSessionResultEntity(
      sessionId: 'offline_${DateTime.now().millisecondsSinceEpoch}',
      learnedCount: params.learnedCount,
      mistakesCount: params.mistakesCount,
      hardTerms: hardTerms,
      mastery: mastery,
      xpAwarded: 15,
      newXpTotal: 0,
      level: 1,
      leveledUp: false,
      streakBonusAwarded: 0,
      currentStreak: 0,
      coinsBalance: 0,
      queuedOffline: true,
    );
  }
}
