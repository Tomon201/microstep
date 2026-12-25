import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/battle_ws_entities.dart';
import '../bloc/battle_room/battle_room_bloc.dart';
import '../bloc/battle_room/battle_room_event.dart';
import '../bloc/battle_room/battle_room_state.dart';
import '../widgets/battle_error_localizer.dart';
import '../widgets/battle_offline_view.dart';

/// Real-time online battle room (Lobby -> Countdown -> Round -> Picking -> Results).
/// Uses finite implicit animations and `TweenAnimationBuilder` for timer bars
/// and score counters (never `.repeat()`), respects
/// `MediaQuery.disableAnimations`, and cleanly closes WS on exit.
class BattleRoomPage extends StatelessWidget {
  const BattleRoomPage({
    super.key,
    required this.roomCode,
    this.initialTitle,
  });

  final String roomCode;
  final String? initialTitle;

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthBloc>().state.user;
    return BlocProvider<BattleRoomBloc>(
      create: (_) {
        final bloc = sl<BattleRoomBloc>();
        if (user != null) {
          bloc.add(
            BattleRoomConnectRequested(
              roomCode: roomCode,
              playerId: user.id,
            ),
          );
        }
        return bloc;
      },
      child: _BattleRoomView(roomCode: roomCode, initialTitle: initialTitle),
    );
  }
}

class _BattleRoomView extends StatefulWidget {
  const _BattleRoomView({
    required this.roomCode,
    this.initialTitle,
  });

  final String roomCode;
  final String? initialTitle;

  @override
  State<_BattleRoomView> createState() => _BattleRoomViewState();
}

class _BattleRoomViewState extends State<_BattleRoomView> {
  bool _allowPop = false;
  bool _handledExitNotice = false;
  bool _codeCopied = false;
  int _lastToastRevision = 0;
  Route<dynamic>? _pageRoute;
  Route<dynamic>? _leaveDialogRoute;
  bool _isLeaveDialogOpen = false;
  Timer? _copiedResetTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pageRoute = ModalRoute.of(context);
  }

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    super.dispose();
  }

  void _reconnect() {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) return;
    _handledExitNotice = false;
    _lastToastRevision = 0;
    context.read<BattleRoomBloc>().add(
          BattleRoomConnectRequested(
            roomCode: widget.roomCode,
            playerId: user.id,
          ),
        );
  }

  Future<void> _copyRoomCode(String code) async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    HapticFeedback.selectionClick();
    setState(() => _codeCopied = true);
    _copiedResetTimer?.cancel();
    _copiedResetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _codeCopied = false);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.battleCodeCopied)),
    );
  }

  void _dismissLeaveDialogIfOpen() {
    final dialogRoute = _leaveDialogRoute;
    _leaveDialogRoute = null;
    _isLeaveDialogOpen = false;
    if (dialogRoute != null && dialogRoute.isActive) {
      Navigator.of(context).removeRoute(dialogRoute);
    }
  }

  void _closeRoomPage() {
    _dismissLeaveDialogIfOpen();
    if (!mounted) return;
    setState(() => _allowPop = true);
    final navigator = Navigator.of(context);
    final pageRoute = _pageRoute ?? ModalRoute.of(context);
    if (pageRoute != null && pageRoute.isActive) {
      if (pageRoute.isCurrent) {
        navigator.pop();
      } else {
        navigator.removeRoute(pageRoute);
      }
    } else if (navigator.canPop()) {
      navigator.pop();
    }
  }

  void _leaveRoom() {
    _copiedResetTimer?.cancel();
    context.read<BattleRoomBloc>().add(const BattleRoomLeaveRequested());
    _closeRoomPage();
  }

  Future<void> _confirmLeaveMatch() async {
    if (_isLeaveDialogOpen || _handledExitNotice || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    _isLeaveDialogOpen = true;
    bool? confirmed;
    try {
      confirmed = await showDialog<bool>(
        context: context,
        useRootNavigator: false,
        builder: (dialogCtx) {
          _leaveDialogRoute = ModalRoute.of(dialogCtx);
          return AlertDialog(
            title: Text(l10n.battleLeaveMatchTitle),
            content: Text(l10n.battleLeaveMatchMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(false),
                child: Text(l10n.commonCancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogCtx).pop(true),
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                child: Text(l10n.battleLeaveConfirmButton),
              ),
            ],
          );
        },
      );
    } finally {
      _isLeaveDialogOpen = false;
      _leaveDialogRoute = null;
    }
    if (confirmed == true && mounted && !_handledExitNotice) {
      _leaveRoom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final user = context.read<AuthBloc>().state.user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.battlesTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: ErrorStateView(
          message: l10n.battleErrAuthExpired,
          actionLabel: l10n.battleExitButton,
          actionIcon: Icons.arrow_back_rounded,
          onRetry: () => Navigator.of(context).maybePop(),
        ),
      );
    }

    return BlocConsumer<BattleRoomBloc, BattleRoomState>(
      listenWhen: (prev, curr) =>
          prev.toastRevision != curr.toastRevision ||
          prev.phase != curr.phase,
      listener: (context, state) {
        if (state.toastErrorCode != null &&
            state.toastRevision > 0 &&
            state.toastRevision != _lastToastRevision) {
          _lastToastRevision = state.toastRevision;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localizeBattleError(l10n, state.toastErrorCode)),
            ),
          );
        }

        if (!_handledExitNotice && state.phase == BattleRoomPhase.cancelled) {
          _handledExitNotice = true;
          final msg = localizeBattleCancelReason(
            l10n,
            state.cancelReason,
            state.leftDisplayName,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg)),
          );
          _closeRoomPage();
          return;
        }

        if (!_handledExitNotice && state.phase == BattleRoomPhase.disconnected) {
          _handledExitNotice = true;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.battleConnectionLostMatch)),
          );
          _closeRoomPage();
          return;
        }

        if (!state.isActiveMatch) {
          _dismissLeaveDialogIfOpen();
        }
      },
      builder: (context, state) {
        final canPop = _allowPop || !state.isActiveMatch;
        final title = state.battlefieldTitle.isNotEmpty
            ? state.battlefieldTitle
            : (widget.initialTitle?.isNotEmpty == true
                ? widget.initialTitle!
                : l10n.battlesTitle);

        return PopScope(
          canPop: canPop,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && state.isActiveMatch) {
              _confirmLeaveMatch();
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            body: SafeArea(
              child: AppAnimatedSwitch(
                duration: AppMotion.stateSwitch,
                alignment: Alignment.topCenter,
                slideBegin: const Offset(0, 0.02),
                child: _buildPhaseBody(context, state, l10n, theme),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhaseBody(
    BuildContext context,
    BattleRoomState state,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    switch (state.phase) {
      case BattleRoomPhase.connecting:
        return Center(
          key: const ValueKey<String>('phase_connecting'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                l10n.battleConnectingLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        );

      case BattleRoomPhase.offline:
        return BattleOfflineView(
          key: const ValueKey<String>('phase_offline'),
          onRetry: _reconnect,
        );

      case BattleRoomPhase.error:
        final isUnauthorized = state.errorCode == 'error_unauthorized';
        return ErrorStateView(
          key: const ValueKey<String>('phase_error'),
          message: localizeBattleError(l10n, state.errorCode),
          actionLabel: isUnauthorized ? l10n.battleExitButton : null,
          actionIcon: isUnauthorized ? Icons.arrow_back_rounded : null,
          onRetry: isUnauthorized ? _closeRoomPage : _reconnect,
        );

      case BattleRoomPhase.lobby:
        return _LobbyView(
          key: const ValueKey<String>('phase_lobby'),
          state: state,
          isCodeCopied: _codeCopied,
          onCopyCode: () => _copyRoomCode(state.roomCode),
          onStartMatch: () => context
              .read<BattleRoomBloc>()
              .add(const BattleRoomStartMatchPressed()),
        );

      case BattleRoomPhase.countdown:
        return _CountdownView(
          key: const ValueKey<String>('phase_countdown'),
          phaseRevision: state.phaseRevision,
          durationSec: state.phaseDurationSec,
          totalRounds: state.totalRounds,
        );

      case BattleRoomPhase.roundQuestion:
      case BattleRoomPhase.roundResult:
        return _RoundView(
          key: const ValueKey<String>('phase_round'),
          state: state,
          onSelectAnswer: (idx) => context
              .read<BattleRoomBloc>()
              .add(BattleRoomAnswerSubmitted(idx)),
        );

      case BattleRoomPhase.pickingNext:
        return _PickingNextView(
          key: const ValueKey<String>('phase_picking'),
          state: state,
          onPickCard: (questionId) => context
              .read<BattleRoomBloc>()
              .add(BattleRoomQuestionPicked(questionId)),
        );

      case BattleRoomPhase.finished:
        return _MatchFinishedView(
          key: const ValueKey<String>('phase_finished'),
          state: state,
          onRematch: () => context
              .read<BattleRoomBloc>()
              .add(const BattleRoomRematchPressed()),
          onExit: _leaveRoom,
        );

      case BattleRoomPhase.cancelled:
      case BattleRoomPhase.disconnected:
        return SizedBox.shrink(key: ValueKey<BattleRoomPhase>(state.phase));
    }
  }
}

class _LobbyView extends StatelessWidget {
  const _LobbyView({
    super.key,
    required this.state,
    required this.isCodeCopied,
    required this.onCopyCode,
    required this.onStartMatch,
  });

  final BattleRoomState state;
  final bool isCodeCopied;
  final VoidCallback onCopyCode;
  final VoidCallback onStartMatch;

  int? _remainingMinutes(DateTime? expiresAt) {
    if (expiresAt == null) return null;
    final diff = expiresAt.toUtc().difference(DateTime.now().toUtc());
    if (diff.isNegative) return 0;
    return diff.inMinutes.clamp(1, 60);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final ttl = _remainingMinutes(state.expiresAt);
    final visibilityLabel = state.isPublic
        ? l10n.battleVisibilityPublic
        : l10n.battleVisibilityCode;
    final meta = [
      visibilityLabel,
      if (ttl != null) l10n.battleTtlRemaining(ttl),
    ].join(' · ');

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 640,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PressableScale(
              pressedScale: 0.97,
              child: AnimatedContainer(
                duration: AppMotion.resolve(context, AppMotion.fast),
                curve: AppMotion.curve,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isCodeCopied
                        ? colors.success.withValues(alpha: 0.45)
                        : Colors.transparent,
                    width: 1.4,
                  ),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: onCopyCode,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 22,
                      ),
                      child: Column(
                        children: [
                          Text(
                            l10n.battleRoomCodeLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.65),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            state.roomCode,
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 8,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppAnimatedSwitch(
                                duration: AppMotion.quick,
                                scaleBegin: 0.75,
                                child: Icon(
                                  isCodeCopied
                                      ? Icons.check_rounded
                                      : Icons.copy_rounded,
                                  key: ValueKey<bool>(isCodeCopied),
                                  size: 14,
                                  color: isCodeCopied
                                      ? colors.success
                                      : theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: AnimatedDefaultTextStyle(
                                  duration: AppMotion.resolve(
                                    context,
                                    AppMotion.fast,
                                  ),
                                  curve: AppMotion.curve,
                                  style: (theme.textTheme.labelSmall ??
                                          const TextStyle())
                                      .copyWith(
                                    color: isCodeCopied
                                        ? colors.success
                                        : theme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  child: Text(
                                    l10n.battleTapToCopyCode,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              meta,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 22),
            AppAnimatedSwitch(
              duration: AppMotion.fast,
              alignment: AlignmentDirectional.centerStart,
              slideBegin: const Offset(0, 0.12),
              child: Text(
                l10n.battleParticipantsHeader(
                  state.participants.length,
                  state.maxPlayers,
                ),
                key: ValueKey<int>(state.participants.length),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: AnimatedSize(
                duration: AppMotion.resolve(context, AppMotion.standard),
                curve: AppMotion.curve,
                alignment: Alignment.topCenter,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.participants.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final p = state.participants[index];
                    final isSelf = p.playerId == state.selfPlayerId;
                    final display = isSelf
                        ? '${p.displayName} (${l10n.battleYouLabel})'
                        : p.displayName;
                    return ListTile(
                      key: ValueKey<String>(p.playerId),
                      leading: Icon(
                        p.isHost
                            ? Icons.workspace_premium_outlined
                            : Icons.person_outline_rounded,
                        color: p.isHost
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                      ),
                      title: Text(
                        display,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight:
                              isSelf ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      trailing: p.isHost
                          ? Text(
                              l10n.battleHostBadge,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : null,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (state.isHost) ...[
              AnimatedOpacity(
                opacity: state.canStart ? 1.0 : 0.55,
                duration: AppMotion.resolve(context, AppMotion.standard),
                curve: AppMotion.curve,
                child: AnimatedContainer(
                  duration: AppMotion.resolve(context, AppMotion.standard),
                  curve: AppMotion.curve,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: state.canStart
                          ? theme.colorScheme.primary.withValues(alpha: 0.45)
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: FilledButton(
                    onPressed: state.canStart ? onStartMatch : null,
                    child: Text(l10n.battleStartMatchButton),
                  ),
                ),
              ),
              AnimatedSize(
                duration: AppMotion.resolve(context, AppMotion.fast),
                curve: AppMotion.curve,
                alignment: Alignment.topCenter,
                child: AppAnimatedSwitch(
                  duration: AppMotion.fast,
                  child: !state.canStart
                      ? Padding(
                          key: const ValueKey<bool>(false),
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            l10n.battleNeedTwoPlayersHint,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.65),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey<bool>(true)),
                ),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  l10n.battleWaitingForHost,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CountdownView extends StatelessWidget {
  const _CountdownView({
    super.key,
    required this.phaseRevision,
    required this.durationSec,
    required this.totalRounds,
  });

  final int phaseRevision;
  final int durationSec;
  final int totalRounds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reduce = AppMotion.reduceMotion(context);
    final safeDuration = durationSec <= 0 ? 1 : durationSec;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.battleGetReadyLabel,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              key: ValueKey<String>('countdown_${phaseRevision}_$safeDuration'),
              tween: Tween<double>(
                begin: safeDuration.toDouble(),
                end: reduce ? safeDuration.toDouble() : 0.0,
              ),
              duration:
                  reduce ? Duration.zero : Duration(seconds: safeDuration),
              curve: Curves.linear,
              builder: (context, value, _) {
                final countdownValue = reduce
                    ? safeDuration
                    : value.ceil().clamp(1, safeDuration);
                return AppAnimatedSwitch(
                  duration: AppMotion.stateSwitch,
                  switchInCurve: AppMotion.emphasizedDecel,
                  scaleBegin: 0.78,
                  child: Text(
                    '$countdownValue',
                    key: ValueKey<int>(countdownValue),
                    style: theme.textTheme.displayLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Text(
              l10n.battleTotalRoundsLabel(totalRounds),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BattleTimerBar extends StatelessWidget {
  const _BattleTimerBar({
    super.key,
    required this.durationSec,
    this.color,
  });

  final int durationSec;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final barColor = color ?? theme.colorScheme.primary;
    final reduce = AppMotion.reduceMotion(context);
    final safeSec = durationSec <= 0 ? 0 : durationSec;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 1.0,
        end: (reduce || safeSec == 0) ? 1.0 : 0.0,
      ),
      duration: (reduce || safeSec == 0)
          ? Duration.zero
          : Duration(seconds: safeSec),
      curve: Curves.linear,
      builder: (context, remaining, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: ColoredBox(
            color: colors.surfaceMuted,
            child: SizedBox(
              height: 6,
              width: double.infinity,
              child: Transform(
                alignment: AlignmentDirectional.centerStart,
                transform: Matrix4.diagonal3Values(
                  remaining.clamp(0.0, 1.0),
                  1.0,
                  1.0,
                ),
                child: AnimatedContainer(
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  curve: AppMotion.curve,
                  color: barColor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RoundView extends StatelessWidget {
  const _RoundView({
    super.key,
    required this.state,
    required this.onSelectAnswer,
  });

  final BattleRoomState state;
  final ValueChanged<int> onSelectAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final question = state.currentQuestion;
    final isResult = state.phase == BattleRoomPhase.roundResult;
    final result = state.lastRoundResult;
    final selfResult = state.selfRoundResult;
    final allAnswered =
        state.totalPlayers > 0 && state.answeredCount >= state.totalPlayers;

    if (question == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pinned round header: question number, answered indicator, timer bar, score.
        AdaptiveContentContainer(
          maxWidth: 720,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final screenWidth = MediaQuery.sizeOf(context).width;
                  final textScale =
                      MediaQuery.textScalerOf(context).scale(14) / 14.0;
                  final localeCode = Localizations.localeOf(context).languageCode;
                  final useCompactAnswered = screenWidth <= 380 ||
                      constraints.maxWidth <= 360 ||
                      textScale >= 1.15 ||
                      localeCode == 'kk';
                  final showDots = !useCompactAnswered &&
                      state.totalPlayers > 0 &&
                      state.totalPlayers <= 8;

                  final answeredLabel = useCompactAnswered
                      ? '${state.answeredCount}/${state.totalPlayers}'
                      : l10n.battleAnsweredProgress(
                          state.answeredCount,
                          state.totalPlayers,
                        );

                  final answeredIndicator = AnimatedContainer(
                    duration: AppMotion.resolve(context, AppMotion.fast),
                    curve: AppMotion.curve,
                    padding: EdgeInsets.symmetric(
                      horizontal: useCompactAnswered ? 7 : 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: allAnswered
                          ? colors.success.withValues(alpha: 0.14)
                          : colors.surfaceMuted,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showDots) ...[
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < state.totalPlayers; i++) ...[
                                if (i > 0) const SizedBox(width: 3),
                                AnimatedScale(
                                  scale: i < state.answeredCount ? 1.15 : 0.8,
                                  duration: AppMotion.resolve(
                                    context,
                                    AppMotion.quick,
                                  ),
                                  curve: AppMotion.curve,
                                  child: AnimatedContainer(
                                    duration: AppMotion.resolve(
                                      context,
                                      AppMotion.fast,
                                    ),
                                    curve: AppMotion.curve,
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: i < state.answeredCount
                                          ? (allAnswered
                                              ? colors.success
                                              : theme.colorScheme.primary)
                                          : colors.cardBorder,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: AppAnimatedSwitch(
                            duration: AppMotion.quick,
                            child: Semantics(
                              key: ValueKey<String>(
                                '${useCompactAnswered}_${state.answeredCount}_${state.totalPlayers}',
                              ),
                              label: useCompactAnswered
                                  ? l10n.battleAnsweredProgress(
                                      state.answeredCount,
                                      state.totalPlayers,
                                    )
                                  : null,
                              excludeSemantics: useCompactAnswered,
                              child: Text(
                                answeredLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: allAnswered
                                      ? colors.success
                                      : theme.colorScheme.onSurface
                                          .withValues(alpha: 0.72),
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );

                  final scoreCounter = AppAnimatedIntCounter(
                    value: state.myScore,
                    duration: AppMotion.count,
                    builder: (context, animatedScore) => Text(
                      l10n.battleScoreCompact(animatedScore),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  );

                  return Row(
                    children: [
                      Expanded(
                        child: AppAnimatedSwitch(
                          duration: AppMotion.fast,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            l10n.battleRoundProgress(
                              state.roundNumber,
                              state.totalRounds,
                            ),
                            key: ValueKey<int>(state.roundNumber),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 0,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth * 0.65,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(child: answeredIndicator),
                              SizedBox(width: useCompactAnswered ? 8 : 12),
                              Flexible(child: scoreCounter),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              _BattleTimerBar(
                key: ValueKey<String>(
                  'round_timer_${state.phase.name}_${state.roundNumber}_${question.questionId}_${state.phaseRevision}',
                ),
                durationSec: state.phaseDurationSec,
                color: isResult
                    ? (selfResult?.isCorrect == true
                        ? colors.success
                        : theme.colorScheme.error)
                    : theme.colorScheme.primary,
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: AdaptiveContentContainer(
              maxWidth: 720,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppAnimatedSwitch(
                    alignment: Alignment.topCenter,
                    duration: AppMotion.stateSwitch,
                    slideBegin: const Offset(0.03, 0),
                    child: Column(
                      key: ValueKey<String>(question.questionId),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ShakeWidget(
                          trigger: state.wrongAnswerShakeTrigger,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    localizeBattleDifficulty(
                                      l10n,
                                      question.difficulty,
                                    ),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.62),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    question.text,
                                    softWrap: true,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        for (var idx = 0;
                            idx < question.options.length;
                            idx++) ...[
                          _AnswerOptionButton(
                            text: question.options[idx],
                            isSelected: state.selectedAnswerIndex == idx,
                            isLocked: state.hasSubmittedAnswer || isResult,
                            isResultPhase: isResult,
                            isCorrectOption:
                                isResult && result?.correctIndex == idx,
                            onTap: () => onSelectAnswer(idx),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                  AnimatedSize(
                    duration: AppMotion.resolve(context, AppMotion.standard),
                    curve: AppMotion.curve,
                    alignment: Alignment.topCenter,
                    child: AppAnimatedSwitch(
                      duration: AppMotion.stateSwitch,
                      alignment: Alignment.topCenter,
                      child: (isResult && selfResult != null)
                          ? Padding(
                              key: ValueKey<String>(
                                'round_result_${state.roundNumber}_${selfResult.isCorrect}',
                              ),
                              padding: const EdgeInsets.only(top: 6),
                              child: AnimatedContainer(
                                duration: AppMotion.resolve(
                                  context,
                                  AppMotion.fast,
                                ),
                                curve: AppMotion.curve,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: (selfResult.isCorrect
                                          ? colors.success
                                          : theme.colorScheme.error)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: AnimatedDefaultTextStyle(
                                  duration: AppMotion.resolve(
                                    context,
                                    AppMotion.fast,
                                  ),
                                  curve: AppMotion.curve,
                                  style: (theme.textTheme.titleSmall ??
                                          const TextStyle())
                                      .copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: selfResult.isCorrect
                                        ? colors.success
                                        : theme.colorScheme.error,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                  child: selfResult.isCorrect
                                      ? AppAnimatedIntCounter(
                                          value: selfResult.pointsEarned,
                                          duration: AppMotion.count,
                                          builder: (_, pts) => Text(
                                            l10n.battleRoundPointsEarned(pts),
                                            textAlign: TextAlign.center,
                                          ),
                                        )
                                      : Text(
                                          selfResult.answerIndex == null
                                              ? l10n.battleRoundNoAnswer
                                              : l10n.battleRoundWrongAnswer,
                                          textAlign: TextAlign.center,
                                        ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(
                              key: ValueKey<String>('round_no_result'),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AnswerOptionButton extends StatelessWidget {
  const _AnswerOptionButton({
    required this.text,
    required this.isSelected,
    required this.isLocked,
    required this.isResultPhase,
    required this.isCorrectOption,
    required this.onTap,
  });

  final String text;
  final bool isSelected;
  final bool isLocked;
  final bool isResultPhase;
  final bool isCorrectOption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    Color bgColor = theme.colorScheme.surface;
    Color textColor = theme.colorScheme.onSurface;
    Color borderColor = colors.cardBorder.withValues(alpha: 0.65);
    bool hasAccentBorder = false;
    IconData? trailingIcon;
    Color? trailingColor;

    if (isResultPhase) {
      if (isCorrectOption) {
        bgColor = colors.success.withValues(alpha: 0.14);
        borderColor = colors.success;
        hasAccentBorder = true;
        trailingIcon = Icons.check_circle_rounded;
        trailingColor = colors.success;
      } else if (isSelected) {
        bgColor = theme.colorScheme.error.withValues(alpha: 0.12);
        borderColor = theme.colorScheme.error;
        hasAccentBorder = true;
        trailingIcon = Icons.cancel_rounded;
        trailingColor = theme.colorScheme.error;
      } else {
        textColor = theme.colorScheme.onSurface.withValues(alpha: 0.58);
      }
    } else if (isSelected) {
      bgColor = theme.colorScheme.primary.withValues(alpha: 0.14);
      borderColor = theme.colorScheme.primary;
      hasAccentBorder = true;
      trailingIcon = Icons.check_rounded;
      trailingColor = theme.colorScheme.primary;
    }

    final isDimmed = isResultPhase && !isCorrectOption && !isSelected;
    final isLockedIdle = isLocked && !isResultPhase && !isSelected;
    final opacity = isDimmed ? 0.46 : (isLockedIdle ? 0.72 : 1.0);

    return PressableScale(
      enabled: !isLocked,
      pressedScale: 0.98,
      enableHaptics: true,
      child: AnimatedOpacity(
        opacity: opacity,
        duration: AppMotion.resolve(context, AppMotion.standard),
        curve: AppMotion.curve,
        child: AnimatedContainer(
          duration: AppMotion.resolve(context, AppMotion.fast),
          curve: AppMotion.curve,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: borderColor,
              width: hasAccentBorder ? 1.6 : 1.0,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: isLocked ? null : onTap,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AnimatedDefaultTextStyle(
                        duration: AppMotion.resolve(context, AppMotion.fast),
                        curve: AppMotion.curve,
                        style: (theme.textTheme.bodyLarge ?? const TextStyle())
                            .copyWith(
                          color: textColor,
                          fontWeight: isSelected || isCorrectOption
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                        child: Text(text, softWrap: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppAnimatedSwitch(
                      duration: AppMotion.quick,
                      scaleBegin: 0.75,
                      child: trailingIcon != null
                          ? Icon(
                              trailingIcon,
                              key: ValueKey<IconData?>(trailingIcon),
                              size: 22,
                              color: trailingColor,
                            )
                          : const SizedBox(
                              key: ValueKey<IconData?>(null),
                              width: 22,
                              height: 22,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickingNextView extends StatelessWidget {
  const _PickingNextView({
    super.key,
    required this.state,
    required this.onPickCard,
  });

  final BattleRoomState state;
  final ValueChanged<String> onPickCard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final picking = state.pickingNext;
    if (picking == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 680,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _BattleTimerBar(
              key: ValueKey<String>('picking_timer_${state.phaseRevision}'),
              durationSec: state.phaseDurationSec,
            ),
            const SizedBox(height: 20),
            AppAnimatedSwitch(
              alignment: Alignment.topCenter,
              duration: AppMotion.stateSwitch,
              child: picking.isPicker
                  ? Column(
                      key: ValueKey<String>('picker_${picking.nextRoundNumber}'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.battlePickNextTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        for (final card in picking.cards) ...[
                          _ClosedQuestionCard(
                            card: card,
                            isSelected: state.pickedCardId == card.questionId,
                            isLocked: state.pickedCardId != null,
                            onTap: () => onPickCard(card.questionId),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    )
                  : Column(
                      key: ValueKey<String>(
                        'waiter_${picking.pickerId}_${picking.nextRoundNumber}',
                      ),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 48),
                        Icon(
                          Icons.hourglass_top_rounded,
                          size: 40,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.battleOtherPlayerPicking(
                            picking.pickerDisplayName,
                          ),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClosedQuestionCard extends StatelessWidget {
  const _ClosedQuestionCard({
    required this.card,
    required this.isSelected,
    required this.isLocked,
    required this.onTap,
  });

  final BattleClosedCardEntity card;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final label =
        (card.pickerLabel != null && card.pickerLabel!.trim().isNotEmpty)
            ? card.pickerLabel!.trim()
            : l10n.battleCardNumber(card.cardNumber);
    final isDimmed = isLocked && !isSelected;

    return PressableScale(
      enabled: !isLocked,
      pressedScale: 0.98,
      enableHaptics: true,
      child: AnimatedScale(
        scale: isSelected ? 1.02 : (isDimmed ? 0.98 : 1.0),
        duration: AppMotion.resolve(context, AppMotion.fast),
        curve: AppMotion.curve,
        child: AnimatedOpacity(
          opacity: isDimmed ? 0.48 : 1.0,
          duration: AppMotion.resolve(context, AppMotion.fast),
          curve: AppMotion.curve,
          child: AnimatedContainer(
            duration: AppMotion.resolve(context, AppMotion.fast),
            curve: AppMotion.curve,
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary.withValues(alpha: 0.14)
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.primary
                    : colors.cardBorder.withValues(alpha: 0.6),
                width: isSelected ? 1.6 : 1.0,
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: isLocked ? null : onTap,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              localizeBattleDifficulty(l10n, card.difficulty),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppAnimatedSwitch(
                        duration: AppMotion.quick,
                        scaleBegin: 0.78,
                        child: Icon(
                          isSelected
                              ? Icons.check_circle_rounded
                              : Icons.chevron_right_rounded,
                          key: ValueKey<bool>(isSelected),
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchFinishedView extends StatelessWidget {
  const _MatchFinishedView({
    super.key,
    required this.state,
    required this.onRematch,
    required this.onExit,
  });

  final BattleRoomState state;
  final VoidCallback onRematch;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final result = state.finishedResult;
    if (result == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final winnerNames = result.leaderboard
        .where((r) => result.winnerIds.contains(r.playerId))
        .map((r) => r.displayName)
        .join(', ');

    final canRematch = state.canRematch && result.canRematch;
    final canHostRematch = state.isHost && canRematch;

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 640,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.battleMatchFinishedTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (winnerNames.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                l10n.battleWinnerLabel(winnerNames),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: result.leaderboard.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final row = result.leaderboard[index];
                  final isSelf = row.playerId == state.selfPlayerId;
                  return ListTile(
                    leading: Text(
                      '#${row.rank}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: row.rank == 1
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface
                                .withValues(alpha: 0.72),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    title: Text(
                      isSelf
                          ? '${row.displayName} (${l10n.battleYouLabel})'
                          : row.displayName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: isSelf ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      l10n.battleCorrectCount(
                        row.correctCount,
                        result.totalRounds,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.65),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    trailing: AppAnimatedIntCounter(
                      value: row.score,
                      duration: AppMotion.progress,
                      builder: (context, animatedScore) =>
                          AnimatedDefaultTextStyle(
                        duration: AppMotion.resolve(context, AppMotion.fast),
                        curve: AppMotion.curve,
                        style: (theme.textTheme.titleSmall ?? const TextStyle())
                            .copyWith(
                          fontWeight: FontWeight.w700,
                          color: row.rank == 1
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        child: Text(l10n.battleScoreCompact(animatedScore)),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            if (canHostRematch) ...[
              FilledButton(
                onPressed: onRematch,
                child: Text(l10n.battleRematchButton),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: onExit,
                child: Text(l10n.battleExitButton),
              ),
            ] else ...[
              if (!state.isHost && canRematch) ...[
                Text(
                  l10n.battleWaitingForRematchHint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              FilledButton(
                onPressed: onExit,
                child: Text(l10n.battleExitButton),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
