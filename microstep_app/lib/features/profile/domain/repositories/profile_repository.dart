import '../../../../core/errors/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/profile_entities.dart';

abstract interface class ProfileRepository {
  Future<Result<ProfileDashboardEntity>> getProfileDashboard();

  Future<Result<UserEntity>> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
  });

  Future<Result<WalletEntity>> getWallet();

  Future<Result<WalletEntity>> purchaseSimulatedCoins({
    required CoinPackId packId,
    int? customAmount,
  });
}
