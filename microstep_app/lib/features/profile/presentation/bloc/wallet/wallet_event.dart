import 'package:equatable/equatable.dart';

import '../../../domain/entities/profile_entities.dart';

sealed class WalletEvent extends Equatable {
  const WalletEvent();

  @override
  List<Object?> get props => const [];
}

final class WalletRequested extends WalletEvent {
  const WalletRequested();
}

final class WalletSimulatedPurchaseRequested extends WalletEvent {
  const WalletSimulatedPurchaseRequested({
    this.packId = CoinPackId.small100,
    this.customAmount,
  });

  final CoinPackId packId;
  final int? customAmount;

  @override
  List<Object?> get props => [packId, customAmount];
}
