import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../domain/entities/profile_entities.dart';
import '../bloc/wallet/wallet_bloc.dart';
import '../bloc/wallet/wallet_event.dart';
import '../bloc/wallet/wallet_state.dart';

/// Wallet / Top-up screen styled after Photos 2 & 10:
/// - Soft-teal balance hero card with gold coin emblem.
/// - Coin pack cards with highlighted «Popular» pack & confirmation sheet.
/// - Success dialog matching Photo 2 (right).
class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WalletBloc>(
      create: (_) => sl<WalletBloc>()..add(const WalletRequested()),
      child: const _WalletView(),
    );
  }
}

class _WalletView extends StatelessWidget {
  const _WalletView();

  Future<void> _confirmAndBuy(
    BuildContext context, {
    required CoinPackId packId,
    required String title,
    required int coins,
  }) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final bloc = context.read<WalletBloc>();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.walletTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.warningAmber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.monetization_on_rounded,
                      color: colors.warningAmber,
                      size: 32,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '+$coins ${l10n.commonCoinsShort}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.walletSimulatedNote,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.of(sheetCtx).pop(true),
                child: Text(title),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(sheetCtx).pop(false),
                child: Text(l10n.commonCancel),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true) {
      bloc.add(WalletSimulatedPurchaseRequested(packId: packId));
    }
  }

  Future<void> _showSuccessDialog(BuildContext context, int addedCoins) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TintedIconBadge(
              icon: Icons.check_rounded,
              color: colors.success,
              size: 68,
              iconSize: 38,
              borderRadius: 34,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.walletPurchasedSuccess(addedCoins),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: colors.warningAmber.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.monetization_on_rounded,
                    color: colors.warningAmber,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '+$addedCoins ${l10n.commonCoinsShort}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(dialogCtx).pop(),
                child: Text(l10n.continueLearning),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.walletTitle)),
      body: BlocConsumer<WalletBloc, WalletState>(
        listenWhen: (prev, curr) {
          if (curr is WalletLoaded && prev is WalletLoaded) {
            return curr.lastPurchasedCoins != prev.lastPurchasedCoins ||
                curr.purchaseError != prev.purchaseError;
          }
          return curr is WalletLoaded && curr.lastPurchasedCoins != null;
        },
        listener: (context, state) {
          if (state is WalletLoaded) {
            context.read<AuthBloc>().add(
                  AuthUserSnapshotUpdated(
                    coinsBalance: state.wallet.coinsBalance,
                  ),
                );
            if (state.lastPurchasedCoins != null &&
                state.lastPurchasedCoins! > 0) {
              _showSuccessDialog(context, state.lastPurchasedCoins!);
            } else if (state.purchaseError != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.purchaseError!)),
              );
            }
          }
        },
        builder: (context, state) {
          if (state is WalletLoading) {
            return const AdaptiveContentContainer(
              maxWidth: 720,
              child: SkeletonListView(itemCount: 3),
            );
          }
          if (state is WalletError) {
            return ErrorStateView(
              message: state.message,
              onRetry: () =>
                  context.read<WalletBloc>().add(const WalletRequested()),
            );
          }
          if (state is! WalletLoaded) return const SizedBox.shrink();

          final wallet = state.wallet;

          return SingleChildScrollView(
            child: AdaptiveContentContainer(
              maxWidth: 720,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Soft-teal Balance Hero Card (Photos 2 & 10)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.walletCurrentBalance,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.72),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.monetization_on_rounded,
                                    color: colors.warningAmber,
                                    size: 30,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${wallet.coinsBalance}',
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        TintedIconBadge(
                          icon: Icons.savings_rounded,
                          color: colors.warningAmber,
                          size: 62,
                          iconSize: 34,
                          borderRadius: 20,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _CoinPackCard(
                    title: l10n.walletPackSmall,
                    coins: 100,
                    enabled: !state.isPurchasing,
                    onTap: () => _confirmAndBuy(
                      context,
                      packId: CoinPackId.small100,
                      title: l10n.walletPackSmall,
                      coins: 100,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _CoinPackCard(
                    title: l10n.walletPackMedium,
                    coins: 300,
                    highlighted: true,
                    enabled: !state.isPurchasing,
                    onTap: () => _confirmAndBuy(
                      context,
                      packId: CoinPackId.medium300,
                      title: l10n.walletPackMedium,
                      coins: 300,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _CoinPackCard(
                    title: l10n.walletPackLarge,
                    coins: 1000,
                    enabled: !state.isPurchasing,
                    onTap: () => _confirmAndBuy(
                      context,
                      packId: CoinPackId.large1000,
                      title: l10n.walletPackLarge,
                      coins: 1000,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.warningAmber.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colors.warningAmber.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: colors.warningAmber,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.walletSimulatedNote,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SectionHeaderRow(title: l10n.walletTransactionsTitle),
                  const SizedBox(height: 10),
                  if (state.hasNoTransactions)
                    EmptyStateView(
                      icon: Icons.receipt_long_outlined,
                      title: l10n.walletNoTransactions,
                    )
                  else
                    ...wallet.recentTransactions.map((tx) {
                      final isPositive = tx.amount >= 0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            title: Text(
                              tx.description,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(tx.txType),
                            trailing: Text(
                              '${isPositive ? '+' : ''}${tx.amount}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isPositive
                                    ? colors.success
                                    : theme.colorScheme.error,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CoinPackCard extends StatelessWidget {
  const _CoinPackCard({
    required this.title,
    required this.coins,
    required this.enabled,
    required this.onTap,
    this.highlighted = false,
  });

  final String title;
  final int coins;
  final bool enabled;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: highlighted
              ? colors.warningAmber.withValues(alpha: 0.10)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: highlighted ? colors.warningAmber : colors.cardBorder,
            width: highlighted ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            TintedIconBadge(
              icon: Icons.monetization_on_rounded,
              color: colors.warningAmber,
              size: 46,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: enabled ? onTap : null,
              child: Text('+$coins'),
            ),
          ],
        ),
      ),
    );
  }
}
