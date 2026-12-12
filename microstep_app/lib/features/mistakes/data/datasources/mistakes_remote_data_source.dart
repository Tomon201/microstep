import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/mistake_models.dart';

abstract interface class MistakesRemoteDataSource {
  Future<Map<String, dynamic>> fetchMistakesQueueRaw({int limit = 15});

  Future<MistakesSessionCompleteResultModel> completeSession({
    required List<String> resolvedMistakeIds,
    required List<String> stillWrongMistakeIds,
    required int durationSeconds,
  });
}

final class MistakesRemoteDataSourceImpl implements MistakesRemoteDataSource {
  const MistakesRemoteDataSourceImpl(this._dioClient);
  final DioClient _dioClient;

  @override
  Future<Map<String, dynamic>> fetchMistakesQueueRaw({int limit = 15}) {
    return _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.mistakes,
      queryParameters: {'limit': limit},
    );
  }

  @override
  Future<MistakesSessionCompleteResultModel> completeSession({
    required List<String> resolvedMistakeIds,
    required List<String> stillWrongMistakeIds,
    required int durationSeconds,
  }) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.mistakesCompleteSession,
      data: {
        'resolved_mistake_ids': resolvedMistakeIds,
        'still_wrong_mistake_ids': stillWrongMistakeIds,
        'duration_seconds': durationSeconds,
      },
    );
    return MistakesSessionCompleteResultModel.fromJson(json);
  }
}
