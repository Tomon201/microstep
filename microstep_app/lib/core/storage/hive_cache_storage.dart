import 'dart:convert';

import 'package:hive_ce_flutter/hive_flutter.dart';

import '../config/app_config.dart';
import '../errors/exceptions.dart';

/// Offline local database powered by Hive (Plan v9 section 4):
/// Stores downloaded courses (with 5-min lessons, quizzes & key_terms),
/// Quizlet folders & modules (with word mastery statuses & favorites),
/// local mistakes queue, and pending offline mutations for `/sync/offline`.
class HiveCacheStorage {
  HiveCacheStorage({
    required Box<String> coursesBox,
    required Box<String> quizletBox,
    required Box<String> mistakesBox,
    required Box<String> syncQueueBox,
  })  : _coursesBox = coursesBox,
        _quizletBox = quizletBox,
        _mistakesBox = mistakesBox,
        _syncQueueBox = syncQueueBox;

  final Box<String> _coursesBox;
  final Box<String> _quizletBox;
  final Box<String> _mistakesBox;
  final Box<String> _syncQueueBox;

  /// Initializes Hive for Flutter across Android/iOS/Web/Desktop and opens v9 boxes.
  static Future<HiveCacheStorage> init() async {
    await Hive.initFlutter();
    final results = await Future.wait([
      Hive.openBox<String>(AppConfig.coursesBoxName),
      Hive.openBox<String>(AppConfig.quizletBoxName),
      Hive.openBox<String>(AppConfig.mistakesBoxName),
      Hive.openBox<String>(AppConfig.syncQueueBoxName),
    ]);
    return HiveCacheStorage(
      coursesBox: results[0],
      quizletBox: results[1],
      mistakesBox: results[2],
      syncQueueBox: results[3],
    );
  }

  // --- Generic JSON helpers ---
  Map<String, dynamic>? _readMap(Box<String> box, String key) {
    final raw = box.get(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (e) {
      throw CacheException('Не удалось прочитать кэш ($key): $e');
    }
  }

  List<Map<String, dynamic>> _readList(Box<String> box, String key) {
    final raw = box.get(key);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (e) {
      throw CacheException('Не удалось прочитать список из кэша ($key): $e');
    }
  }

  Future<void> _writeJson(Box<String> box, String key, Object value) =>
      box.put(key, jsonEncode(value));

  // --- Courses & Offline Bundles ---
  static const String _feedSnapshotKey = 'courses_feed_snapshot';

  Future<void> saveFeedSnapshot(Map<String, dynamic> json) =>
      _writeJson(_coursesBox, _feedSnapshotKey, json);

  Map<String, dynamic>? getFeedSnapshot() =>
      _readMap(_coursesBox, _feedSnapshotKey);

  Future<void> saveCourseOfflineBundle(
    String courseId,
    Map<String, dynamic> bundleJson,
  ) =>
      _writeJson(_coursesBox, 'bundle_$courseId', bundleJson);

  Map<String, dynamic>? getCourseOfflineBundle(String courseId) =>
      _readMap(_coursesBox, 'bundle_$courseId');

  List<Map<String, dynamic>> getAllOfflineCourseBundles() {
    final bundles = <Map<String, dynamic>>[];
    for (final key in _coursesBox.keys) {
      if (key is String && key.startsWith('bundle_')) {
        final item = _readMap(_coursesBox, key);
        if (item != null) bundles.add(item);
      }
    }
    return bundles;
  }

  Future<void> removeCourseOfflineBundle(String courseId) =>
      _coursesBox.delete('bundle_$courseId');

  // --- Quizlet Folders, Modules, 3-Color Mastery & Favorites ---
  Future<void> saveFoldersSnapshot(
    String tab,
    List<Map<String, dynamic>> foldersJson,
  ) =>
      _writeJson(_quizletBox, 'folders_$tab', foldersJson);

  List<Map<String, dynamic>> getFoldersSnapshot(String tab) =>
      _readList(_quizletBox, 'folders_$tab');

  Future<void> saveFolderDetail(
    String folderId,
    Map<String, dynamic> folderJson,
  ) =>
      _writeJson(_quizletBox, 'folder_detail_$folderId', folderJson);

  Map<String, dynamic>? getFolderDetail(String folderId) =>
      _readMap(_quizletBox, 'folder_detail_$folderId');

  Future<void> removeFolderDetail(String folderId) =>
      _quizletBox.delete('folder_detail_$folderId');

  Future<void> saveModuleDetail(
    String moduleId,
    Map<String, dynamic> moduleJson,
  ) =>
      _writeJson(_quizletBox, 'module_$moduleId', moduleJson);

  Map<String, dynamic>? getModuleDetail(String moduleId) =>
      _readMap(_quizletBox, 'module_$moduleId');

  Future<void> removeModuleDetail(String moduleId) =>
      _quizletBox.delete('module_$moduleId');

  List<Map<String, dynamic>> getAllCachedModules() {
    final modules = <Map<String, dynamic>>[];
    for (final key in _quizletBox.keys) {
      if (key is String && key.startsWith('module_')) {
        final item = _readMap(_quizletBox, key);
        if (item != null) modules.add(item);
      }
    }
    return modules;
  }

  // --- Mistakes Workout («Работа над ошибками») ---
  static const String _mistakesQueueKey = 'mistakes_workout_queue';

  Future<void> saveMistakesQueue(Map<String, dynamic> queueJson) =>
      _writeJson(_mistakesBox, _mistakesQueueKey, queueJson);

  Map<String, dynamic>? getMistakesQueue() =>
      _readMap(_mistakesBox, _mistakesQueueKey);

  // --- Pending Offline Sync Queue (`/api/v1/sync/offline`) ---
  static const String _pendingLessonsKey = 'pending_completed_lessons';
  static const String _pendingFavoritesKey = 'pending_favorite_toggles';
  static const String _pendingTermStatusesKey = 'pending_term_statuses';
  static const String _pendingResolvedMistakesKey = 'pending_resolved_mistakes';
  static const String _pendingQuizletSessionsKey = 'pending_quizlet_sessions';

  List<Map<String, dynamic>> getPendingCompletedLessons() =>
      _readList(_syncQueueBox, _pendingLessonsKey);

  Future<void> enqueueCompletedLesson(Map<String, dynamic> item) async {
    final current = getPendingCompletedLessons()
      ..removeWhere((e) => e['lesson_id'] == item['lesson_id'])
      ..add(item);
    await _writeJson(_syncQueueBox, _pendingLessonsKey, current);
  }

  List<Map<String, dynamic>> getPendingFavoriteToggles() =>
      _readList(_syncQueueBox, _pendingFavoritesKey);

  Future<void> enqueueFavoriteToggle({
    required String termId,
    required bool isFavorite,
  }) async {
    final current = getPendingFavoriteToggles()
      ..removeWhere((e) => e['term_id'] == termId)
      ..add({'term_id': termId, 'is_favorite': isFavorite});
    await _writeJson(_syncQueueBox, _pendingFavoritesKey, current);
  }

  List<Map<String, dynamic>> getPendingTermStatusUpdates() =>
      _readList(_syncQueueBox, _pendingTermStatusesKey);

  Future<void> enqueueTermStatusUpdate({
    required String termId,
    required String status,
  }) async {
    final current = getPendingTermStatusUpdates()
      ..removeWhere((e) => e['term_id'] == termId)
      ..add({'term_id': termId, 'status': status});
    await _writeJson(_syncQueueBox, _pendingTermStatusesKey, current);
  }

  List<String> getPendingResolvedMistakeIds() {
    final raw = _syncQueueBox.get(_pendingResolvedMistakesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded.whereType<String>().toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> enqueueResolvedMistakeIds(List<String> ids) async {
    final merged = {...getPendingResolvedMistakeIds(), ...ids}.toList();
    await _writeJson(_syncQueueBox, _pendingResolvedMistakesKey, merged);
  }

  List<Map<String, dynamic>> getPendingQuizletSessions() =>
      _readList(_syncQueueBox, _pendingQuizletSessionsKey);

  Future<void> enqueueQuizletSession(Map<String, dynamic> sessionJson) async {
    final current = [...getPendingQuizletSessions(), sessionJson];
    await _writeJson(_syncQueueBox, _pendingQuizletSessionsKey, current);
  }

  bool get hasPendingSyncItems =>
      getPendingCompletedLessons().isNotEmpty ||
      getPendingFavoriteToggles().isNotEmpty ||
      getPendingTermStatusUpdates().isNotEmpty ||
      getPendingResolvedMistakeIds().isNotEmpty ||
      getPendingQuizletSessions().isNotEmpty;

  int get pendingSyncCount =>
      getPendingCompletedLessons().length +
      getPendingFavoriteToggles().length +
      getPendingTermStatusUpdates().length +
      getPendingResolvedMistakeIds().length +
      getPendingQuizletSessions().length;

  int get cachedCoursesCount => getAllOfflineCourseBundles().length;

  int get cachedModulesCount => getAllCachedModules().length;

  Future<void> clearPendingSyncQueue() async {
    await _syncQueueBox.clear();
  }

  Future<void> clearCachedContentOnly() async {
    await Future.wait([
      _coursesBox.clear(),
      _quizletBox.clear(),
      _mistakesBox.clear(),
    ]);
  }

  Future<void> clearAllUserCaches() async {
    await Future.wait([
      _coursesBox.clear(),
      _quizletBox.clear(),
      _mistakesBox.clear(),
      _syncQueueBox.clear(),
    ]);
  }
}
