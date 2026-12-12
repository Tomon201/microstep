import '../../../../core/errors/failures.dart';
import '../entities/sync_media_entities.dart';

abstract interface class SyncMediaRepository {
  int get pendingSyncCount;
  bool get hasPendingSyncItems;

  Future<Result<MediaUploadResultEntity>> uploadImage(UploadMediaParams params);

  Future<Result<OfflineSyncResultEntity>> syncPendingOfflineProgress();
}
