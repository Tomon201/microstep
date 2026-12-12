import '../../../../core/errors/failures.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../domain/entities/profile_entities.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

final class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);
  final ProfileRemoteDataSource _remote;

  @override
  Future<Result<ProfileDashboardEntity>> getProfileDashboard() async {
    try {
      final dashboard = await _remote.getProfileDashboard();
      return Success(dashboard);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<UserEntity>> updateProfile({
    String? displayName,
    String? bio,
    String? avatarUrl,
  }) async {
    try {
      final updated = await _remote.updateProfile(
        displayName: displayName,
        bio: bio,
        avatarUrl: avatarUrl,
      );
      return Success(updated);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<WalletEntity>> getWallet() async {
    try {
      final wallet = await _remote.getWallet();
      return Success(wallet);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<WalletEntity>> purchaseSimulatedCoins({
    required CoinPackId packId,
    int? customAmount,
  }) async {
    try {
      final wallet = await _remote.purchaseSimulatedCoins(
        packId: packId,
        customAmount: customAmount,
      );
      return Success(wallet);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }
}
