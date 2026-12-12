import 'package:equatable/equatable.dart';

import '../../domain/entities/sync_media_entities.dart';

final class OfflineSyncState extends Equatable {
  const OfflineSyncState({
    this.isOnline = true,
    this.isSyncing = false,
    this.isUploadingMedia = false,
    this.pendingCount = 0,
    this.lastSyncResult,
    this.lastUploadedMedia,
    this.errorMessage,
  });

  final bool isOnline;
  final bool isSyncing;
  final bool isUploadingMedia;
  final int pendingCount;
  final OfflineSyncResultEntity? lastSyncResult;
  final MediaUploadResultEntity? lastUploadedMedia;
  final String? errorMessage;

  OfflineSyncState copyWith({
    bool? isOnline,
    bool? isSyncing,
    bool? isUploadingMedia,
    int? pendingCount,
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
        lastSyncResult,
        lastUploadedMedia,
        errorMessage,
      ];
}
