import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/battle_entities.dart';
import '../bloc/battles_hub/battles_hub_bloc.dart';
import '../bloc/battles_hub/battles_hub_event.dart';
import '../bloc/battles_hub/battles_hub_state.dart';
import '../widgets/battle_error_localizer.dart';
import '../widgets/battle_offline_view.dart';
import 'battle_room_page.dart';
import 'battlefield_detail_page.dart';
import 'battlefield_editor_page.dart';

/// Online Battles Hub: Open Rooms / Public Battlefields / My Battlefields.
/// Uses manual refresh only (zero auto-polling timers, zero Hive cache).
class BattlesHubPage extends StatelessWidget {
  const BattlesHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BattlesHubBloc>(
      create: (_) => sl<BattlesHubBloc>()..add(const BattlesHubStarted()),
      child: const _BattlesHubView(),
    );
  }
}

class _BattlesHubView extends StatefulWidget {
  const _BattlesHubView();

  @override
  State<_BattlesHubView> createState() => _BattlesHubViewState();
}

class _BattlesHubViewState extends State<_BattlesHubView> {
  void _refreshActiveTab() {
    context.read<BattlesHubBloc>().add(const BattlesHubRefreshed());
  }

  Future<void> _openRoom(String roomCode, {String? initialTitle}) async {
    await Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => BattleRoomPage(
          roomCode: roomCode,
          initialTitle: initialTitle,
        ),
      ),
    );
    if (mounted) {
      context.read<BattlesHubBloc>().add(
            const BattlesHubRefreshed(tab: BattleHubTab.openRooms),
          );
    }
  }

  Future<void> _openBattlefieldDetail(String battlefieldId) async {
    final changed = await Navigator.of(context).push<bool>(
      AppPageRoute(
        builder: (_) => BattlefieldDetailPage(battlefieldId: battlefieldId),
      ),
    );
    if (changed == true && mounted) {
      context.read<BattlesHubBloc>().add(
            const BattlesHubRefreshed(tab: BattleHubTab.publicBattlefields),
          );
      context.read<BattlesHubBloc>().add(
            const BattlesHubRefreshed(tab: BattleHubTab.myBattlefields),
          );
    }
  }

  Future<void> _openCreateBattlefield() async {
    final saved = await Navigator.of(context).push<bool>(
      AppPageRoute(builder: (_) => const BattlefieldEditorPage()),
    );
    if (saved == true && mounted) {
      context.read<BattlesHubBloc>().add(
            const BattlesHubRefreshed(tab: BattleHubTab.myBattlefields),
          );
      context.read<BattlesHubBloc>().add(
            const BattlesHubRefreshed(tab: BattleHubTab.publicBattlefields),
          );
    }
  }

  Future<void> _showJoinByCodeSheet() async {
    final bloc = context.read<BattlesHubBloc>();
    bloc.add(const BattlesHubJoinStateCleared());
    final verifiedCode = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<BattlesHubBloc>.value(
        value: bloc,
        child: const _JoinByCodeSheet(),
      ),
    );
    if (verifiedCode != null && verifiedCode.isNotEmpty && mounted) {
      await _openRoom(verifiedCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<BattlesHubBloc, BattlesHubState>(
      builder: (context, state) {
        final showCreateFab = state.activeTab == BattleHubTab.publicBattlefields ||
            state.activeTab == BattleHubTab.myBattlefields;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.battlesTitle),
            actions: [
              IconButton(
                tooltip: l10n.battleRefreshTooltip,
                icon: const Icon(Icons.refresh_rounded),
                onPressed: _refreshActiveTab,
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: AppAnimatedSwitch(
            duration: AppMotion.fast,
            scaleBegin: 0.88,
            child: showCreateFab
                ? FloatingActionButton.extended(
                    key: const ValueKey<bool>(true),
                    onPressed: _openCreateBattlefield,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.battleCreateBattlefieldAction),
                  )
                : const SizedBox.shrink(key: ValueKey<bool>(false)),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdaptiveContentContainer(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: _BattlesHubTabSwitcher(
                  activeTab: state.activeTab,
                  onSelected: (tab) {
                    if (state.activeTab != tab) {
                      context
                          .read<BattlesHubBloc>()
                          .add(BattlesHubTabSelected(tab));
                    }
                  },
                ),
              ),
              AdaptiveContentContainer(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: _showJoinByCodeSheet,
                    icon: const Icon(Icons.pin_outlined, size: 18),
                    label: Text(l10n.battleJoinByCodeButton),
                  ),
                ),
              ),
              Expanded(
                child: AppAnimatedSwitch(
                  alignment: Alignment.topCenter,
                  slideBegin: const Offset(0, 0.015),
                  child: switch (state.activeTab) {
                    BattleHubTab.openRooms => _OpenRoomsTab(
                        key: const ValueKey<BattleHubTab>(
                          BattleHubTab.openRooms,
                        ),
                        state: state,
                        onRefresh: () async =>
                            context.read<BattlesHubBloc>().add(
                                  const BattlesHubRefreshed(
                                    tab: BattleHubTab.openRooms,
                                  ),
                                ),
                        onRoomTap: (room) => _openRoom(
                          room.roomCode,
                          initialTitle: room.battlefieldTitle,
                        ),
                      ),
                    BattleHubTab.publicBattlefields => _BattlefieldsTab(
                        key: const ValueKey<BattleHubTab>(
                          BattleHubTab.publicBattlefields,
                        ),
                        isLoading: state.isLoadingPublic,
                        isOffline: state.publicOffline,
                        error: state.publicError,
                        items: state.publicBattlefields,
                        emptyTitle: l10n.battlePublicEmptyTitle,
                        emptySubtitle: l10n.battlePublicEmptySubtitle,
                        showAuthor: true,
                        onRefresh: () async =>
                            context.read<BattlesHubBloc>().add(
                                  const BattlesHubRefreshed(
                                    tab: BattleHubTab.publicBattlefields,
                                  ),
                                ),
                        onTap: (bf) => _openBattlefieldDetail(bf.id),
                      ),
                    BattleHubTab.myBattlefields => _BattlefieldsTab(
                        key: const ValueKey<BattleHubTab>(
                          BattleHubTab.myBattlefields,
                        ),
                        isLoading: state.isLoadingMine,
                        isOffline: state.mineOffline,
                        error: state.mineError,
                        items: state.myBattlefields,
                        emptyTitle: l10n.battleMineEmptyTitle,
                        emptySubtitle: l10n.battleMineEmptySubtitle,
                        showAuthor: false,
                        onRefresh: () async =>
                            context.read<BattlesHubBloc>().add(
                                  const BattlesHubRefreshed(
                                    tab: BattleHubTab.myBattlefields,
                                  ),
                                ),
                        onTap: (bf) => _openBattlefieldDetail(bf.id),
                      ),
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BattlesHubTabSwitcher extends StatelessWidget {
  const _BattlesHubTabSwitcher({
    required this.activeTab,
    required this.onSelected,
  });

  final BattleHubTab activeTab;
  final ValueChanged<BattleHubTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final tabs = [
      (BattleHubTab.openRooms, l10n.battleTabOpenRooms),
      (BattleHubTab.publicBattlefields, l10n.battleTabPublic),
      (BattleHubTab.myBattlefields, l10n.battleTabMine),
    ];
    final selectedIndex = tabs.indexWhere((t) => t.$1 == activeTab);
    final safeIndex = selectedIndex < 0 ? 0 : selectedIndex;
    final alignX = -1.0 + (2.0 * safeIndex / (tabs.length - 1));

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.cardBorder.withValues(alpha: 0.5)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: Alignment(alignX, 0),
              duration: AppMotion.resolve(context, AppMotion.standard),
              curve: AppMotion.curve,
              child: FractionallySizedBox(
                widthFactor: 1 / tabs.length,
                heightFactor: 1.0,
                child: AnimatedContainer(
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  curve: AppMotion.curve,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (tab, label) in tabs)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelected(tab),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedDefaultTextStyle(
                            duration:
                                AppMotion.resolve(context, AppMotion.fast),
                            curve: AppMotion.curve,
                            style:
                                (theme.textTheme.labelLarge ?? const TextStyle())
                                    .copyWith(
                              fontWeight: tab == activeTab
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: tab == activeTab
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface
                                      .withValues(alpha: 0.72),
                            ),
                            child: Text(label, maxLines: 1),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OpenRoomsTab extends StatelessWidget {
  const _OpenRoomsTab({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.onRoomTap,
  });

  final BattlesHubState state;
  final Future<void> Function() onRefresh;
  final ValueChanged<PublicBattleRoomEntity> onRoomTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final Widget content;
    if (state.isLoadingOpenRooms && state.openRooms.isEmpty) {
      content = const AdaptiveContentContainer(
        key: ValueKey<String>('open_rooms_loading'),
        child: SkeletonListView(itemCount: 3, itemHeight: 92),
      );
    } else if (state.openRoomsOffline) {
      content = BattleOfflineView(
        key: const ValueKey<String>('open_rooms_offline'),
        onRetry: onRefresh,
      );
    } else if (state.openRoomsError != null && state.openRooms.isEmpty) {
      content = ErrorStateView(
        key: const ValueKey<String>('open_rooms_error'),
        message: localizeBattleError(l10n, state.openRoomsError),
        onRetry: onRefresh,
      );
    } else {
      content = RefreshIndicator(
        key: const ValueKey<String>('open_rooms_data'),
        onRefresh: onRefresh,
        child: AppAnimatedSwitch(
          alignment: Alignment.topCenter,
          child: state.openRooms.isEmpty
              ? ListView(
                  key: const ValueKey<String>('open_rooms_empty'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 40),
                    EmptyStateView(
                      icon: Icons.meeting_room_outlined,
                      title: l10n.battleOpenRoomsEmptyTitle,
                      subtitle: l10n.battleOpenRoomsEmptySubtitle,
                    ),
                  ],
                )
              : AnimatedOpacity(
                  key: const ValueKey<String>('open_rooms_list'),
                  opacity: state.isLoadingOpenRooms ? 0.56 : 1.0,
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  curve: AppMotion.curve,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    itemCount: state.openRooms.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final room = state.openRooms[index];
                      final scoring =
                          localizeBattleScoring(l10n, room.scoringMode);
                      return Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1008),
                          child: PressableScale(
                            pressedScale: 0.97,
                            child: Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => onRoomTap(room),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              room.battlefieldTitle,
                                              softWrap: true,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              l10n.battleHostLabel(
                                                room.hostDisplayName,
                                              ),
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: theme
                                                    .colorScheme.onSurface
                                                    .withValues(alpha: 0.7),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              l10n.battleOpenRoomMeta(
                                                room.participantsCount,
                                                room.maxPlayers,
                                                room.answerTimeSec,
                                                scoring,
                                              ),
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color:
                                                    theme.colorScheme.primary,
                                                fontWeight: FontWeight.w600,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.45),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      );
    }

    return AppAnimatedSwitch(alignment: Alignment.topCenter, child: content);
  }
}

class _BattlefieldsTab extends StatelessWidget {
  const _BattlefieldsTab({
    super.key,
    required this.isLoading,
    required this.isOffline,
    required this.error,
    required this.items,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.showAuthor,
    required this.onRefresh,
    required this.onTap,
  });

  final bool isLoading;
  final bool isOffline;
  final String? error;
  final List<BattlefieldSummaryEntity> items;
  final String emptyTitle;
  final String emptySubtitle;
  final bool showAuthor;
  final Future<void> Function() onRefresh;
  final ValueChanged<BattlefieldSummaryEntity> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final Widget content;
    if (isLoading && items.isEmpty) {
      content = const AdaptiveContentContainer(
        key: ValueKey<String>('battlefields_loading'),
        child: SkeletonListView(itemCount: 3, itemHeight: 92),
      );
    } else if (isOffline) {
      content = BattleOfflineView(
        key: const ValueKey<String>('battlefields_offline'),
        onRetry: onRefresh,
      );
    } else if (error != null && items.isEmpty) {
      content = ErrorStateView(
        key: const ValueKey<String>('battlefields_error'),
        message: localizeBattleError(l10n, error),
        onRetry: onRefresh,
      );
    } else {
      content = RefreshIndicator(
        key: const ValueKey<String>('battlefields_data'),
        onRefresh: onRefresh,
        child: AppAnimatedSwitch(
          alignment: Alignment.topCenter,
          child: items.isEmpty
              ? ListView(
                  key: const ValueKey<String>('battlefields_empty'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 40),
                    EmptyStateView(
                      icon: Icons.quiz_outlined,
                      title: emptyTitle,
                      subtitle: emptySubtitle,
                    ),
                  ],
                )
              : AnimatedOpacity(
                  key: const ValueKey<String>('battlefields_list'),
                  opacity: isLoading ? 0.56 : 1.0,
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  curve: AppMotion.curve,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 92),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final bf = items[index];
                      final scoring =
                          localizeBattleScoring(l10n, bf.scoringMode);
                      final visibilityLabel = bf.visibility == 'public'
                          ? l10n.battleVisibilityPublic
                          : l10n.battleVisibilityCode;

                      return Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1008),
                          child: PressableScale(
                            pressedScale: 0.97,
                            child: Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => onTap(bf),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              bf.title,
                                              softWrap: true,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            if (bf.description.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                bf.description,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: theme
                                                      .colorScheme.onSurface
                                                      .withValues(alpha: 0.7),
                                                ),
                                              ),
                                            ],
                                            const SizedBox(height: 6),
                                            Text(
                                              [
                                                l10n.battleQuestionsCount(
                                                  bf.questionsCount,
                                                ),
                                                l10n.battleSecondsShort(
                                                  bf.answerTimeSec,
                                                ),
                                                scoring,
                                                if (showAuthor)
                                                  l10n.battleAuthorLabel(
                                                    bf.ownerDisplayName,
                                                  )
                                                else
                                                  visibilityLabel,
                                              ].join(' · '),
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color: theme
                                                    .colorScheme.onSurface
                                                    .withValues(alpha: 0.65),
                                                fontWeight: FontWeight.w600,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.45),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      );
    }

    return AppAnimatedSwitch(alignment: Alignment.topCenter, child: content);
  }
}

class _JoinByCodeSheet extends StatefulWidget {
  const _JoinByCodeSheet();

  @override
  State<_JoinByCodeSheet> createState() => _JoinByCodeSheetState();
}

class _JoinByCodeSheetState extends State<_JoinByCodeSheet> {
  final _codeCtrl = TextEditingController();
  int _initialJoinRevision = 0;

  @override
  void initState() {
    super.initState();
    _codeCtrl.addListener(_onChanged);
    _initialJoinRevision = context.read<BattlesHubBloc>().state.joinRevision;
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _codeCtrl.removeListener(_onChanged);
    _codeCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _codeCtrl.text.trim();
    if (code.length != 4) return;
    FocusScope.of(context).unfocus();
    context.read<BattlesHubBloc>().add(BattlesHubJoinByCodeSubmitted(code));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;

    return BlocConsumer<BattlesHubBloc, BattlesHubState>(
      listenWhen: (prev, curr) => prev.joinRevision != curr.joinRevision,
      listener: (ctx, state) {
        if (state.joinRevision > _initialJoinRevision &&
            state.verifiedRoomCode != null) {
          Navigator.of(ctx).pop(state.verifiedRoomCode);
        }
      },
      builder: (context, state) {
        final code = _codeCtrl.text.trim();
        final isComplete = code.length == 4;
        final canSubmit = isComplete && !state.isCheckingCode;
        final hasError = state.joinErrorCode != null;
        final errorText = hasError
            ? localizeBattleError(
                l10n,
                state.joinErrorCode,
                isNetwork: state.joinErrorOffline,
              )
            : null;
        final fieldBorderColor = hasError
            ? theme.colorScheme.error
            : (isComplete ? theme.colorScheme.primary : colors.cardBorder);
        final fieldBgColor = hasError
            ? theme.colorScheme.error.withValues(alpha: 0.06)
            : (isComplete
                ? theme.colorScheme.primary.withValues(alpha: 0.08)
                : colors.surfaceMuted);

        return Padding(
          padding: EdgeInsets.only(bottom: viewInsets),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.battleJoinByCodeTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedContainer(
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  curve: AppMotion.curve,
                  decoration: BoxDecoration(
                    color: fieldBgColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: fieldBorderColor,
                      width: (hasError || isComplete) ? 1.8 : 1.0,
                    ),
                  ),
                  child: TextField(
                    controller: _codeCtrl,
                    autofocus: true,
                    enabled: !state.isCheckingCode,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    textAlign: TextAlign.center,
                    maxLength: 4,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 8,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.battleRoomCodeLabel,
                      hintText: l10n.battleRoomCodeHint,
                      counterText: '',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                ),
                AnimatedSize(
                  duration: AppMotion.resolve(context, AppMotion.standard),
                  curve: AppMotion.curve,
                  alignment: Alignment.topCenter,
                  child: AppAnimatedSwitch(
                    duration: AppMotion.fast,
                    alignment: AlignmentDirectional.centerStart,
                    child: errorText != null
                        ? Padding(
                            key: ValueKey<String>(errorText),
                            padding: const EdgeInsets.only(top: 8, left: 4),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  size: 16,
                                  color: theme.colorScheme.error,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    errorText,
                                    softWrap: true,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.error,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(
                            key: ValueKey<String>('join_no_error'),
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedOpacity(
                  opacity: (canSubmit || state.isCheckingCode) ? 1.0 : 0.65,
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  curve: AppMotion.curve,
                  child: FilledButton(
                    onPressed: canSubmit ? _submit : null,
                    child: AnimatedSize(
                      duration: AppMotion.resolve(context, AppMotion.fast),
                      curve: AppMotion.curve,
                      child: AppAnimatedSwitch(
                        duration: AppMotion.fast,
                        scaleBegin: 0.9,
                        child: state.isCheckingCode
                            ? SizedBox(
                                key: const ValueKey<bool>(true),
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: theme.colorScheme.onPrimary,
                                ),
                              )
                            : Text(
                                l10n.battleJoinRoomAction,
                                key: const ValueKey<bool>(false),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
