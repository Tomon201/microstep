import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/data/models/user_model.dart';
import '../../domain/entities/profile_entities.dart';
import '../models/profile_models.dart';

abstract interface class ProfileRemoteDataSource {
  Future<ProfileDashboardModel> getProfileDashboard();

  Future<ProfileDetailedStatsModel> getDetailedStats({
    StatsPeriod period = StatsPeriod.week,
  });

  Future<UserModel> updateProfile({
    String? displayName,
    String? username,
    String? email,
    bool clearEmail = false,
    String? bio,
    String? avatarUrl,
    bool clearAvatar = false,
  });

  Future<WalletModel> getWallet();

  Future<WalletModel> purchaseSimulatedCoins({
    required CoinPackId packId,
    int? customAmount,
  });
}

final class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  const ProfileRemoteDataSourceImpl(this._dioClient);
  final DioClient _dioClient;

  @override
  Future<ProfileDashboardModel> getProfileDashboard() async {
    final json = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.profileMe,
    );
    return ProfileDashboardModel.fromJson(json);
  }

  @override
  Future<ProfileDetailedStatsModel> getDetailedStats({
    StatsPeriod period = StatsPeriod.week,
  }) async {
    final json = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.profileStats,
      queryParameters: {'period': period.apiValue},
    );
    return ProfileDetailedStatsModel.fromJson(json);
  }

  @override
  Future<UserModel> updateProfile({
    String? displayName,
    String? username,
    String? email,
    bool clearEmail = false,
    String? bio,
    String? avatarUrl,
    bool clearAvatar = false,
  }) async {
    final body = <String, dynamic>{
      if (displayName != null) 'display_name': displayName.trim(),
      if (username != null) 'username': username.trim(),
      if (clearEmail)
        'email': ''
      else if (email != null)
        'email': email.trim(),
      if (bio != null) 'bio': bio.trim(),
      if (clearAvatar)
        'avatar_url': ''
      else
        'avatar_url': ?avatarUrl,
    };
    final json = await _dioClient.patch<Map<String, dynamic>>(
      ApiEndpoints.profileMe,
      data: body,
    );
    return UserModel.fromJson(json);
  }

  @override
  Future<WalletModel> getWallet() async {
    final json = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.wallet,
    );
    return WalletModel.fromJson(json);
  }

  @override
  Future<WalletModel> purchaseSimulatedCoins({
    required CoinPackId packId,
    int? customAmount,
  }) async {
    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.walletPurchaseSimulated,
      data: {
        'pack_id': packId.apiValue,
        if (packId == CoinPackId.custom && customAmount != null)
          'custom_amount': customAmount,
      },
    );
    return WalletModel.fromJson(json);
  }
}
