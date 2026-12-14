import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/repositories/sync_media_repository.dart';
import '../../domain/usecases/sync_media_usecases.dart';
import 'offline_sync_event.dart';
import 'offline_sync_state.dart';

class OfflineSyncBloc extends Bloc<OfflineSyncEvent, OfflineSyncState> {
  OfflineSyncBloc({
    required SyncMediaRepository repository,
    required SyncOfflineProgressUseCase syncOfflineProgress,
    required UploadImageMediaUseCase uploadImageMedia,
    Connectivity? connectivity,
  })  : _repository = repository,
        _syncOffline = syncOfflineProgress,
        _uploadImage = uploadImageMedia,
        _connectivity = connectivity ?? Connectivity(),
        super(
          OfflineSyncState(
            pendingCount: repository.pendingSyncCount,
            cachedCoursesCount: repository.cachedCoursesCount,
            cachedModulesCount: repository.cachedModulesCount,
          ),
        ) {
    on<OfflineSyncMonitoringStarted>(_onMonitoringStarted);
    on<OfflineSyncConnectivityChanged>(_onConnectivityChanged);
    on<OfflineSyncFlushRequested>(_onFlushRequested);
    on<OfflineSyncStatsRefreshed>(_onStatsRefreshed);
    on<OfflineSyncCacheClearRequested>(_onCacheClearRequested);
    on<MediaImageUploadRequested>(_onMediaUploadRequested);
  }

  final SyncMediaRepository _repository;
  final SyncOfflineProgressUseCase _syncOffline;
  final UploadImageMediaUseCase _uploadImage;
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  bool _hasNetwork(List<ConnectivityResult> results) =>
      results.isNotEmpty &&
      !results.every((r) => r == ConnectivityResult.none);

  Future<void> _onMonitoringStarted(
    OfflineSyncMonitoringStarted event,
    Emitter<OfflineSyncState> emit,
  ) async {
    await _connectivitySubscription?.cancel();
    try {
      final current = await _connectivity.checkConnectivity();
      final online = _hasNetwork(current);
      emit(
        state.copyWith(
          isOnline: online,
          pendingCount: _repository.pendingSyncCount,
          cachedCoursesCount: _repository.cachedCoursesCount,
          cachedModulesCount: _repository.cachedModulesCount,
        ),
      );
      if (online && _repository.hasPendingSyncItems) {
        add(const OfflineSyncFlushRequested());
      }

      _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
        results,
      ) {
        add(OfflineSyncConnectivityChanged(isOnline: _hasNetwork(results)));
      });
    } catch (_) {
      // Safe fallback in headless tests without connectivity platform channels.
    }
  }

  void _onConnectivityChanged(
    OfflineSyncConnectivityChanged event,
    Emitter<OfflineSyncState> emit,
  ) {
    emit(
      state.copyWith(
        isOnline: event.isOnline,
        pendingCount: _repository.pendingSyncCount,
        cachedCoursesCount: _repository.cachedCoursesCount,
        cachedModulesCount: _repository.cachedModulesCount,
      ),
    );
    if (event.isOnline && _repository.hasPendingSyncItems) {
      add(const OfflineSyncFlushRequested());
    }
  }

  Future<void> _onFlushRequested(
    OfflineSyncFlushRequested event,
    Emitter<OfflineSyncState> emit,
  ) async {
    if (state.isSyncing) return;
    if (!_repository.hasPendingSyncItems) {
      emit(
        state.copyWith(
          pendingCount: _repository.pendingSyncCount,
          cachedCoursesCount: _repository.cachedCoursesCount,
          cachedModulesCount: _repository.cachedModulesCount,
          statusNoticeCode: 'nothing_to_sync',
          syncActionCounter: state.syncActionCounter + 1,
          clearError: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSyncing: true,
        pendingCount: _repository.pendingSyncCount,
        cachedCoursesCount: _repository.cachedCoursesCount,
        cachedModulesCount: _repository.cachedModulesCount,
        clearStatusNotice: true,
        clearError: true,
      ),
    );
    final res = await _syncOffline(const NoParams());
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isSyncing: false,
          pendingCount: _repository.pendingSyncCount,
          cachedCoursesCount: _repository.cachedCoursesCount,
          cachedModulesCount: _repository.cachedModulesCount,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (synced) => emit(
        state.copyWith(
          isSyncing: false,
          pendingCount: _repository.pendingSyncCount,
          cachedCoursesCount: _repository.cachedCoursesCount,
          cachedModulesCount: _repository.cachedModulesCount,
          lastSyncResult: synced,
          statusNoticeCode: 'synced',
          syncActionCounter: state.syncActionCounter + 1,
          clearError: true,
        ),
      ),
    );
  }

  void _onStatsRefreshed(
    OfflineSyncStatsRefreshed event,
    Emitter<OfflineSyncState> emit,
  ) {
    emit(
      state.copyWith(
        pendingCount: _repository.pendingSyncCount,
        cachedCoursesCount: _repository.cachedCoursesCount,
        cachedModulesCount: _repository.cachedModulesCount,
        clearStatusNotice: true,
      ),
    );
  }

  Future<void> _onCacheClearRequested(
    OfflineSyncCacheClearRequested event,
    Emitter<OfflineSyncState> emit,
  ) async {
    final res = await _repository.clearOfflineCache();
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(errorMessage: failure.message),
      ),
      onSuccess: (_) => emit(
        state.copyWith(
          pendingCount: _repository.pendingSyncCount,
          cachedCoursesCount: _repository.cachedCoursesCount,
          cachedModulesCount: _repository.cachedModulesCount,
          statusNoticeCode: 'cache_cleared',
          syncActionCounter: state.syncActionCounter + 1,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onMediaUploadRequested(
    MediaImageUploadRequested event,
    Emitter<OfflineSyncState> emit,
  ) async {
    emit(state.copyWith(isUploadingMedia: true, clearError: true));
    final res = await _uploadImage(event.params);
    res.fold(
      onFailure: (failure) => emit(
        state.copyWith(
          isUploadingMedia: false,
          errorMessage: failure.message,
        ),
      ),
      onSuccess: (uploaded) => emit(
        state.copyWith(
          isUploadingMedia: false,
          lastUploadedMedia: uploaded,
          clearError: true,
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _connectivitySubscription?.cancel();
    return super.close();
  }
}
