import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/sync_media_entities.dart';
import '../models/sync_media_models.dart';

abstract interface class SyncMediaRemoteDataSource {
  Future<MediaUploadResultModel> uploadImage(UploadMediaParams params);

  Future<OfflineSyncResultModel> syncOfflinePayload(
    Map<String, dynamic> payload,
  );
}

final class SyncMediaRemoteDataSourceImpl implements SyncMediaRemoteDataSource {
  const SyncMediaRemoteDataSourceImpl(this._dioClient);
  final DioClient _dioClient;

  @override
  Future<MediaUploadResultModel> uploadImage(UploadMediaParams params) async {
    final formData = FormData.fromMap({
      'folder': params.folder.apiValue,
      'file': MultipartFile.fromBytes(
        params.fileBytes,
        filename: params.fileName,
      ),
    });
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.mediaUpload,
      data: formData,
    );
    return MediaUploadResultModel.fromJson(json);
  }

  @override
  Future<OfflineSyncResultModel> syncOfflinePayload(
    Map<String, dynamic> payload,
  ) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.offlineSync,
      data: payload,
    );
    return OfflineSyncResultModel.fromJson(json);
  }
}
