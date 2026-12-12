import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';

abstract interface class SettingsRemoteDataSource {
  Future<void> patchRemoteSettings({
    String? preferredLang,
    bool? reminderEnabled,
    String? reminderTime,
    String? fcmToken,
  });
}

final class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  const SettingsRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<void> patchRemoteSettings({
    String? preferredLang,
    bool? reminderEnabled,
    String? reminderTime,
    String? fcmToken,
  }) async {
    final payload = <String, dynamic>{
      'preferred_lang': ?preferredLang,
      'reminder_enabled': ?reminderEnabled,
      'reminder_time': ?reminderTime,
      'fcm_token': ?fcmToken,
    };
    if (payload.isEmpty) return;
    await _dioClient.patch<Map<String, dynamic>>(
      ApiEndpoints.profileSettings,
      data: payload,
    );
  }
}
