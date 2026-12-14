import 'package:equatable/equatable.dart';

import '../../domain/entities/sync_media_entities.dart';

final class OfflineSyncState extends Equatable {
  const OfflineSyncState({
    this.isOnline = true,
    this.isSyncing = false,
    this.isUploadingMedia = false,
    this.pendingCount = 0,
    this.cachedCoursesCount = 0,
    this.cachedModulesCount = 0,
    this.syncActionCounter = 0,
    this.statusNoticeCode,
    this.lastSyncResult,
    this.lastUploadedMedia,
    this.errorMessage,
  });

  final bool isOnline;
  final bool isSyncing;
  final bool isUploadingMedia;
  final int pendingCount;
  final int cachedCoursesCount;
  final int cachedModulesCount;
  final int syncActionCounter;
  final String? statusNoticeCode;
  final OfflineSyncResultEntity? lastSyncResult;
  final MediaUploadResultEntity? lastUploadedMedia;
  final String? errorMessage;

  OfflineSyncState copyWith({
    bool? isOnline,
    bool? isSyncing,
    bool? isUploadingMedia,
    int? pendingCount,
    int? cachedCoursesCount,
    int? cachedModulesCount,
    int? syncActionCounter,
    String? statusNoticeCode,
    bool clearStatusNotice = false,
    OfflineSyncResultEntity? lastSyncResult,
    MediaUploadResultEntity? lastUploadedMedia,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OfflineSyncState(
      isOnline: isOnline ?? this.isOnline,
      isSyncing: isSyncing ?? this.isSyncing,
      isUploadingMedia: isUploadingMedia ?? this.isUploadingMedia,
      pendingCount: pendingCount ?? this.pendingCount,
      cachedCoursesCount: cachedCoursesCount ?? this.cachedCoursesCount,
      cachedModulesCount: cachedModulesCount ?? this.cachedModulesCount,
      syncActionCounter: syncActionCounter ?? this.syncActionCounter,
      statusNoticeCode: clearStatusNotice
          ? null
          : (statusNoticeCode ?? this.statusNoticeCode),
      lastSyncResult: lastSyncResult ?? this.lastSyncResult,
      lastUploadedMedia: lastUploadedMedia ?? this.lastUploadedMedia,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isOnline,
        isSyncing,
        isUploadingMedia,
        pendingCount,
        cachedCoursesCount,
        cachedModulesCount,
        syncActionCounter,
        statusNoticeCode,
        lastSyncResult,
        lastUploadedMedia,
        errorMessage,
      ];
}
