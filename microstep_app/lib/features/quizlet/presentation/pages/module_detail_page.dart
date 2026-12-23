import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/image_upload_field.dart';
import '../../../../core/widgets/mastery_progress_bar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../sync_and_media/domain/entities/sync_media_entities.dart';
import '../../domain/entities/quizlet_entities.dart';
import '../bloc/module_detail/module_detail_bloc.dart';
import '../bloc/module_detail/module_detail_event.dart';
import '../bloc/module_detail/module_detail_state.dart';
import '../widgets/quizlet_v11_widgets.dart';
import 'module_editor_page.dart';
import 'quizlet_study_page.dart';
import 'smart_import_page.dart';

/// Module Detail v11 («Academic Vocabulary»):
/// 4 vertical full-width study mode cards at top, mastery bar,
/// favorites/search/status filters, and Term CRUD.
class ModuleDetailPage extends StatelessWidget {
  const ModuleDetailPage({
    super.key,
    required this.moduleId,
    this.heroTag,
  });

  final String moduleId;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ModuleDetailBloc>(
      create: (_) =>
          sl<ModuleDetailBloc>()..add(ModuleDetailRequested(moduleId)),
      child: _ModuleDetailView(moduleId: moduleId, heroTag: heroTag),
    );
  }
}

class _ModuleDetailView extends StatefulWidget {
  const _ModuleDetailView({required this.moduleId, this.heroTag});

  final String moduleId;
  final String? heroTag;

  @override
  State<_ModuleDetailView> createState() => _ModuleDetailViewState();
}

class _ModuleDetailViewState extends State<_ModuleDetailView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showTermDialog(
    BuildContext context, {
    FlashcardTermEntity? existing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final termCtrl = TextEditingController(text: existing?.term ?? '');
    final defCtrl = TextEditingController(text: existing?.definition ?? '');
    var imageUrl = existing?.imageUrl;
    var clearImage = false;

    await showDialogWithControllers<void>(
      context: context,
      controllers: [termCtrl, defCtrl],
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? l10n.moduleAddTerm : l10n.moduleEditTermTitle,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: termCtrl,
                  decoration: InputDecoration(labelText: l10n.lessonTermLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: defCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: l10n.lessonDefinitionLabel,
                  ),
                ),
                const SizedBox(height: 12),
                ImageUploadField(
                  imageUrl: imageUrl,
                  folder: MediaUploadFolder.flashcards,
                  compact: true,
                  label: l10n.moduleTermImageLabel,
                  onChanged: (url) => setDialogState(() {
                    imageUrl = url;
                    clearImage = url == null && existing?.imageUrl != null;
                  }),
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
                final t = termCtrl.text.trim();
                final d = defCtrl.text.trim();
                if (t.isEmpty || d.isEmpty) return;
                final draft = TermDraftInput(
                  term: t,
                  definition: d,
                  imageUrl: imageUrl,
                  clearImage: clearImage,
                );
                if (existing == null) {
                  context.read<ModuleDetailBloc>().add(ModuleTermAdded(draft));
                } else {
                  context.read<ModuleDetailBloc>().add(
                        ModuleTermUpdated(
                          termId: existing.id,
                          draft: draft,
                        ),
                      );
                }
                Navigator.of(dialogCtx).pop();
              },
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteTerm(
    BuildContext context,
    FlashcardTermEntity term,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.commonDelete),
        content: Text(l10n.moduleDeleteTermConfirm(term.term)),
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
    if (confirmed == true && context.mounted) {
      context.read<ModuleDetailBloc>().add(ModuleTermDeleted(term.id));
    }
  }

  Future<void> _confirmDeleteModule(
    BuildContext context,
    ModuleDetailEntity module,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.moduleDeleteDeckAction),
        content: Text(l10n.quizletDeleteDeckConfirm(module.title)),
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
    if (confirmed == true && context.mounted) {
      context.read<ModuleDetailBloc>().add(const ModuleDeleted());
    }
  }

  Color _masteryColor(BuildContext context, TermMasteryStatus status) {
    final colors = context.microstepColors;
    switch (status) {
      case TermMasteryStatus.newTerm:
        return colors.masteryNew;
      case TermMasteryStatus.learning:
        return colors.masteryLearning;
      case TermMasteryStatus.mastered:
        return colors.masteryMastered;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final currentUserId = context.select<AuthBloc, String?>(
      (b) => b.state.user?.id,
    );

    return BlocConsumer<ModuleDetailBloc, ModuleDetailState>(
      listener: (context, state) {
        if (state is ModuleDetailDeleted) {
          Navigator.of(context).pop(true);
        } else if (state is ModuleDetailLoaded && state.actionError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.actionError!)),
          );
        }
      },
      builder: (context, state) {
        final module = switch (state) {
          ModuleDetailLoaded(:final module) => module,
          ModuleDetailEmpty(:final module) => module,
          _ => null,
        };
        final isOwner = module != null &&
            currentUserId != null &&
            module.ownerId == currentUserId;

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.heroTag != null) ...[
                  Hero(
                    tag: widget.heroTag!,
                    child: Icon(
                      Icons.style_rounded,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    module?.title ?? l10n.modeFlashcards,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              if (isOwner)
                IconButton(
                  tooltip: l10n.moduleEditDeckAction,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    final saved = await Navigator.of(context).push<bool>(
                      AppPageRoute(
                        builder: (_) =>
                            ModuleEditorPage(moduleId: widget.moduleId),
                      ),
                    );
                    if (saved == true && context.mounted) {
                      context
                          .read<ModuleDetailBloc>()
                          .add(ModuleDetailRequested(widget.moduleId));
                    }
                  },
                ),
              if (state is ModuleDetailLoaded)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_horiz_rounded),
                  onSelected: (val) async {
                    if (val == 'toggle_side') {
                      context.read<ModuleDetailBloc>().add(
                            ModuleDisplayOrderChanged(
                              showTermFirst: !state.showTermFirst,
                            ),
                          );
                    } else if (val == 'toggle_shuffle') {
                      context.read<ModuleDetailBloc>().add(
                            ModuleDisplayOrderChanged(
                              shuffleTerms: !state.shuffleTerms,
                            ),
                          );
                    } else if (val == 'import') {
                      final imported = await Navigator.of(context).push<bool>(
                        AppPageRoute(
                          builder: (_) =>
                              SmartImportPage(moduleId: widget.moduleId),
                        ),
                      );
                      if (imported == true && context.mounted) {
                        context
                            .read<ModuleDetailBloc>()
                            .add(ModuleDetailRequested(widget.moduleId));
                      }
                    } else if (val == 'add') {
                      _showTermDialog(context);
                    } else if (val == 'delete' && module != null) {
                      _confirmDeleteModule(context, module);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'toggle_side',
                      child: Text(
                        state.showTermFirst
                            ? l10n.moduleShowDefFirst
                            : l10n.moduleShowTermFirst,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'toggle_shuffle',
                      child: Row(
                        children: [
                          Expanded(child: Text(l10n.moduleShuffleTerms)),
                          if (state.shuffleTerms)
                            Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                        ],
                      ),
                    ),
                    if (isOwner) ...[
                      const PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'import',
                        child: Text(l10n.moduleSmartImport),
                      ),
                      PopupMenuItem(
                        value: 'add',
                        child: Text(l10n.moduleAddTerm),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          l10n.moduleDeleteDeckAction,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          ),
          bottomNavigationBar: state is ModuleDetailLoaded
              ? SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border(top: BorderSide(color: colors.cardBorder)),
                    ),
                    child: Center(
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 840),
                        child: Row(
                          children: [
                            if (isOwner) ...[
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    await showModalBottomSheet<void>(
                                      context: context,
                                      showDragHandle: true,
                                      builder: (sheetCtx) => SafeArea(
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            4,
                                            16,
                                            20,
                                          ),
                                          child: Card(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                ListTile(
                                                  leading: Icon(
                                                    Icons.add_circle_outline,
                                                    color: theme
                                                        .colorScheme.primary,
                                                  ),
                                                  title:
                                                      Text(l10n.moduleAddTerm),
                                                  onTap: () {
                                                    Navigator.of(sheetCtx)
                                                        .pop();
                                                    _showTermDialog(context);
                                                  },
                                                ),
                                                const Divider(height: 1),
                                                ListTile(
                                                  leading: Icon(
                                                    Icons.upload_file_rounded,
                                                    color: theme
                                                        .colorScheme.primary,
                                                  ),
                                                  title: Text(
                                                    l10n.moduleSmartImport,
                                                  ),
                                                  onTap: () async {
                                                    Navigator.of(sheetCtx)
                                                        .pop();
                                                    final imported =
                                                        await Navigator.of(
                                                      context,
                                                    ).push<bool>(
                                                      AppPageRoute(
                                                        builder: (_) =>
                                                            SmartImportPage(
                                                          moduleId:
                                                              widget.moduleId,
                                                        ),
                                                      ),
                                                    );
                                                    if (imported == true &&
                                                        context.mounted) {
                                                      context
                                                          .read<
                                                              ModuleDetailBloc>()
                                                          .add(
                                                            ModuleDetailRequested(
                                                              widget.moduleId,
                                                            ),
                                                          );
                                                    }
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.playlist_add_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    l10n.moduleWordsImportAction,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () async {
                                  final finished =
                                      await Navigator.of(context).push<bool>(
                                    AppPageRoute(
                                      builder: (_) => QuizletStudyPage(
                                        moduleId: state.module.id,
                                        mode: QuizletStudyMode.flashcards,
                                        onlyFavorites: state.onlyFavorites,
                                        showTermFirst: state.showTermFirst,
                                        shuffle: state.shuffleTerms,
                                      ),
                                    ),
                                  );
                                  if (finished == true && context.mounted) {
                                    context.read<ModuleDetailBloc>().add(
                                          ModuleDetailRequested(
                                            widget.moduleId,
                                          ),
                                        );
                                  }
                                },
                                icon: const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 20,
                                ),
                                label: Text(
                                  l10n.moduleStudyAction,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : null,
          body: _buildBody(context, state, l10n, theme, colors, isOwner),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ModuleDetailState state,
    AppLocalizations l10n,
    ThemeData theme,
    MicrostepColorsExtension colors,
    bool isOwner,
  ) {
    final Widget body;
    if (state is ModuleDetailLoading) {
      body = const AdaptiveContentContainer(
        key: ValueKey<String>('mod_loading'),
        maxWidth: 840,
        child: SkeletonListView(itemCount: 4),
      );
    } else if (state is ModuleDetailError) {
      body = ErrorStateView(
        key: const ValueKey<String>('mod_error'),
        message: state.message,
        onRetry: () => context
            .read<ModuleDetailBloc>()
            .add(ModuleDetailRequested(widget.moduleId)),
      );
    } else if (state is ModuleDetailEmpty) {
      body = SingleChildScrollView(
        key: ValueKey<String>('mod_empty_${state.isFavoritesFilterActive}'),
        child: AdaptiveContentContainer(
          maxWidth: 840,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                state.module.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (state.isFavoritesFilterActive)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => context
                        .read<ModuleDetailBloc>()
                        .add(const ModuleOnlyFavoritesToggled(false)),
                    child: Text(l10n.studyAllTerms),
                  ),
                ),
              EmptyStateView(
                icon: Icons.style_outlined,
                title: state.isFavoritesFilterActive
                    ? l10n.favoritesEmptyTitle
                    : l10n.moduleNoTermsYet,
                ctaLabel: state.isFavoritesFilterActive || !isOwner
                    ? null
                    : l10n.moduleSmartImport,
                onCtaPressed: state.isFavoritesFilterActive || !isOwner
                    ? null
                    : () async {
                        final imported = await Navigator.of(context).push<bool>(
                          AppPageRoute(
                            builder: (_) =>
                                SmartImportPage(moduleId: widget.moduleId),
                          ),
                        );
                        if (imported == true && context.mounted) {
                          context
                              .read<ModuleDetailBloc>()
                              .add(ModuleDetailRequested(widget.moduleId));
                        }
                      },
              ),
            ],
          ),
        ),
      );
    } else if (state is! ModuleDetailLoaded) {
      body = const SizedBox.shrink(key: ValueKey<String>('mod_idle'));
    } else {
      final module = state.module;

      Future<void> launchStudy(QuizletStudyMode mode) async {
        final finished = await Navigator.of(context).push<bool>(
          AppPageRoute(
            builder: (_) => QuizletStudyPage(
              moduleId: module.id,
              mode: mode,
              onlyFavorites: state.onlyFavorites,
              showTermFirst: state.showTermFirst,
              shuffle: state.shuffleTerms,
            ),
          ),
        );
        if (finished == true && context.mounted) {
          context
              .read<ModuleDetailBloc>()
              .add(ModuleDetailRequested(widget.moduleId));
        }
      }

      body = RefreshIndicator(
        key: const ValueKey<String>('mod_loaded'),
        onRefresh: () async => context
            .read<ModuleDetailBloc>()
            .add(ModuleDetailRequested(widget.moduleId)),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: AdaptiveContentContainer(
            maxWidth: 840,
            child: StaggeredColumn(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Mastery & Metadata Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${module.isPublic ? l10n.commonPublic : l10n.commonPrivate} · ${l10n.commonTermsCount(module.termsCount)}${module.isFromOfflineCache ? ' · ${l10n.moduleOfflineCachedBadge}' : ''}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (module.description.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            module.description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        MasteryProgressBar(
                          mastery: module.mastery,
                          showLegend: true,
                          height: 8,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // 2×2 Study Modes Grid
                Row(
                  children: [
                    Expanded(
                      child: _StudyModeGridCard(
                        icon: Icons.style_rounded,
                        title: l10n.modeFlashcards,
                        onTap: () => launchStudy(QuizletStudyMode.flashcards),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StudyModeGridCard(
                        icon: Icons.school_outlined,
                        title: l10n.modeLearn,
                        onTap: () => launchStudy(QuizletStudyMode.learn),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _StudyModeGridCard(
                        icon: Icons.link_rounded,
                        title: l10n.modeMatch,
                        onTap: () => launchStudy(QuizletStudyMode.match),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StudyModeGridCard(
                        icon: Icons.fact_check_outlined,
                        title: l10n.modeTest,
                        onTap: () => launchStudy(QuizletStudyMode.test),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Filter & Display Controls
                QuizletPillTabBar<bool>(
                  selectedValue: state.onlyFavorites,
                  options: [
                    QuizletPillTabOption(
                      value: false,
                      label: l10n.moduleAllWordsCount(module.termsCount),
                    ),
                    QuizletPillTabOption(
                      value: true,
                      label: l10n.moduleFavoritesCount(module.favoritesCount),
                    ),
                  ],
                  onChanged: (v) => context
                      .read<ModuleDetailBloc>()
                      .add(ModuleOnlyFavoritesToggled(v)),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: Text(
                        state.showTermFirst
                            ? l10n.moduleShowTermFirst
                            : l10n.moduleShowDefFirst,
                      ),
                      selected: state.showTermFirst,
                      onSelected: (v) => context.read<ModuleDetailBloc>().add(
                            ModuleDisplayOrderChanged(showTermFirst: v),
                          ),
                    ),
                    FilterChip(
                      label: Text(l10n.moduleShuffleTerms),
                      selected: state.shuffleTerms,
                      onSelected: (v) => context.read<ModuleDetailBloc>().add(
                            ModuleDisplayOrderChanged(shuffleTerms: v),
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => context
                      .read<ModuleDetailBloc>()
                      .add(ModuleTermsSearchChanged(v)),
                  decoration: InputDecoration(
                    hintText: l10n.moduleSearchTermsHint,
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
                                context
                                    .read<ModuleDetailBloc>()
                                    .add(const ModuleTermsSearchChanged(''));
                              },
                            )
                          : const SizedBox.shrink(key: ValueKey<bool>(false)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _MasteryFilterPill(
                        label: l10n.moduleFilterAllMastery,
                        selected: state.masteryFilter == null,
                        onTap: () => context
                            .read<ModuleDetailBloc>()
                            .add(const ModuleMasteryFilterChanged(null)),
                      ),
                      const SizedBox(width: 8),
                      _MasteryFilterPill(
                        label: l10n.masteryNew,
                        selected:
                            state.masteryFilter == TermMasteryStatus.newTerm,
                        onTap: () => context.read<ModuleDetailBloc>().add(
                              const ModuleMasteryFilterChanged(
                                TermMasteryStatus.newTerm,
                              ),
                            ),
                      ),
                      const SizedBox(width: 8),
                      _MasteryFilterPill(
                        label: l10n.masteryLearning,
                        selected:
                            state.masteryFilter == TermMasteryStatus.learning,
                        onTap: () => context.read<ModuleDetailBloc>().add(
                              const ModuleMasteryFilterChanged(
                                TermMasteryStatus.learning,
                              ),
                            ),
                      ),
                      const SizedBox(width: 8),
                      _MasteryFilterPill(
                        label: l10n.masteryMastered,
                        selected:
                            state.masteryFilter == TermMasteryStatus.mastered,
                        onTap: () => context.read<ModuleDetailBloc>().add(
                              const ModuleMasteryFilterChanged(
                                TermMasteryStatus.mastered,
                              ),
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                AnimatedSize(
                  duration: AppMotion.resolve(context, AppMotion.standard),
                  curve: AppMotion.curve,
                  alignment: Alignment.topCenter,
                  child: AppAnimatedSwitch(
                    alignment: Alignment.topCenter,
                    child: Column(
                      key: ValueKey<String>(
                        '${state.onlyFavorites}_${state.masteryFilter?.name ?? 'all'}_${state.showTermFirst}_${state.shuffleTerms}_${state.searchQuery.trim()}',
                      ),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionHeaderRow(
                          title:
                              '${l10n.moduleTermsSection} (${state.displayedTerms.length})',
                          actionLabel: isOwner ? l10n.moduleAddTerm : null,
                          onActionTap:
                              isOwner ? () => _showTermDialog(context) : null,
                        ),
                        const SizedBox(height: 10),
                        ...state.displayedTerms.map((term) {
                          return Padding(
                            key: ValueKey<String>(term.id),
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    AnimatedContainer(
                                      duration: AppMotion.resolve(
                                        context,
                                        AppMotion.standard,
                                      ),
                                      curve: AppMotion.curve,
                                      width: 6,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: _masteryColor(
                                          context,
                                          term.masteryStatus,
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    if (term.imageUrl != null &&
                                        term.imageUrl!.trim().isNotEmpty) ...[
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          term.imageUrl!,
                                          width: 44,
                                          height: 44,
                                          fit: BoxFit.cover,
                                          errorBuilder: (ctx, err, stack) =>
                                              const SizedBox.shrink(),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                    ],
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            term.term,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            term.definition,
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                              color: theme.colorScheme.onSurface
                                                  .withValues(alpha: 0.78),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: AppAnimatedSwitch(
                                        duration: AppMotion.quick,
                                        scaleBegin: 0.78,
                                        child: Icon(
                                          term.isFavorite
                                              ? Icons.star_rounded
                                              : Icons.star_border_rounded,
                                          key: ValueKey<bool>(term.isFavorite),
                                          color: term.isFavorite
                                              ? colors.warningAmber
                                              : null,
                                        ),
                                      ),
                                      onPressed: () => context
                                          .read<ModuleDetailBloc>()
                                          .add(
                                            ModuleTermFavoriteToggled(term.id),
                                          ),
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (choice) {
                                        switch (choice) {
                                          case 'new':
                                            context
                                                .read<ModuleDetailBloc>()
                                                .add(
                                                  ModuleTermMasteryChanged(
                                                    termId: term.id,
                                                    status: TermMasteryStatus
                                                        .newTerm,
                                                  ),
                                                );
                                          case 'learning':
                                            context
                                                .read<ModuleDetailBloc>()
                                                .add(
                                                  ModuleTermMasteryChanged(
                                                    termId: term.id,
                                                    status: TermMasteryStatus
                                                        .learning,
                                                  ),
                                                );
                                          case 'mastered':
                                            context
                                                .read<ModuleDetailBloc>()
                                                .add(
                                                  ModuleTermMasteryChanged(
                                                    termId: term.id,
                                                    status: TermMasteryStatus
                                                        .mastered,
                                                  ),
                                                );
                                          case 'edit':
                                            _showTermDialog(
                                              context,
                                              existing: term,
                                            );
                                          case 'delete':
                                            _confirmDeleteTerm(context, term);
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        PopupMenuItem(
                                          value: 'new',
                                          child: Text(l10n.masteryNew),
                                        ),
                                        PopupMenuItem(
                                          value: 'learning',
                                          child: Text(l10n.masteryLearning),
                                        ),
                                        PopupMenuItem(
                                          value: 'mastered',
                                          child: Text(l10n.masteryMastered),
                                        ),
                                        if (isOwner) ...[
                                          const PopupMenuDivider(),
                                          PopupMenuItem(
                                            value: 'edit',
                                            child: Text(l10n.commonEdit),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Text(l10n.commonDelete),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AppAnimatedSwitch(alignment: Alignment.topCenter, child: body);
  }
}

class _MasteryFilterPill extends StatelessWidget {
  const _MasteryFilterPill({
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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

class _StudyModeGridCard extends StatelessWidget {
  const _StudyModeGridCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PressableScale(
      pressedScale: 0.96,
      enableHaptics: true,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 21,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
