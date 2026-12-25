import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../entities/profile_entities.dart';
import '../repositories/profile_repository.dart';

class GetProfileDashboardUseCase
    implements UseCase<ProfileDashboardEntity, NoParams> {
  const GetProfileDashboardUseCase(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<ProfileDashboardEntity>> call(NoParams params) =>
      _repository.getProfileDashboard();
}

class GetProfileDetailedStatsUseCase
    implements UseCase<ProfileDetailedStatsEntity, StatsPeriod> {
  const GetProfileDetailedStatsUseCase(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<ProfileDetailedStatsEntity>> call(StatsPeriod period) =>
      _repository.getDetailedStats(period: period);
}

final class UpdateProfileParams extends Equatable {
  const UpdateProfileParams({
    this.displayName,
    this.username,
    this.email,
    this.clearEmail = false,
    this.bio,
    this.avatarUrl,
    this.clearAvatar = false,
  });

  final String? displayName;
  final String? username;
  final String? email;
  final bool clearEmail;
  final String? bio;
  final String? avatarUrl;
  final bool clearAvatar;

  @override
  List<Object?> get props => [
        displayName,
        username,
        email,
        clearEmail,
        bio,
        avatarUrl,
        clearAvatar,
      ];
}

class UpdateProfileUseCase implements UseCase<UserEntity, UpdateProfileParams> {
  const UpdateProfileUseCase(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<UserEntity>> call(UpdateProfileParams params) =>
      _repository.updateProfile(
        displayName: params.displayName,
        username: params.username,
        email: params.email,
        clearEmail: params.clearEmail,
        bio: params.bio,
        avatarUrl: params.avatarUrl,
        clearAvatar: params.clearAvatar,
      );
}

class GetWalletUseCase implements UseCase<WalletEntity, NoParams> {
  const GetWalletUseCase(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<WalletEntity>> call(NoParams params) => _repository.getWallet();
}

final class SimulatedPurchaseParams extends Equatable {
  const SimulatedPurchaseParams({
    required this.packId,
    this.customAmount,
  });

  final CoinPackId packId;
  final int? customAmount;

  @override
  List<Object?> get props => [packId, customAmount];
}

class PurchaseSimulatedCoinsUseCase
    implements UseCase<WalletEntity, SimulatedPurchaseParams> {
  const PurchaseSimulatedCoinsUseCase(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<WalletEntity>> call(SimulatedPurchaseParams params) =>
      _repository.purchaseSimulatedCoins(
        packId: params.packId,
        customAmount: params.customAmount,
      );
}
