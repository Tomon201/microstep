import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/battle_entities.dart';
import '../bloc/battlefield_detail/battlefield_detail_bloc.dart';
import '../bloc/battlefield_detail/battlefield_detail_event.dart';
import '../bloc/battlefield_detail/battlefield_detail_state.dart';
import '../widgets/battle_error_localizer.dart';
import '../widgets/battle_offline_view.dart';
import 'battle_room_page.dart';
import 'battlefield_editor_page.dart';

/// Battlefield detail screen: single meta line, public/code room switch
/// (default off / code only), one primary «Создать комнату» CTA, and owner
/// edit/delete inside the overflow menu.
class BattlefieldDetailPage extends StatelessWidget {
  const BattlefieldDetailPage({super.key, required this.battlefieldId});

  final String battlefieldId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BattlefieldDetailBloc>(
      create: (_) => sl<BattlefieldDetailBloc>()
        ..add(BattlefieldDetailRequested(battlefieldId)),
      child: _BattlefieldDetailView(battlefieldId: battlefieldId),
    );
  }
}

class _BattlefieldDetailView extends StatefulWidget {
  const _BattlefieldDetailView({required this.battlefieldId});

  final String battlefieldId;

  @override
  State<_BattlefieldDetailView> createState() => _BattlefieldDetailViewState();
}

class _BattlefieldDetailViewState extends State<_BattlefieldDetailView> {
  bool _isPublicRoom = false;
  bool _hasChanges = false;

  void _reload() {
    context
        .read<BattlefieldDetailBloc>()
        .add(BattlefieldDetailRequested(widget.battlefieldId));
  }

  Future<void> _openEditor(BattlefieldDetailEntity detail) async {
    final updated = await Navigator.of(context).push<bool>(
      AppPageRoute(
        builder: (_) => BattlefieldEditorPage(battlefieldId: detail.id),
      ),
    );
    if (updated == true && mounted) {
      _hasChanges = true;
      _reload();
    }
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.battleDeleteConfirmTitle),
        content: Text(l10n.battleDeleteConfirmMessage),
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
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context
          .read<BattlefieldDetailBloc>()
          .add(BattlefieldDeleteRequested(widget.battlefieldId));
    }
  }

  void _createRoom() {
    context.read<BattlefieldDetailBloc>().add(
          BattlefieldRoomCreateRequested(
            battlefieldId: widget.battlefieldId,
            isPublic: _isPublicRoom,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_hasChanges);
        }
      },
      child: BlocConsumer<BattlefieldDetailBloc, BattlefieldDetailState>(
        listenWhen: (prev, curr) => prev.actionRevision != curr.actionRevision,
        listener: (context, state) {
          if (state.isDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.battleDeletedSuccess)),
            );
            Navigator.of(context).pop(true);
            return;
          }
          if (state.createdRoom != null) {
            final roomCode = state.createdRoom!.roomCode;
            final initialTitle = state.detail?.title;
            context
                .read<BattlefieldDetailBloc>()
                .add(const BattlefieldCreatedRoomCleared());
            Navigator.of(context).push(
              AppPageRoute(
                builder: (_) => BattleRoomPage(
                  roomCode: roomCode,
                  initialTitle: initialTitle,
                ),
              ),
            );
            return;
          }
          if (state.actionError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  localizeBattleError(
                    l10n,
                    state.actionError,
                    isNetwork: state.actionErrorOffline,
                  ),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          final detail = state.detail;
          return Scaffold(
            appBar: AppBar(
              title: Text(
                l10n.battlefieldDetailTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                if (detail != null && detail.isOwner)
                  PopupMenuButton<String>(
                    tooltip: l10n.battleMoreActionsTooltip,
                    icon: const Icon(Icons.more_horiz_rounded),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _openEditor(detail);
                      } else if (value == 'delete') {
                        _confirmDelete();
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Text(l10n.commonEdit),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text(
                          l10n.commonDelete,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            body: SafeArea(
              child: _buildBody(context, state, l10n, theme),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    BattlefieldDetailState state,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final colors = context.microstepColors;
    final Widget body;
    if (state.isLoading && state.detail == null) {
      body = const AdaptiveContentContainer(
        key: ValueKey<String>('detail_loading'),
        maxWidth: 720,
        child: SkeletonListView(itemCount: 3, itemHeight: 96),
      );
    } else if (state.isOffline && state.detail == null) {
      body = BattleOfflineView(
        key: const ValueKey<String>('detail_offline'),
        onRetry: _reload,
      );
    } else if (state.errorMessage != null && state.detail == null) {
      body = ErrorStateView(
        key: const ValueKey<String>('detail_error'),
        message: localizeBattleError(l10n, state.errorMessage),
        onRetry: _reload,
      );
    } else {
      final detail = state.detail!;
      final scoring = localizeBattleScoring(l10n, detail.scoringMode);
      final metaParts = [
        l10n.battleDetailMetaLine(
          detail.questionsCount,
          detail.answerTimeSec,
          detail.pickTimeSec,
          scoring,
        ),
        if (detail.maxQuestions != null)
          l10n.battleDetailMaxQuestions(detail.maxQuestions!),
      ].join(' · ');

      body = SingleChildScrollView(
        key: const ValueKey<String>('detail_content'),
        child: AdaptiveContentContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                detail.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.battleAuthorLabel(detail.ownerDisplayName),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                ),
              ),
              if (detail.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  detail.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.86),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                metaParts,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 20),
              AnimatedContainer(
                duration: AppMotion.resolve(context, AppMotion.standard),
                curve: AppMotion.curve,
                decoration: BoxDecoration(
                  color: _isPublicRoom
                      ? theme.colorScheme.primary.withValues(alpha: 0.08)
                      : theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _isPublicRoom
                        ? theme.colorScheme.primary.withValues(alpha: 0.35)
                        : colors.cardBorder.withValues(alpha: 0.6),
                  ),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: SwitchListTile.adaptive(
                    value: _isPublicRoom,
                    secondary: AnimatedContainer(
                      duration: AppMotion.resolve(context, AppMotion.standard),
                      curve: AppMotion.curve,
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _isPublicRoom
                            ? theme.colorScheme.primary.withValues(alpha: 0.14)
                            : colors.surfaceMuted,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: AppAnimatedSwitch(
                        duration: AppMotion.fast,
                        scaleBegin: 0.85,
                        child: Icon(
                          _isPublicRoom
                              ? Icons.public_rounded
                              : Icons.lock_outline_rounded,
                          key: ValueKey<bool>(_isPublicRoom),
                          size: 20,
                          color: _isPublicRoom
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.65),
                        ),
                      ),
                    ),
                    title: Text(
                      l10n.battlePublicRoomToggle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: AnimatedCrossFade(
                      duration:
                          AppMotion.resolve(context, AppMotion.stateSwitch),
                      firstCurve: AppMotion.curve,
                      secondCurve: AppMotion.curve,
                      sizeCurve: AppMotion.curve,
                      crossFadeState: _isPublicRoom
                          ? CrossFadeState.showFirst
                          : CrossFadeState.showSecond,
                      firstChild: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(l10n.battlePublicRoomHintOn),
                      ),
                      secondChild: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(l10n.battlePublicRoomHintOff),
                      ),
                    ),
                    onChanged: state.isCreatingRoom
                        ? null
                        : (value) => setState(() => _isPublicRoom = value),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: state.isCreatingRoom || state.isDeleting
                    ? null
                    : _createRoom,
                child: AnimatedSize(
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  curve: AppMotion.curve,
                  child: AppAnimatedSwitch(
                    duration: AppMotion.fast,
                    scaleBegin: 0.9,
                    child: state.isCreatingRoom
                        ? SizedBox(
                            key: const ValueKey<String>('create_loading'),
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : Text(
                            l10n.battleCreateRoomButton,
                            key: const ValueKey<String>('create_idle'),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return AppAnimatedSwitch(alignment: Alignment.topCenter, child: body);
  }
}
