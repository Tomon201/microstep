import 'package:equatable/equatable.dart';

import '../../../domain/entities/profile_entities.dart';

sealed class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props => const [];
}

final class WalletLoading extends WalletState {
  const WalletLoading();
}

final class WalletError extends WalletState {
  const WalletError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class WalletLoaded extends WalletState {
  const WalletLoaded({
    required this.wallet,
    this.isPurchasing = false,
    this.lastPurchasedCoins,
    this.purchaseError,
  });

  final WalletEntity wallet;
  final bool isPurchasing;
  final int? lastPurchasedCoins;
  final String? purchaseError;

  bool get hasNoTransactions => wallet.recentTransactions.isEmpty;

  WalletLoaded copyWith({
    WalletEntity? wallet,
    bool? isPurchasing,
    int? lastPurchasedCoins,
    String? purchaseError,
    bool clearPurchaseError = false,
  }) {
    return WalletLoaded(
      wallet: wallet ?? this.wallet,
      isPurchasing: isPurchasing ?? this.isPurchasing,
      lastPurchasedCoins: lastPurchasedCoins ?? this.lastPurchasedCoins,
      purchaseError: clearPurchaseError
          ? null
          : (purchaseError ?? this.purchaseError),
    );
  }

  @override
  List<Object?> get props => [
        wallet,
        isPurchasing,
        lastPurchasedCoins,
        purchaseError,
      ];
}
