import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/sync_media_entities.dart';
import '../repositories/sync_media_repository.dart';

class UploadImageMediaUseCase
    implements UseCase<MediaUploadResultEntity, UploadMediaParams> {
  const UploadImageMediaUseCase(this._repository);
  final SyncMediaRepository _repository;

  @override
  Future<Result<MediaUploadResultEntity>> call(UploadMediaParams params) =>
      _repository.uploadImage(params);
}

class SyncOfflineProgressUseCase
    implements UseCase<OfflineSyncResultEntity, NoParams> {
  const SyncOfflineProgressUseCase(this._repository);
  final SyncMediaRepository _repository;

  @override
  Future<Result<OfflineSyncResultEntity>> call(NoParams params) =>
      _repository.syncPendingOfflineProgress();
}
