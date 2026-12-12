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
    final snapshot = _hive.getFeedSnapshot();
    if (snapshot != null) {
      return CoursesFeedModel.fromJson(
        snapshot,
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
      items: cards,
      total: cards.length,
      isFromOfflineCache: true,
    );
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
      final existingQueue = _hive.getMistakesQueue() ??
          {
            'total_unresolved': 0,
            'estimated_minutes': 2,
            'items': <Map<String, dynamic>>[],
          };
      final currentItems =
          (existingQueue['items'] as List<dynamic>? ?? const [])
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
      final nowIso = DateTime.now().toUtc().toIso8601String();
      for (var i = 0; i < mistakes.length; i++) {
        final m = mistakes[i];
        currentItems.insert(0, {
          'id': 'offline_${lessonId}_$i',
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
      await _hive.saveMistakesQueue({
        'total_unresolved': currentItems.length,
        'estimated_minutes': 2,
        'items': currentItems,
      });
    }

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
      mistakesRecorded: mistakes.length,
      availableKeyTermsCount: keyTermsCount,
      queuedOffline: true,
    );
  }
}
