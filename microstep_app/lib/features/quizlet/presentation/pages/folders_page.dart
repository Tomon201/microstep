import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/mastery_progress_bar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../mistakes/presentation/pages/mistakes_workout_page.dart';
import '../../../profile/presentation/pages/wallet_page.dart';
import '../../domain/entities/quizlet_entities.dart';
import '../bloc/folders/folders_bloc.dart';
import '../bloc/folders/folders_event.dart';
import '../bloc/folders/folders_state.dart';
import '../widgets/folder_appearance.dart';
import 'folder_detail_page.dart';
import 'module_detail_page.dart';
import 'module_editor_page.dart';
import 'smart_import_page.dart';

/// Quizlet Hub tab (Flashcard Decks & Folders) styled after v11 design system.
class FoldersPage extends StatelessWidget {
  const FoldersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FoldersBloc>(
      create: (_) => sl<FoldersBloc>()..add(const FoldersRequested(tab: 'my')),
      child: const _FoldersView(),
    );
  }
}

class _FoldersView extends StatefulWidget {
  const _FoldersView();

  @override
  State<_FoldersView> createState() => _FoldersViewState();
}

class _FoldersViewState extends State<_FoldersView> {
  final _searchCtrl = TextEditingController();
  String _activeTab = 'my';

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

  Future<void> _showFolderDialog({FolderEntity? existing}) async {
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
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ModuleEditorPage(moduleId: moduleId),
      ),
    );
    if (saved == true && mounted) {
      _reload();
    }
  }

  Future<void> _openSmartImportCreate() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const SmartImportPage()),
    );
    if (created == true && mounted) {
      _reload();
    }
  }

  Future<void> _openModuleDetail(String moduleId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ModuleDetailPage(moduleId: moduleId)),
    );
    if (mounted) _reload();
  }

  Future<void> _openFolderDetail(FolderEntity folder) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FolderDetailPage(folderId: folder.id),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.quizletHubTitle),
        actions: [
          IconButton(
            tooltip: l10n.mistakesWorkoutTitle,
            icon: const Icon(Icons.healing_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MistakesWorkoutPage()),
            ),
          ),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: CoinsBalancePill(
                  balance: authState.user?.coinsBalance ?? 0,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WalletPage()),
                  ),
                ),
              );
            },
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
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onSubmitted: (_) => _reload(),
                      decoration: InputDecoration(
                        hintText: l10n.quizletSearchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_searchCtrl.text.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _reload();
                                },
                              ),
                            IconButton(
                              icon: const Icon(Icons.arrow_forward_rounded),
                              onPressed: _reload,
                            ),
                          ],
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SegmentedButton<String>(
                            segments: [
                              ButtonSegment(
                                value: 'my',
                                label: Text(l10n.foldersTabMy),
                              ),
                              ButtonSegment(
                                value: 'public',
                                label: Text(l10n.foldersTabPublic),
                              ),
                            ],
                            selected: {_activeTab},
                            onSelectionChanged: (sel) {
                              setState(() => _activeTab = sel.first);
                              _reload();
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text(l10n.quizletFilterAll),
                            selected: activeFilter == QuizletHubFilter.all,
                            onSelected: (_) => context.read<FoldersBloc>().add(
                                  const FoldersContentFilterChanged(
                                    QuizletHubFilter.all,
                                  ),
                                ),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(l10n.quizletFilterDecks),
                            selected: activeFilter == QuizletHubFilter.decks,
                            onSelected: (_) => context.read<FoldersBloc>().add(
                                  const FoldersContentFilterChanged(
                                    QuizletHubFilter.decks,
                                  ),
                                ),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(l10n.quizletFilterFolders),
                            selected: activeFilter == QuizletHubFilter.folders,
                            onSelected: (_) => context.read<FoldersBloc>().add(
                                  const FoldersContentFilterChanged(
                                    QuizletHubFilter.folders,
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _QuickHubActionButton(
                            icon: Icons.add_box_rounded,
                            label: l10n.quizletCreateDeckManual,
                            color: colors.warningAmber,
                            filled: true,
                            onTap: () => _openDeckBuilder(),
                          ),
                          const SizedBox(width: 8),
                          _QuickHubActionButton(
                            icon: Icons.upload_file_rounded,
                            label: l10n.quizletCreateDeckImport,
                            color: theme.colorScheme.primary,
                            onTap: _openSmartImportCreate,
                          ),
                          const SizedBox(width: 8),
                          _QuickHubActionButton(
                            icon: Icons.create_new_folder_outlined,
                            label: l10n.quizletCreateFolderAction,
                            color: theme.colorScheme.primary,
                            onTap: () => _showFolderDialog(),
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
                    if (state is FoldersLoading) {
                      return const SingleChildScrollView(
                        child: AdaptiveContentContainer(
                          child: SkeletonListView(itemCount: 4),
                        ),
                      );
                    }
                    if (state is FoldersError) {
                      return ErrorStateView(
                        message: state.message,
                        onRetry: _reload,
                      );
                    }
                    if (state is FoldersEmpty) {
                      return EmptyStateView(
                        icon: Icons.style_outlined,
                        title: l10n.quizletEmptyTitle,
                        subtitle: l10n.quizletEmptySubtitle,
                        ctaLabel: l10n.quizletCreateDeckManual,
                        onCtaPressed: () => _openDeckBuilder(),
                      );
                    }
                    if (state is! FoldersLoaded) return const SizedBox.shrink();

                    final showFolders =
                        state.contentFilter != QuizletHubFilter.decks &&
                            state.folders.isNotEmpty;
                    final showDecks =
                        state.contentFilter != QuizletHubFilter.folders &&
                            state.modules.isNotEmpty;

                    if (!showFolders && !showDecks) {
                      return EmptyStateView(
                        icon: Icons.style_outlined,
                        title: l10n.quizletEmptyTitle,
                        subtitle: l10n.quizletEmptySubtitle,
                        ctaLabel: l10n.quizletCreateDeckManual,
                        onCtaPressed: () => _openDeckBuilder(),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async => _reload(),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: AdaptiveContentContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (showDecks) ...[
                                SectionHeaderRow(
                                  title:
                                      '${l10n.quizletDecksSection} (${state.modules.length})',
                                ),
                                const SizedBox(height: 10),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final isTwoCol = constraints.maxWidth >= 680;
                                    final cardWidth = isTwoCol
                                        ? (constraints.maxWidth - 12) / 2
                                        : constraints.maxWidth;
                                    return Wrap(
                                      spacing: 12,
                                      runSpacing: 10,
                                      children: state.modules.map((mod) {
                                        final isOwner = currentUserId != null &&
                                            mod.ownerId == currentUserId;
                                        return SizedBox(
                                          width: cardWidth,
                                          child: _DeckSummaryCard(
                                            module: mod,
                                            isOwner: isOwner,
                                            onTap: () =>
                                                _openModuleDetail(mod.id),
                                            onEdit: isOwner
                                                ? () => _openDeckBuilder(
                                                      moduleId: mod.id,
                                                    )
                                                : null,
                                            onDelete: isOwner
                                                ? () =>
                                                    _confirmDeleteModule(mod)
                                                : null,
                                          ),
                                        );
                                      }).toList(),
                                    );
                                  },
                                ),
                              ],
                              if (showDecks && showFolders)
                                const SizedBox(height: 20),
                              if (showFolders) ...[
                                SectionHeaderRow(
                                  title:
                                      '${l10n.quizletFoldersSection} (${state.folders.length})',
                                ),
                                const SizedBox(height: 10),
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final isTwoCol = constraints.maxWidth >= 680;
                                    final cardWidth = isTwoCol
                                        ? (constraints.maxWidth - 12) / 2
                                        : constraints.maxWidth;
                                    return Wrap(
                                      spacing: 12,
                                      runSpacing: 10,
                                      children: state.folders.map((folder) {
                                        final isOwner = currentUserId != null &&
                                            folder.ownerId == currentUserId;
                                        return SizedBox(
                                          width: cardWidth,
                                          child: _FolderCard(
                                            folder: folder,
                                            isOwner: isOwner,
                                            isPublicTab: _activeTab == 'public',
                                            onTap: () =>
                                                _openFolderDetail(folder),
                                            onEdit: isOwner
                                                ? () => _showFolderDialog(
                                                      existing: folder,
                                                    )
                                                : null,
                                            onDelete: isOwner
                                                ? () =>
                                                    _confirmDeleteFolder(folder)
                                                : null,
                                            onToggleSave: !isOwner &&
                                                    folder.isPublic
                                                ? () => context
                                                    .read<FoldersBloc>()
                                                    .add(
                                                      FolderSaveToggled(
                                                        folderId: folder.id,
                                                        save: !folder.isSaved,
                                                      ),
                                                    )
                                                : null,
                                          ),
                                        );
                                      }).toList(),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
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

class _QuickHubActionButton extends StatelessWidget {
  const _QuickHubActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: filled ? color : color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: filled ? color : color.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: filled ? theme.colorScheme.onSecondary : color,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: filled ? theme.colorScheme.onSecondary : color,
              ),
            ),
          ],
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
    this.onEdit,
    this.onDelete,
  });

  final ModuleSummaryEntity module;
  final bool isOwner;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final masteredPct = module.mastery.masteredPercent.round();

    return Card(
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
                  const TintedIconBadge(
                    icon: Icons.style_rounded,
                    size: 42,
                  ),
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
                          '${l10n.commonTermsCount(module.termsCount)} · ${module.ownerName}',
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
                    const Icon(Icons.chevron_right_rounded),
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
                    ),
                  ),
                ],
              ),
            ],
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
    this.onEdit,
    this.onDelete,
    this.onToggleSave,
  });

  final FolderEntity folder;
  final bool isOwner;
  final bool isPublicTab;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final folderColor = FolderAppearance.resolveColor(context, folder.colorHex);
    final folderIcon = FolderAppearance.resolveIcon(folder.iconName);

    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: TintedIconBadge(
          icon: folderIcon,
          color: folderColor,
          size: 46,
        ),
        title: Text(
          folder.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          '${l10n.commonModulesCount(folder.modulesCount)} · ${l10n.commonTermsCount(folder.termsCount)} · ${folder.ownerName}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isPublicTab && onToggleSave != null)
              IconButton(
                tooltip: folder.isSaved
                    ? l10n.foldersSavedLabel
                    : l10n.foldersSaveAction,
                icon: Icon(
                  folder.isSaved
                      ? Icons.bookmark_added_rounded
                      : Icons.bookmark_add_outlined,
                  color: folder.isSaved
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                onPressed: onToggleSave,
              ),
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
              const Icon(Icons.chevron_right_rounded),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
