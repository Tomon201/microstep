import 'dart:async';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/storage/hive_cache_storage.dart';
import '../../domain/entities/mistake_entities.dart';
import '../../domain/repositories/mistakes_repository.dart';
import '../datasources/mistakes_remote_data_source.dart';
import '../models/mistake_models.dart';

final class MistakesRepositoryImpl implements MistakesRepository {
  MistakesRepositoryImpl({
    required MistakesRemoteDataSource remoteDataSource,
    required HiveCacheStorage hiveCache,
  })  : _remote = remoteDataSource,
        _hive = hiveCache;

  final MistakesRemoteDataSource _remote;
  final HiveCacheStorage _hive;
  final StreamController<int> _pendingCountController =
      StreamController<int>.broadcast();

  @override
  Stream<int> get pendingMistakesCountStream => _pendingCountController.stream;

  bool _isLocalFallbackId(String id) =>
      id.startsWith('offline_') || id.startsWith('local_');

  @override
  Future<Result<MistakesWorkoutQueueEntity>> getMistakesQueue({
    int limit = 15,
  }) async {
    try {
      final previousLocal = _hive.getMistakesQueue();
      final raw = await _remote.fetchMistakesQueueRaw(limit: limit);

      final remoteItems = (raw['items'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
      final remotePrompts = remoteItems
          .map((m) => (m['prompt']?.toString() ?? '').trim().toLowerCase())
          .toSet();

      final localExtras = (previousLocal?['items'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .where((m) {
        final id = m['id']?.toString() ?? '';
        final prompt = (m['prompt']?.toString() ?? '').trim().toLowerCase();
        return _isLocalFallbackId(id) && !remotePrompts.contains(prompt);
      }).toList();

      final mergedItems = [...localExtras, ...remoteItems];
      final remoteTotal =
          (raw['total_unresolved'] as num?)?.toInt() ?? remoteItems.length;
      final mergedRaw = <String, dynamic>{
        ...raw,
        'total_unresolved': remoteTotal + localExtras.length,
        'estimated_minutes': mergedItems.isEmpty
            ? 0
            : ((raw['estimated_minutes'] as num?)?.toInt() ?? 2),
        'items': mergedItems,
      };

      await _hive.saveMistakesQueue(mergedRaw);
      final queue = MistakesWorkoutQueueModel.fromJson(mergedRaw);
      _pendingCountController.add(queue.totalUnresolved);
      return Success(queue);
    } on NetworkException catch (e) {
      final cached = _hive.getMistakesQueue();
      if (cached != null) {
        final queue = MistakesWorkoutQueueModel.fromJson(
          cached,
          isFromOfflineCache: true,
        );
        _pendingCountController.add(queue.totalUnresolved);
        return Success(queue);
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
    final serverResolved =
        resolvedMistakeIds.where((id) => !_isLocalFallbackId(id)).toList();
    final serverStillWrong =
        stillWrongMistakeIds.where((id) => !_isLocalFallbackId(id)).toList();
    final localResolvedCount =
        resolvedMistakeIds.length - serverResolved.length;

    try {
      final res = await _remote.completeSession(
        resolvedMistakeIds: serverResolved,
        stillWrongMistakeIds: serverStillWrong,
        durationSeconds: durationSeconds,
      );
      await _removeResolvedLocally(resolvedMistakeIds);
      final localRemainingCount = _countRemainingLocalFallbackItems();
      final effectiveRemaining = res.remainingUnresolved + localRemainingCount;
      _pendingCountController.add(effectiveRemaining);
      return Success(
        MistakesSessionCompleteResultEntity(
          resolvedCount: res.resolvedCount + localResolvedCount,
          remainingUnresolved: effectiveRemaining,
          xpAwarded: res.xpAwarded,
          newXpTotal: res.newXpTotal,
          level: res.level,
          leveledUp: res.leveledUp,
          rankCode: res.rankCode,
          rankTitle: res.rankTitle,
          streakBonusAwarded: res.streakBonusAwarded,
          currentStreak: res.currentStreak,
          coinsBalance: res.coinsBalance,
          queuedOffline: res.queuedOffline,
        ),
      );
    } on NetworkException {
      final remaining = await _removeResolvedLocally(resolvedMistakeIds);
      if (serverResolved.isNotEmpty) {
        await _hive.enqueueResolvedMistakeIds(serverResolved);
      }
      _pendingCountController.add(remaining);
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

  int _countRemainingLocalFallbackItems() {
    final cached = _hive.getMistakesQueue();
    if (cached == null) return 0;
    return (cached['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .where((m) => _isLocalFallbackId(m['id']?.toString() ?? ''))
        .length;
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
      'estimated_minutes': remainingItems.isEmpty ? 0 : 2,
      'items': remainingItems,
    });
    return remainingItems.length;
  }
}
