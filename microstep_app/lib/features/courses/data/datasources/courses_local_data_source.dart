import '../../../../core/storage/hive_cache_storage.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../domain/entities/lesson_entities.dart';
import '../models/course_models.dart';
import '../models/lesson_models.dart';

/// Local Hive + SharedPreferences DataSource for offline courses & 5-minute lessons.
class CoursesLocalDataSource {
  const CoursesLocalDataSource({
    required HiveCacheStorage hiveCache,
    required PreferencesStorage preferences,
  })  : _hive = hiveCache,
        _prefs = preferences;

  final HiveCacheStorage _hive;
  final PreferencesStorage _prefs;

  Set<String> getDownloadedCourseIds() {
    return _hive
        .getAllOfflineCourseBundles()
        .map((b) => b['id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();
  }

  bool isCourseDownloaded(String courseId) =>
      _hive.getCourseOfflineBundle(courseId) != null;

  Future<void> cacheFeedRaw(Map<String, dynamic> feedJson) async {
    await _hive.saveFeedSnapshot(feedJson);
    final continueItem = feedJson['continue_item'];
    if (continueItem is Map) {
      await _prefs.setLastContinueItemJson(
        Map<String, dynamic>.from(continueItem),
      );
    }
  }

  CoursesFeedModel? readOfflineFeed() {
    final downloadedIds = getDownloadedCourseIds();
    final localMistakesCount =
        (_hive.getMistakesQueue()?['total_unresolved'] as num?)?.toInt();
    final snapshot = _hive.getFeedSnapshot();
    if (snapshot != null) {
      final adjusted = Map<String, dynamic>.from(snapshot);
      if (localMistakesCount != null) {
        adjusted['pending_mistakes_count'] = localMistakesCount;
      }
      return CoursesFeedModel.fromJson(
        adjusted,
        offlineCourseIds: downloadedIds,
        isFromOfflineCache: true,
      );
    }

    final bundles = _hive.getAllOfflineCourseBundles();
    if (bundles.isEmpty) return null;

    final cards = bundles
        .map((b) => CourseCardModel.fromJson(b, isDownloadedOffline: true))
        .toList();
    final lastContinue = _prefs.getLastContinueItemJson();
    return CoursesFeedModel(
      continueItem: lastContinue != null
          ? ContinueLearningModel.fromJson(lastContinue)
          : null,
      pendingMistakesCount: localMistakesCount ?? 0,
      items: cards,
      total: cards.length,
      isFromOfflineCache: true,
    );
  }

  int countUnsyncedLocalMistakes() {
    final queue = _hive.getMistakesQueue();
    if (queue == null) return 0;
    final items = (queue['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .toList();
    return items.where((m) {
      final id = m['id']?.toString() ?? '';
      return id.startsWith('offline_') || id.startsWith('local_');
    }).length;
  }

  Future<void> appendLocalMistakes({
    required String courseId,
    required String lessonId,
    required List<LessonMistakeInputEntity> mistakes,
  }) async {
    if (mistakes.isEmpty) return;
    final existingQueue = _hive.getMistakesQueue() ??
        {
          'total_unresolved': 0,
          'estimated_minutes': 2,
          'items': <Map<String, dynamic>>[],
        };
    final currentItems = (existingQueue['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
    final now = DateTime.now().toUtc();
    final nowIso = now.toIso8601String();
    final stamp = now.microsecondsSinceEpoch;

    for (var i = 0; i < mistakes.length; i++) {
      final m = mistakes[i];
      final normalizedPrompt = m.prompt.trim().toLowerCase();
      final existingIdx = currentItems.indexWhere(
        (item) =>
            (item['prompt']?.toString() ?? '').trim().toLowerCase() ==
            normalizedPrompt,
      );
      if (existingIdx >= 0) {
        final prev = currentItems[existingIdx];
        currentItems[existingIdx] = {
          ...prev,
          'correct_answer': m.correctAnswer,
          'user_answer': m.userAnswer,
          'options': m.options,
          'explanation': m.explanation,
          'wrong_count': ((prev['wrong_count'] as num?)?.toInt() ?? 1) + 1,
        };
      } else {
        currentItems.insert(0, {
          'id': 'local_${lessonId}_${stamp}_$i',
          'source_type': 'lesson_quiz',
          'course_id': courseId,
          'lesson_id': lessonId,
          'prompt': m.prompt,
          'correct_answer': m.correctAnswer,
          'user_answer': m.userAnswer,
          'options': m.options,
          'explanation': m.explanation,
          'wrong_count': 1,
          'created_at': nowIso,
        });
      }
    }

    await _hive.saveMistakesQueue({
      'total_unresolved': currentItems.length,
      'estimated_minutes': 2,
      'items': currentItems,
    });
  }

  Future<CourseOfflineBundleModel> cacheOfflineBundleRaw(
    String courseId,
    Map<String, dynamic> rawBundle,
  ) async {
    await _hive.saveCourseOfflineBundle(courseId, rawBundle);
    return CourseOfflineBundleModel.fromJson(rawBundle);
  }

  Future<void> removeOfflineBundle(String courseId) =>
      _hive.removeCourseOfflineBundle(courseId);

  CourseDetailModel? getOfflineCourseDetail(String courseId) {
    final raw = _hive.getCourseOfflineBundle(courseId);
    if (raw == null) return null;
    return CourseOfflineBundleModel.fromJson(raw).toCourseDetail();
  }

  LessonModel? getOfflineLesson(String courseId, String lessonId) {
    final raw = _hive.getCourseOfflineBundle(courseId);
    if (raw == null) return null;
    final bundle = CourseOfflineBundleModel.fromJson(raw);
    for (final lesson in bundle.lessons) {
      if (lesson is LessonModel && lesson.id == lessonId) {
        return lesson;
      }
    }
    return null;
  }

  /// Marks a lesson completed inside the local Hive bundle and queues it for
  /// `POST /api/v1/sync/offline` once internet returns.
  Future<LessonCompletionResultEntity> recordOfflineLessonCompletion({
    required String courseId,
    required String lessonId,
    required int score,
    required int maxScore,
    required int timeSpentSeconds,
    required List<LessonMistakeInputEntity> mistakes,
  }) async {
    double updatedProgress = 0.0;
    int rewardCoins = 10;
    int keyTermsCount = 0;
    bool firstTime = true;

    final raw = _hive.getCourseOfflineBundle(courseId);
    if (raw != null) {
      final lessonsRaw = (raw['lessons'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      int completedCount = 0;
      for (final lessonMap in lessonsRaw) {
        if (lessonMap['id'] == lessonId) {
          firstTime = lessonMap['is_completed'] != true;
          lessonMap['is_completed'] = true;
          rewardCoins = (lessonMap['reward_coins'] as num?)?.toInt() ?? 10;
          keyTermsCount =
              (lessonMap['key_terms'] as List<dynamic>? ?? const []).length;
        }
        if (lessonMap['is_completed'] == true) {
          completedCount++;
        }
      }

      if (lessonsRaw.isNotEmpty) {
        updatedProgress = (completedCount / lessonsRaw.length) * 100.0;
      }
      raw['lessons'] = lessonsRaw;
      raw['progress_percent'] = updatedProgress;
      await _hive.saveCourseOfflineBundle(courseId, raw);

      await _prefs.setLastContinueItemJson({
        'item_type': 'course',
        'id': courseId,
        'title': raw['title'] ?? '',
        'subtitle': 'Оффлайн-прогресс сохранён',
        'cover_url': raw['cover_url'],
        'progress_percent': updatedProgress,
        'next_lesson_id': null,
      });
    }

    await _hive.enqueueCompletedLesson({
      'lesson_id': lessonId,
      'score': score,
      'max_score': maxScore,
      'time_spent_seconds': timeSpentSeconds,
      'mistakes': mistakes.map(LessonMistakeInputModel.toJson).toList(),
      'completed_at': DateTime.now().toUtc().toIso8601String(),
    });

    // Also append offline mistakes to the local mistakes workout queue!
    if (mistakes.isNotEmpty) {
      await appendLocalMistakes(
        courseId: courseId,
        lessonId: lessonId,
        mistakes: mistakes,
      );
    }

    final double accuracyPercent = maxScore > 0
        ? double.parse(
            ((score / maxScore) * 100.0).clamp(0.0, 100.0).toStringAsFixed(1),
          )
        : 100.0;

    return LessonCompletionResultEntity(
      lessonId: lessonId,
      courseId: courseId,
      firstTimeCompleted: firstTime,
      xpAwarded: firstTime ? 25 : 0,
      newXpTotal: 0,
      level: 1,
      leveledUp: false,
      rankCode: 'offline',
      rankTitle: 'Синхронизируется при появлении сети',
      coinsAwarded: firstTime ? rewardCoins : 0,
      streakBonusAwarded: 0,
      newCoinsBalance: 0,
      currentStreak: 0,
      courseProgressPercent: updatedProgress,
      courseCompleted: updatedProgress >= 100.0,
      accuracyPercent: accuracyPercent,
      mistakesRecorded: mistakes.length,
      availableKeyTermsCount: keyTermsCount,
      queuedOffline: true,
    );
  }
}
