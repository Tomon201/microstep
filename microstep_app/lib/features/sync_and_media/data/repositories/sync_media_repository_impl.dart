import '../../../../core/errors/failures.dart';
import '../../../../core/storage/hive_cache_storage.dart';
import '../../../../core/storage/secure_token_storage.dart';
import '../../domain/entities/sync_media_entities.dart';
import '../../domain/repositories/sync_media_repository.dart';
import '../datasources/sync_media_remote_data_source.dart';

final class SyncMediaRepositoryImpl implements SyncMediaRepository {
  const SyncMediaRepositoryImpl({
    required SyncMediaRemoteDataSource remoteDataSource,
    required HiveCacheStorage hiveCache,
    required TokenStorage tokenStorage,
  })  : _remote = remoteDataSource,
        _hive = hiveCache,
        _tokenStorage = tokenStorage;

  final SyncMediaRemoteDataSource _remote;
  final HiveCacheStorage _hive;
  final TokenStorage _tokenStorage;

  @override
  int get pendingSyncCount => _hive.pendingSyncCount;

  @override
  bool get hasPendingSyncItems => _hive.hasPendingSyncItems;

  @override
  int get cachedCoursesCount => _hive.cachedCoursesCount;

  @override
  int get cachedModulesCount => _hive.cachedModulesCount;

  @override
  Future<Result<MediaUploadResultEntity>> uploadImage(
    UploadMediaParams params,
  ) async {
    try {
      final uploaded = await _remote.uploadImage(params);
      return Success(uploaded);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<OfflineSyncResultEntity>> syncPendingOfflineProgress() async {
    if (!hasPendingSyncItems) {
      return const Success(OfflineSyncResultEntity());
    }
    if (!await _tokenStorage.hasTokens()) {
      return const Success(OfflineSyncResultEntity());
    }

    try {
      final payload = <String, dynamic>{
        'completed_lessons': _hive.getPendingCompletedLessons(),
        'favorite_toggles': _hive.getPendingFavoriteToggles(),
        'term_status_updates': _hive.getPendingTermStatusUpdates(),
        'resolved_mistake_ids': _hive.getPendingResolvedMistakeIds(),
        'quizlet_sessions': _hive.getPendingQuizletSessions(),
      };
      final result = await _remote.syncOfflinePayload(payload);
      await _hive.clearPendingSyncQueue();
      return Success(result);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<void>> clearOfflineCache() async {
    try {
      await _hive.clearCachedContentOnly();
      return const Success(null);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }
}
