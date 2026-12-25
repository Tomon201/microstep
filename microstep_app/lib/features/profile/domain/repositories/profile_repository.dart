import '../../../../core/errors/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/profile_entities.dart';

abstract interface class ProfileRepository {
  Future<Result<ProfileDashboardEntity>> getProfileDashboard();

  Future<Result<ProfileDetailedStatsEntity>> getDetailedStats({
    StatsPeriod period = StatsPeriod.week,
  });

  Future<Result<UserEntity>> updateProfile({
    String? displayName,
    String? username,
    String? email,
    bool clearEmail = false,
    String? bio,
    String? avatarUrl,
    bool clearAvatar = false,
  });

  Future<Result<WalletEntity>> getWallet();

  Future<Result<WalletEntity>> purchaseSimulatedCoins({
    required CoinPackId packId,
    int? customAmount,
  });
}
