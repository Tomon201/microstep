import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/usecases/usecase.dart';
import '../../../domain/usecases/profile_usecases.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  WalletBloc({
    required GetWalletUseCase getWallet,
    required PurchaseSimulatedCoinsUseCase purchaseSimulatedCoins,
  })  : _getWallet = getWallet,
        _purchaseCoins = purchaseSimulatedCoins,
        super(const WalletLoading()) {
    on<WalletRequested>(_onRequested);
    on<WalletSimulatedPurchaseRequested>(_onPurchaseRequested);
  }

  final GetWalletUseCase _getWallet;
  final PurchaseSimulatedCoinsUseCase _purchaseCoins;

  Future<void> _onRequested(
    WalletRequested event,
    Emitter<WalletState> emit,
  ) async {
    emit(const WalletLoading());
    final res = await _getWallet(const NoParams());
    res.fold(
      onFailure: (failure) => emit(WalletError(failure.message)),
      onSuccess: (wallet) => emit(WalletLoaded(wallet: wallet)),
    );
  }

  Future<void> _onPurchaseRequested(
    WalletSimulatedPurchaseRequested event,
    Emitter<WalletState> emit,
  ) async {
    final current = state;
    if (current is! WalletLoaded) return;

    emit(current.copyWith(isPurchasing: true, clearPurchaseError: true));
    final res = await _purchaseCoins(
      SimulatedPurchaseParams(
        packId: event.packId,
        customAmount: event.customAmount,
      ),
    );

    res.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          isPurchasing: false,
          purchaseError: failure.message,
        ),
      ),
      onSuccess: (updatedWallet) => emit(
        current.copyWith(
          wallet: updatedWallet,
          isPurchasing: false,
          lastPurchasedCoins: updatedWallet.addedCoins,
          clearPurchaseError: true,
        ),
      ),
    );
  }
}
