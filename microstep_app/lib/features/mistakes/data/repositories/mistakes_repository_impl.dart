import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/storage/hive_cache_storage.dart';
import '../../domain/entities/mistake_entities.dart';
import '../../domain/repositories/mistakes_repository.dart';
import '../datasources/mistakes_remote_data_source.dart';
import '../models/mistake_models.dart';

final class MistakesRepositoryImpl implements MistakesRepository {
  const MistakesRepositoryImpl({
    required MistakesRemoteDataSource remoteDataSource,
    required HiveCacheStorage hiveCache,
  })  : _remote = remoteDataSource,
        _hive = hiveCache;

  final MistakesRemoteDataSource _remote;
  final HiveCacheStorage _hive;

  @override
  Future<Result<MistakesWorkoutQueueEntity>> getMistakesQueue({
    int limit = 15,
  }) async {
    try {
      final raw = await _remote.fetchMistakesQueueRaw(limit: limit);
      await _hive.saveMistakesQueue(raw);
      return Success(MistakesWorkoutQueueModel.fromJson(raw));
    } on NetworkException catch (e) {
      final cached = _hive.getMistakesQueue();
      if (cached != null) {
        return Success(
          MistakesWorkoutQueueModel.fromJson(
            cached,
            isFromOfflineCache: true,
          ),
        );
      }
      return Err(Failure.fromException(e));
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<MistakesSessionCompleteResultEntity>> completeMistakesSession({
    required List<String> resolvedMistakeIds,
    required List<String> stillWrongMistakeIds,
    required int durationSeconds,
  }) async {
    try {
      final res = await _remote.completeSession(
        resolvedMistakeIds: resolvedMistakeIds,
        stillWrongMistakeIds: stillWrongMistakeIds,
        durationSeconds: durationSeconds,
      );
      await _removeResolvedLocally(resolvedMistakeIds);
      return Success(res);
    } on NetworkException {
      final remaining = await _removeResolvedLocally(resolvedMistakeIds);
      final serverIds = resolvedMistakeIds
          .where((id) => !id.startsWith('offline_'))
          .toList();
      if (serverIds.isNotEmpty) {
        await _hive.enqueueResolvedMistakeIds(serverIds);
      }
      return Success(
        MistakesSessionCompleteResultEntity(
          resolvedCount: resolvedMistakeIds.length,
          remainingUnresolved: remaining,
          xpAwarded: resolvedMistakeIds.length * 5,
          newXpTotal: 0,
          level: 1,
          leveledUp: false,
          rankCode: 'offline',
          rankTitle: 'Синхронизируется при появлении сети',
          streakBonusAwarded: 0,
          currentStreak: 0,
          coinsBalance: 0,
          queuedOffline: true,
        ),
      );
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  Future<int> _removeResolvedLocally(List<String> resolvedIds) async {
    final cached = _hive.getMistakesQueue();
    if (cached == null) return 0;
    final resolvedSet = resolvedIds.toSet();
    final remainingItems = (cached['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .where((m) => !resolvedSet.contains(m['id']))
        .toList();
    await _hive.saveMistakesQueue({
      'total_unresolved': remainingItems.length,
      'estimated_minutes': 2,
      'items': remainingItems,
    });
    return remainingItems.length;
  }
}
