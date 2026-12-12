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
import 'module_detail_page.dart';

/// Folders tab styled after Photos 1, 4, 8 & 9.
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

  Future<void> _showCreateFolderDialog() async {
    final l10n = AppLocalizations.of(context);
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var isPublic = true;

    await showDialogWithControllers<void>(
      context: context,
      controllers: [titleCtrl, descCtrl],
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.foldersCreateFolder),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(labelText: l10n.foldersTitleLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration:
                    InputDecoration(labelText: l10n.foldersDescriptionLabel),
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
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;
                context.read<FoldersBloc>().add(
                      FolderCreated(
                        title: title,
                        description: descCtrl.text.trim(),
                        isPublic: isPublic,
                      ),
                    );
                Navigator.of(dialogCtx).pop();
              },
              child: Text(l10n.commonCreate),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateModuleDialog({String? folderId}) async {
    final l10n = AppLocalizations.of(context);
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var isPublic = true;

    await showDialogWithControllers<void>(
      context: context,
      controllers: [titleCtrl, descCtrl],
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.foldersCreateModule),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(labelText: l10n.moduleTitleLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration:
                    InputDecoration(labelText: l10n.moduleDescriptionLabel),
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
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;
                context.read<FoldersBloc>().add(
                      StandaloneModuleCreated(
                        title: title,
                        description: descCtrl.text.trim(),
                        folderId: folderId,
                        isPublic: isPublic,
                      ),
                    );
                Navigator.of(dialogCtx).pop();
              },
              child: Text(l10n.commonCreate),
            ),
          ],
        ),
      ),
    );
  }

  /// Opens Folder Detail styled after Photo 1 & 4 (progress bar, module cards
  /// with 3-color mastery bar + play/check button, and bottom add module CTA).
  void _openFolderDetailPage(FolderDetailEntity detail) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final bloc = context.read<FoldersBloc>();

    final totalTerms =
        detail.modules.fold<int>(0, (sum, m) => sum + m.termsCount);
    final masteredTerms = detail.modules.fold<int>(
      0,
      (sum, m) => sum + m.mastery.masteredCount,
    );
    final folderProgress =
        totalTerms == 0 ? 0.0 : (masteredTerms / totalTerms).clamp(0.0, 1.0);

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (pageCtx) => Scaffold(
          appBar: AppBar(
            title: Text(detail.title),
            actions: [
              if (_activeTab == 'public')
                TextButton(
                  onPressed: () {
                    bloc.add(
                      FolderSaveToggled(
                        folderId: detail.id,
                        save: !detail.isSaved,
                      ),
                    );
                    Navigator.of(pageCtx).pop();
                  },
                  child: Text(
                    detail.isSaved
                        ? l10n.foldersSavedLabel
                        : l10n.foldersSaveAction,
                  ),
                ),
            ],
          ),
          body: SingleChildScrollView(
            child: AdaptiveContentContainer(
              maxWidth: 820,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const TintedIconBadge(
                            icon: Icons.menu_book_rounded,
                            size: 50,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  detail.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (detail.description.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    detail.description,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        l10n.foldersModulesSection,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${(folderProgress * 100).round()}%',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: folderProgress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${l10n.commonModulesCount(detail.modules.length)} · ${l10n.commonTermsCount(totalTerms)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (detail.modules.isEmpty)
                    EmptyStateView(
                      icon: Icons.style_outlined,
                      title: l10n.foldersNoModulesYet,
                      ctaLabel: l10n.foldersCreateModule,
                      onCtaPressed: () {
                        Navigator.of(pageCtx).pop();
                        _showCreateModuleDialog(folderId: detail.id);
                      },
                    )
                  else
                    ...List.generate(detail.modules.length, (i) {
                      final mod = detail.modules[i];
                      final isMastered = mod.mastery.masteredPercent >= 99.9;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => Navigator.of(pageCtx).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ModuleDetailPage(moduleId: mod.id),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  const TintedIconBadge(
                                    icon: Icons.style_outlined,
                                    size: 46,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${i + 1}. ${mod.title}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          l10n.commonTermsCount(mod.termsCount),
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: 0.65),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        MasteryProgressBar(
                                          mastery: mod.mastery,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    width: 40,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: isMastered
                                          ? colors.success
                                              .withValues(alpha: 0.14)
                                          : theme.colorScheme.primary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      isMastered
                                          ? Icons.check_rounded
                                          : Icons.play_arrow_rounded,
                                      color: isMastered
                                          ? colors.success
                                          : theme.colorScheme.onPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.warningAmber,
                      foregroundColor: theme.colorScheme.onSecondary,
                    ),
                    onPressed: () {
                      Navigator.of(pageCtx).pop();
                      _showCreateModuleDialog(folderId: detail.id);
                    },
                    icon: const Icon(Icons.add),
                    label: Text(l10n.foldersCreateModule),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navFolders),
        actions: [
          IconButton(
            tooltip: l10n.mistakesWorkoutTitle,
            icon: const Icon(Icons.healing_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MistakesWorkoutPage()),
            ),
          ),
          IconButton(
            tooltip: l10n.foldersCreateModule,
            icon: const Icon(Icons.note_add_outlined),
            onPressed: () => _showCreateModuleDialog(),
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
            return curr.openedFolderDetail != prev.openedFolderDetail ||
                curr.lastCreatedModule != prev.lastCreatedModule;
          }
          return curr is FoldersLoaded &&
              (curr.openedFolderDetail != null ||
                  curr.lastCreatedModule != null);
        },
        listener: (context, state) {
          if (state is FoldersLoaded) {
            if (state.lastCreatedModule != null) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ModuleDetailPage(moduleId: state.lastCreatedModule!.id),
                ),
              );
            } else if (state.openedFolderDetail != null) {
              _openFolderDetailPage(state.openedFolderDetail!);
            }
          }
        },
        builder: (context, state) {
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
                        hintText: l10n.foldersSearchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.arrow_forward_rounded),
                          onPressed: _reload,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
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
                        icon: Icons.folder_open_outlined,
                        title: l10n.foldersEmptyTitle,
                        ctaLabel: l10n.foldersEmptyCta,
                        onCtaPressed: _showCreateFolderDialog,
                      );
                    }
                    if (state is! FoldersLoaded) return const SizedBox.shrink();

                    return RefreshIndicator(
                      onRefresh: () async => _reload(),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: AdaptiveContentContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ...state.folders.map(
                                (folder) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Card(
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      leading: TintedIconBadge(
                                        icon: Icons.folder_rounded,
                                        color: theme.colorScheme.primary,
                                        size: 46,
                                      ),
                                      title: Text(
                                        folder.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${l10n.commonModulesCount(folder.modulesCount)} · ${folder.ownerName}',
                                      ),
                                      trailing:
                                          const Icon(Icons.chevron_right_rounded),
                                      onTap: () => context
                                          .read<FoldersBloc>()
                                          .add(FolderDetailRequested(folder.id)),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: _showCreateFolderDialog,
                                icon: const Icon(Icons.add),
                                label: Text(l10n.foldersCreateFolder),
                              ),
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
