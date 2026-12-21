import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../domain/entities/profile_entities.dart';
import '../bloc/wallet/wallet_bloc.dart';
import '../bloc/wallet/wallet_event.dart';
import '../bloc/wallet/wallet_state.dart';

/// Wallet / Top-up screen styled after the v11 Top-Up mockup:
/// - Soft-teal balance hero card with gold coin emblem.
/// - 5 Tenge coin packs with highlighted Popular pack & confirmation sheet.
/// - Conditional currency disclaimer & transaction history.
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

  List<CoinPackEntity> _resolvePacks(
    WalletEntity wallet,
    AppLocalizations l10n,
  ) {
    if (wallet.packs.isNotEmpty) return wallet.packs;
    return [
      CoinPackEntity(
        packId: 'pack_100',
        coins: 100,
        priceKzt: 500,
        subtitle: l10n.walletPackSubtitle100,
      ),
      CoinPackEntity(
        packId: 'pack_300',
        coins: 300,
        priceKzt: 1250,
        subtitle: l10n.walletPackSubtitle300,
      ),
      CoinPackEntity(
        packId: 'pack_600',
        coins: 600,
        priceKzt: 2000,
        subtitle: l10n.walletPackSubtitle600,
        bonusBadge: l10n.walletPopularBadge,
        isPopular: true,
      ),
      CoinPackEntity(
        packId: 'pack_1200',
        coins: 1200,
        priceKzt: 3500,
        subtitle: l10n.walletPackSubtitle1200,
      ),
      CoinPackEntity(
        packId: 'pack_2500',
        coins: 2500,
        priceKzt: 6000,
        subtitle: l10n.walletPackSubtitle2500,
      ),
    ];
  }

  String _localizedPackSubtitle(CoinPackEntity pack, AppLocalizations l10n) {
    return switch (pack.packId) {
      'pack_100' => l10n.walletPackSubtitle100,
      'pack_300' => l10n.walletPackSubtitle300,
      'pack_600' => l10n.walletPackSubtitle600,
      'pack_1200' => l10n.walletPackSubtitle1200,
      'pack_2500' => l10n.walletPackSubtitle2500,
      _ => pack.subtitle,
    };
  }

  String _formatKztPrice(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return '₸ $s';
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final revIdx = s.length - i;
      buf.write(s[i]);
      if (revIdx > 1 && revIdx % 3 == 1) {
        buf.write(' ');
      }
    }
    return '₸ $buf';
  }

  IconData _packIcon(int coins) {
    if (coins >= 2500) return Icons.inventory_2_rounded;
    if (coins >= 1200) return Icons.savings_rounded;
    if (coins >= 600) return Icons.toll_rounded;
    return Icons.monetization_on_rounded;
  }

  Future<void> _confirmAndBuy(
    BuildContext context, {
    required CoinPackEntity pack,
  }) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final bloc = context.read<WalletBloc>();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.walletTopUpBannerTitle,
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
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _packIcon(pack.coins),
                          color: colors.warningAmber,
                          size: 32,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '+${l10n.walletCoinsAmount(pack.coins)}',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    if (pack.priceKzt > 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        _formatKztPrice(pack.priceKzt),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.walletConditionalDisclaimer,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.of(sheetCtx).pop(true),
                child: Text(l10n.walletBuyAction),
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
      bloc.add(
        WalletSimulatedPurchaseRequested(
          packId: CoinPackId.fromApiValue(pack.packId),
        ),
      );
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
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: colors.success.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                color: colors.success,
                size: 34,
              ),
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
      appBar: AppBar(title: Text(l10n.walletTopUpBannerTitle)),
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
          final Widget body;
          if (state is WalletLoading) {
            body = const AdaptiveContentContainer(
              key: ValueKey<String>('wallet_loading'),
              maxWidth: 720,
              child: SkeletonListView(itemCount: 3),
            );
          } else if (state is WalletError) {
            body = ErrorStateView(
              key: const ValueKey<String>('wallet_error'),
              message: state.message,
              onRetry: () =>
                  context.read<WalletBloc>().add(const WalletRequested()),
            );
          } else if (state is! WalletLoaded) {
            body = const SizedBox.shrink(
              key: ValueKey<String>('wallet_idle'),
            );
          } else {
            final wallet = state.wallet;
            final packs = _resolvePacks(wallet, l10n);

            body = SingleChildScrollView(
              key: const ValueKey<String>('wallet_loaded'),
              child: AdaptiveContentContainer(
                maxWidth: 720,
                child: StaggeredColumn(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Soft-teal Balance Hero Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            theme.colorScheme.primary.withValues(alpha: 0.16),
                            theme.colorScheme.primary.withValues(alpha: 0.06),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.28),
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
                                    AnimatedStatValue(
                                      value: wallet.coinsBalance.toDouble(),
                                      builder: (context, animatedCoins) => Text(
                                        '${animatedCoins.round()}',
                                        style: theme.textTheme.headlineMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.savings_rounded,
                            color: colors.warningAmber,
                            size: 38,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.walletBuyCoinsTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.walletBuyCoinsSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...packs.map(
                      (pack) => Padding(
                        padding: EdgeInsets.only(
                          bottom: 12,
                          top: pack.isPopular ? 6 : 0,
                        ),
                        child: _CoinPackCard(
                          icon: _packIcon(pack.coins),
                          title: l10n.walletCoinsAmount(pack.coins),
                          subtitle: _localizedPackSubtitle(pack, l10n),
                          priceLabel: _formatKztPrice(pack.priceKzt),
                          buyLabel: l10n.walletBuyAction,
                          popularLabel: pack.isPopular
                              ? l10n.walletPopularBadge
                              : pack.bonusBadge,
                          highlighted: pack.isPopular,
                          enabled: !state.isPurchasing,
                          onTap: () => _confirmAndBuy(context, pack: pack),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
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
                              l10n.walletConditionalDisclaimer,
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
                      Card(
                        child: Column(
                          children: [
                            for (var i = 0;
                                i < wallet.recentTransactions.length;
                                i++) ...[
                              if (i > 0) const Divider(height: 1),
                              Builder(
                                builder: (context) {
                                  final tx = wallet.recentTransactions[i];
                                  final isPositive = tx.amount >= 0;
                                  return ListTile(
                                    title: Text(
                                      tx.description,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(tx.txType),
                                    trailing: Text(
                                      '${isPositive ? '+' : ''}${tx.amount}',
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                        color: isPositive
                                            ? colors.success
                                            : theme.colorScheme.error,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          }

          return AppAnimatedSwitch(alignment: Alignment.topCenter, child: body);
        },
      ),
    );
  }
}

class _CoinPackCard extends StatelessWidget {
  const _CoinPackCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.priceLabel,
    required this.buyLabel,
    required this.enabled,
    required this.onTap,
    this.popularLabel,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String priceLabel;
  final String buyLabel;
  final String? popularLabel;
  final bool enabled;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return PressableScale(
      enabled: enabled,
      pressedScale: 0.98,
      enableHaptics: true,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.58,
        duration: AppMotion.resolve(context, AppMotion.fast),
        curve: AppMotion.curve,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: AppMotion.resolve(context, AppMotion.fast),
              curve: AppMotion.curve,
              decoration: BoxDecoration(
                color: highlighted
                    ? theme.colorScheme.primary.withValues(alpha: 0.08)
                    : theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: highlighted
                      ? theme.colorScheme.primary
                      : colors.cardBorder,
                  width: highlighted ? 1.8 : 1,
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: enabled ? onTap : null,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          icon,
                          color: colors.warningAmber,
                          size: 26,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            priceLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          onPressed: enabled ? onTap : null,
                          child: Text(buyLabel),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (highlighted && popularLabel != null)
              Positioned(
                top: -11,
                left: 16,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: colors.warningAmber,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 13,
                        color: theme.colorScheme.onSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        popularLabel!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
