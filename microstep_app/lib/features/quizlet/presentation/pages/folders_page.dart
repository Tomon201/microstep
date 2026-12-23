import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/guest_auth_guard.dart';
import '../../../../core/widgets/mastery_progress_bar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../mistakes/presentation/pages/mistakes_workout_page.dart';
import '../../../profile/presentation/bloc/profile/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile/profile_event.dart';
import '../../../profile/presentation/bloc/profile/profile_state.dart';
import '../../domain/entities/quizlet_entities.dart';
import '../bloc/folders/folders_bloc.dart';
import '../bloc/folders/folders_event.dart';
import '../bloc/folders/folders_state.dart';
import '../widgets/folder_appearance.dart';
import '../widgets/quizlet_v11_widgets.dart';
import 'folder_detail_page.dart';
import 'module_detail_page.dart';
import 'module_editor_page.dart';
import 'smart_import_page.dart';

/// Quizlet Hub tab («Папки» & «Колоды») aligned with v11 mockups.
class FoldersPage extends StatelessWidget {
  const FoldersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isGuest = context.read<AuthBloc>().state.isGuest;
    return BlocProvider<FoldersBloc>(
      create: (_) => sl<FoldersBloc>()
        ..add(FoldersRequested(tab: isGuest ? 'public' : 'my')),
      child: _FoldersView(initialTab: isGuest ? 'public' : 'my'),
    );
  }
}

class _FoldersView extends StatefulWidget {
  const _FoldersView({required this.initialTab});

  final String initialTab;

  @override
  State<_FoldersView> createState() => _FoldersViewState();
}

class _FoldersViewState extends State<_FoldersView> {
  final _searchCtrl = TextEditingController();
  late String _activeTab;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _reload() {
    final q = _searchCtrl.text.trim();
    context.read<FoldersBloc>().add(
          FoldersRequested(tab: _activeTab, query: q.isEmpty ? null : q),
        );
  }

  Future<void> _showCreateSheet() async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.quizletCreateSheetTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.create_new_folder_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(
                        l10n.foldersCreateFolder,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        _showFolderDialog();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.style_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(
                        l10n.quizletCreateDeckManual,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        _openDeckBuilder();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.upload_file_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(
                        l10n.quizletCreateDeckImport,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        _openSmartImportCreate();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showFolderDialog({FolderEntity? existing}) async {
    if (existing == null) {
      final ok = await requireRegisteredUserOrPrompt(context);
      if (!ok || !mounted) return;
    }
    final l10n = AppLocalizations.of(context);
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    var colorHex = existing?.colorHex ?? FolderAppearance.colorHexPalette.first;
    var iconName = existing?.iconName ?? FolderAppearance.iconNames.first;
    var isPublic = existing?.isPublic ?? true;

    await showDialogWithControllers<void>(
      context: context,
      controllers: [titleCtrl, descCtrl],
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? l10n.foldersCreateFolder
                : l10n.quizletEditFolderTitle,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration:
                      InputDecoration(labelText: l10n.foldersTitleLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration:
                      InputDecoration(labelText: l10n.foldersDescriptionLabel),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.quizletFolderColorLabel,
                  style: Theme.of(ctx).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: FolderAppearance.colorHexPalette.map((hex) {
                    final selected =
                        colorHex.toUpperCase() == hex.toUpperCase();
                    final c = FolderAppearance.resolveColor(ctx, hex);
                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => setDialogState(() => colorHex = hex),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? Theme.of(ctx).colorScheme.onSurface
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: selected
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.quizletFolderIconLabel,
                  style: Theme.of(ctx).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: FolderAppearance.iconNames.map((name) {
                    final selected = iconName == name;
                    final activeColor =
                        FolderAppearance.resolveColor(ctx, colorHex);
                    return ChoiceChip(
                      label: Icon(
                        FolderAppearance.resolveIcon(name),
                        size: 18,
                      ),
                      selected: selected,
                      selectedColor: activeColor.withValues(alpha: 0.2),
                      onSelected: (_) => setDialogState(() => iconName = name),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.commonPublic),
                  value: isPublic,
                  onChanged: (v) => setDialogState(() => isPublic = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;
                if (existing == null) {
                  context.read<FoldersBloc>().add(
                        FolderCreated(
                          title: title,
                          description: descCtrl.text.trim(),
                          colorHex: colorHex,
                          iconName: iconName,
                          isPublic: isPublic,
                        ),
                      );
                } else {
                  context.read<FoldersBloc>().add(
                        FolderUpdated(
                          folderId: existing.id,
                          title: title,
                          description: descCtrl.text.trim(),
                          colorHex: colorHex,
                          iconName: iconName,
                          isPublic: isPublic,
                        ),
                      );
                }
                Navigator.of(dialogCtx).pop();
              },
              child: Text(
                existing == null ? l10n.commonCreate : l10n.commonSave,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteFolder(FolderEntity folder) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.commonDelete),
        content: Text(l10n.quizletDeleteFolderConfirm(folder.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<FoldersBloc>().add(FolderDeleted(folder.id));
    }
  }

  Future<void> _confirmDeleteModule(ModuleSummaryEntity mod) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.commonDelete),
        content: Text(l10n.quizletDeleteDeckConfirm(mod.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<FoldersBloc>().add(HubModuleDeleted(mod.id));
    }
  }

  Future<void> _openDeckBuilder({String? moduleId}) async {
    final ok = await requireRegisteredUserOrPrompt(context);
    if (!ok || !mounted) return;
    final saved = await Navigator.of(context).push<bool>(
      AppPageRoute(
        builder: (_) => ModuleEditorPage(moduleId: moduleId),
      ),
    );
    if (saved == true && mounted) {
      _reload();
    }
  }

  Future<void> _openSmartImportCreate() async {
    final ok = await requireRegisteredUserOrPrompt(context);
    if (!ok || !mounted) return;
    final created = await Navigator.of(context).push<bool>(
      AppPageRoute(builder: (_) => const SmartImportPage()),
    );
    if (created == true && mounted) {
      _reload();
    }
  }

  Future<void> _openModuleDetail(String moduleId, {String? heroTag}) async {
    await Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => ModuleDetailPage(moduleId: moduleId, heroTag: heroTag),
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _openFolderDetail(FolderEntity folder, {String? heroTag}) async {
    await Navigator.of(context).push(
      AppPageRoute(
        builder: (_) => FolderDetailPage(
          folderId: folder.id,
          heroTag: heroTag,
        ),
      ),
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final currentUserId = context.select<AuthBloc, String?>(
      (b) => b.state.user?.id,
    );
    final isGuest = context.select<AuthBloc, bool>((b) => b.state.isGuest);
    final isWide = AdaptiveBreakpoints.isWide(context);
    final bottomPadding = isWide ? 24.0 : 104.0;
    final pendingMistakes = context.select<ProfileBloc, int>((b) {
      final s = b.state;
      return s is ProfileLoaded ? s.dashboard.pendingMistakesCount : 0;
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navCards),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: const StadiumBorder(),
              ),
              onPressed: () => _showFolderDialog(),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.foldersCreateButtonShort),
            ),
          ),
        ],
      ),
      body: BlocConsumer<FoldersBloc, FoldersState>(
        listenWhen: (prev, curr) {
          if (curr is FoldersLoaded && prev is FoldersLoaded) {
            return curr.actionError != prev.actionError &&
                curr.actionError != null;
          }
          return curr is FoldersLoaded && curr.actionError != null;
        },
        listener: (context, state) {
          if (state is FoldersLoaded && state.actionError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.actionError!)),
            );
          }
        },
        builder: (context, state) {
          final activeFilter = state is FoldersLoaded
              ? state.contentFilter
              : QuizletHubFilter.all;

          return Column(
            children: [
              AdaptiveContentContainer(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onSubmitted: (_) => _reload(),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: l10n.quizletSearchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: AppAnimatedSwitch(
                          duration: AppMotion.fast,
                          scaleBegin: 0.85,
                          child: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  key: const ValueKey<bool>(true),
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    _reload();
                                  },
                                )
                              : IconButton(
                                  key: const ValueKey<bool>(false),
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  onPressed: _reload,
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    QuizletPillTabBar<String>(
                      selectedValue: _activeTab,
                      options: [
                        QuizletPillTabOption(
                          value: 'my',
                          label: l10n.foldersTabMy,
                        ),
                        QuizletPillTabOption(
                          value: 'public',
                          label: l10n.foldersTabExplore,
                        ),
                      ],
                      onChanged: (val) async {
                        if (val == 'my' && isGuest) {
                          final ok = await requireRegisteredUserOrPrompt(context);
                          if (!ok || !mounted) return;
                        }
                        setState(() => _activeTab = val);
                        _reload();
                      },
                    ),
                    if (!isGuest && pendingMistakes > 0) ...[
                      const SizedBox(height: 12),
                      Material(
                        color: colors.warningAmber.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () async {
                            await Navigator.of(context).push(
                              AppPageRoute(
                                builder: (_) => const MistakesWorkoutPage(),
                              ),
                            );
                            if (context.mounted) {
                              context.read<ProfileBloc>().add(
                                    const ProfileDashboardRequested(
                                      silent: true,
                                    ),
                                  );
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    colors.warningAmber.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.healing_rounded,
                                  color: colors.warningAmber,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l10n.foldersMistakesBanner(pendingMistakes),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.7),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterPillChip(
                            label: l10n.quizletFilterAll,
                            selected: activeFilter == QuizletHubFilter.all,
                            onTap: () => context.read<FoldersBloc>().add(
                                  const FoldersContentFilterChanged(
                                    QuizletHubFilter.all,
                                  ),
                                ),
                          ),
                          const SizedBox(width: 8),
                          _FilterPillChip(
                            label: l10n.quizletFilterFolders,
                            selected: activeFilter == QuizletHubFilter.folders,
                            onTap: () => context.read<FoldersBloc>().add(
                                  const FoldersContentFilterChanged(
                                    QuizletHubFilter.folders,
                                  ),
                                ),
                          ),
                          const SizedBox(width: 8),
                          _FilterPillChip(
                            label: l10n.quizletFilterDecks,
                            selected: activeFilter == QuizletHubFilter.decks,
                            onTap: () => context.read<FoldersBloc>().add(
                                  const FoldersContentFilterChanged(
                                    QuizletHubFilter.decks,
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    final Widget body;
                    if (state is FoldersLoading) {
                      body = const SingleChildScrollView(
                        key: ValueKey<String>('folders_loading'),
                        child: AdaptiveContentContainer(
                          child: SkeletonListView(itemCount: 4),
                        ),
                      );
                    } else if (state is FoldersError) {
                      body = ErrorStateView(
                        key: const ValueKey<String>('folders_error'),
                        message: state.message,
                        onRetry: _reload,
                      );
                    } else if (state is FoldersEmpty) {
                      body = EmptyStateView(
                        key: const ValueKey<String>('folders_empty'),
                        icon: Icons.folder_open_outlined,
                        title: l10n.quizletEmptyTitle,
                        subtitle: l10n.quizletEmptySubtitle,
                        ctaLabel: l10n.quizletCreateDeckManual,
                        onCtaPressed: () => _openDeckBuilder(),
                      );
                    } else if (state is! FoldersLoaded) {
                      body = const SizedBox.shrink(
                        key: ValueKey<String>('folders_idle'),
                      );
                    } else {
                      final showFolders =
                          state.contentFilter != QuizletHubFilter.decks &&
                              state.folders.isNotEmpty;
                      final showDecks =
                          state.contentFilter != QuizletHubFilter.folders &&
                              state.modules.isNotEmpty;

                      if (!showFolders && !showDecks) {
                        body = EmptyStateView(
                          key: ValueKey<String>(
                            'folders_filtered_empty_${state.contentFilter.name}',
                          ),
                          icon: Icons.style_outlined,
                          title: l10n.quizletEmptyTitle,
                          subtitle: l10n.quizletEmptySubtitle,
                          ctaLabel: l10n.quizletCreateDeckManual,
                          onCtaPressed: () => _openDeckBuilder(),
                        );
                      } else {
                        body = RefreshIndicator(
                          key: ValueKey<String>(
                            'folders_loaded_${_activeTab}_${state.contentFilter.name}',
                          ),
                          onRefresh: () async => _reload(),
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: AdaptiveContentContainer(
                              padding: EdgeInsets.fromLTRB(
                                16,
                                8,
                                16,
                                bottomPadding,
                              ),
                              child: StaggeredColumn(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (showFolders) ...[
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        final isTwoCol =
                                            constraints.maxWidth >= 680;
                                        final cardWidth = isTwoCol
                                            ? (constraints.maxWidth - 12) / 2
                                            : constraints.maxWidth;
                                        return Wrap(
                                          spacing: 12,
                                          runSpacing: 12,
                                          children:
                                              state.folders.map((folder) {
                                            final isOwner =
                                                currentUserId != null &&
                                                    folder.ownerId ==
                                                        currentUserId;
                                            return SizedBox(
                                              width: cardWidth,
                                              child: _FolderCard(
                                                folder: folder,
                                                heroTag:
                                                    'hub_folder_${folder.id}',
                                                isOwner: isOwner,
                                                isPublicTab:
                                                    _activeTab == 'public',
                                                onTap: () => _openFolderDetail(
                                                  folder,
                                                  heroTag:
                                                      'hub_folder_${folder.id}',
                                                ),
                                                onEdit: isOwner
                                                    ? () => _showFolderDialog(
                                                          existing: folder,
                                                        )
                                                    : null,
                                                onDelete: isOwner
                                                    ? () =>
                                                        _confirmDeleteFolder(
                                                          folder,
                                                        )
                                                    : null,
                                                onToggleSave: !isOwner &&
                                                        folder.isPublic
                                                    ? () async {
                                                        if (isGuest) {
                                                          final ok =
                                                              await requireRegisteredUserOrPrompt(
                                                            context,
                                                          );
                                                          if (!ok || !mounted) {
                                                            return;
                                                          }
                                                        }
                                                        if (!context.mounted) {
                                                          return;
                                                        }
                                                        context
                                                            .read<FoldersBloc>()
                                                            .add(
                                                              FolderSaveToggled(
                                                                folderId:
                                                                    folder.id,
                                                                save: !folder
                                                                    .isSaved,
                                                              ),
                                                            );
                                                      }
                                                    : null,
                                              ),
                                            );
                                          }).toList(),
                                        );
                                      },
                                    ),
                                  ],
                                  if (showFolders && showDecks)
                                    const SizedBox(height: 22),
                                  if (showDecks) ...[
                                    SectionHeaderRow(
                                      title:
                                          '${l10n.quizletDecksSection} (${state.modules.length})',
                                    ),
                                    const SizedBox(height: 10),
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        final isTwoCol =
                                            constraints.maxWidth >= 680;
                                        final cardWidth = isTwoCol
                                            ? (constraints.maxWidth - 12) / 2
                                            : constraints.maxWidth;
                                        return Wrap(
                                          spacing: 12,
                                          runSpacing: 10,
                                          children: state.modules.map((mod) {
                                            final isOwner =
                                                currentUserId != null &&
                                                    mod.ownerId ==
                                                        currentUserId;
                                            return SizedBox(
                                              width: cardWidth,
                                              child: _DeckSummaryCard(
                                                module: mod,
                                                heroTag: 'hub_deck_${mod.id}',
                                                isOwner: isOwner,
                                                onTap: () => _openModuleDetail(
                                                  mod.id,
                                                  heroTag: 'hub_deck_${mod.id}',
                                                ),
                                                onEdit: isOwner
                                                    ? () => _openDeckBuilder(
                                                          moduleId: mod.id,
                                                        )
                                                    : null,
                                                onDelete: isOwner
                                                    ? () =>
                                                        _confirmDeleteModule(
                                                          mod,
                                                        )
                                                    : null,
                                              ),
                                            );
                                          }).toList(),
                                        );
                                      },
                                    ),
                                  ],
                                  const SizedBox(height: 18),
                                  QuizletTintedActionButton(
                                    icon: Icons.add_rounded,
                                    label: l10n.quizletCreateSheetTitle,
                                    onPressed: _showCreateSheet,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }
                    }

                    return AppAnimatedSwitch(
                      alignment: Alignment.topCenter,
                      child: body,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterPillChip extends StatelessWidget {
  const _FilterPillChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return PressableScale(
      pressedScale: 0.96,
      enableHaptics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.resolve(context, AppMotion.fast),
          curve: AppMotion.curve,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? theme.colorScheme.primary : colors.surfaceMuted,
            borderRadius: BorderRadius.circular(20),
          ),
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.resolve(context, AppMotion.fast),
            curve: AppMotion.curve,
            style: (theme.textTheme.labelMedium ?? const TextStyle()).copyWith(
              fontWeight: FontWeight.w700,
              color: selected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.78),
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

class _DeckSummaryCard extends StatelessWidget {
  const _DeckSummaryCard({
    required this.module,
    required this.isOwner,
    required this.onTap,
    this.heroTag,
    this.onEdit,
    this.onDelete,
  });

  final ModuleSummaryEntity module;
  final bool isOwner;
  final VoidCallback onTap;
  final String? heroTag;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final masteredPct = module.mastery.masteredPercent.round();
    final deckIcon = Icon(
      Icons.style_rounded,
      size: 22,
      color: theme.colorScheme.primary,
    );

    return PressableScale(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (heroTag != null)
                      Hero(tag: heroTag!, child: deckIcon)
                    else
                      deckIcon,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          module.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.commonTermsCount(module.termsCount),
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
                  if (module.favoritesCount > 0) ...[
                    Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: colors.warningAmber,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${module.favoritesCount}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  if (isOwner)
                    PopupMenuButton<String>(
                      onSelected: (val) {
                        if (val == 'edit') onEdit?.call();
                        if (val == 'delete') onDelete?.call();
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(l10n.commonEdit),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(l10n.commonDelete),
                        ),
                      ],
                    )
                  else
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                ],
              ),
              if (module.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  module.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: MasteryProgressBar(mastery: module.mastery)),
                  const SizedBox(width: 10),
                  Text(
                    '$masteredPct%',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

class _FolderCard extends StatelessWidget {
  const _FolderCard({
    required this.folder,
    required this.isOwner,
    required this.isPublicTab,
    required this.onTap,
    this.heroTag,
    this.onEdit,
    this.onDelete,
    this.onToggleSave,
  });

  final FolderEntity folder;
  final bool isOwner;
  final bool isPublicTab;
  final VoidCallback onTap;
  final String? heroTag;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final folderColor = FolderAppearance.resolveColor(context, folder.colorHex);
    final folderIcon = FolderAppearance.resolveIcon(folder.iconName);
    final iconWidget = Icon(folderIcon, size: 28, color: folderColor);

    final subtitleText = isPublicTab
        ? '${l10n.commonModulesCount(folder.modulesCount)} · ${l10n.commonTermsCount(folder.termsCount)} · ${folder.ownerName}'
        : '${l10n.commonModulesCount(folder.modulesCount)} · ${l10n.commonTermsCount(folder.termsCount)}';

    return PressableScale(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 34,
                  decoration: BoxDecoration(
                    color: folderColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                if (heroTag != null)
                  Hero(tag: heroTag!, child: iconWidget)
                else
                  iconWidget,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      folder.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.68),
                      ),
                    ),
                  ],
                ),
              ),
              if (isPublicTab && onToggleSave != null)
                IconButton(
                  tooltip: folder.isSaved
                      ? l10n.foldersSavedLabel
                      : l10n.foldersSaveAction,
                  icon: Icon(
                    folder.isSaved
                        ? Icons.bookmark_added_rounded
                        : Icons.bookmark_add_outlined,
                    color:
                        folder.isSaved ? theme.colorScheme.primary : null,
                  ),
                  onPressed: onToggleSave,
                ),
              if (isOwner)
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                  onSelected: (val) {
                    if (val == 'edit') onEdit?.call();
                    if (val == 'delete') onDelete?.call();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(l10n.commonEdit),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(l10n.commonDelete),
                    ),
                  ],
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
