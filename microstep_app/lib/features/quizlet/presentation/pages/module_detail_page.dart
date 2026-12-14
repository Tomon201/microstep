import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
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
import 'module_editor_page.dart';
import 'quizlet_study_page.dart';
import 'smart_import_page.dart';

/// Module Detail v11: 3-color mastery bar, 4 study mode cards
/// (Flashcards, Learn, Match, Test), search & mastery filters, and Term CRUD.
class ModuleDetailPage extends StatelessWidget {
  const ModuleDetailPage({super.key, required this.moduleId});

  final String moduleId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ModuleDetailBloc>(
      create: (_) =>
          sl<ModuleDetailBloc>()..add(ModuleDetailRequested(moduleId)),
      child: _ModuleDetailView(moduleId: moduleId),
    );
  }
}

class _ModuleDetailView extends StatefulWidget {
  const _ModuleDetailView({required this.moduleId});

  final String moduleId;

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
            title: Text(module?.title ?? l10n.modeFlashcards),
            actions: [
              if (isOwner) ...[
                IconButton(
                  tooltip: l10n.moduleEditDeckAction,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    final saved = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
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
                IconButton(
                  tooltip: l10n.moduleSmartImport,
                  icon: const Icon(Icons.upload_file_outlined),
                  onPressed: () async {
                    final imported = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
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
                IconButton(
                  tooltip: l10n.moduleAddTerm,
                  icon: const Icon(Icons.add),
                  onPressed: () => _showTermDialog(context),
                ),
                PopupMenuButton<String>(
                  onSelected: (val) {
                    if (val == 'delete') {
                      _confirmDeleteModule(context, module);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(l10n.moduleDeleteDeckAction),
                    ),
                  ],
                ),
              ],
            ],
          ),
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
    if (state is ModuleDetailLoading) {
      return const AdaptiveContentContainer(
        maxWidth: 840,
        child: SkeletonListView(itemCount: 4),
      );
    }
    if (state is ModuleDetailError) {
      return ErrorStateView(
        message: state.message,
        onRetry: () => context
            .read<ModuleDetailBloc>()
            .add(ModuleDetailRequested(widget.moduleId)),
      );
    }
    if (state is ModuleDetailEmpty) {
      return SingleChildScrollView(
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
                          MaterialPageRoute(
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
    }
    if (state is! ModuleDetailLoaded) return const SizedBox.shrink();

    final module = state.module;

    Future<void> launchStudy(QuizletStudyMode mode) async {
      final finished = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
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

    return RefreshIndicator(
      onRefresh: () async => context
          .read<ModuleDetailBloc>()
          .add(ModuleDetailRequested(widget.moduleId)),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: AdaptiveContentContainer(
          maxWidth: 840,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header & 3-Color Mastery Bar
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _BadgePill(
                            icon: module.isPublic
                                ? Icons.public_rounded
                                : Icons.lock_outline_rounded,
                            label: module.isPublic
                                ? l10n.commonPublic
                                : l10n.commonPrivate,
                          ),
                          _BadgePill(
                            icon: Icons.style_outlined,
                            label: l10n.commonTermsCount(module.termsCount),
                          ),
                          if (module.isFromOfflineCache)
                            _BadgePill(
                              icon: Icons.cloud_off_rounded,
                              label: l10n.moduleOfflineCachedBadge,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        module.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (module.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          module.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      MasteryProgressBar(
                        mastery: module.mastery,
                        showLegend: true,
                        height: 10,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // 4 Study Modes Grid (Flashcards, Learn, Match, Test)
              LayoutBuilder(
                builder: (context, constraints) {
                  final twoCols = constraints.maxWidth >= 520;
                  final itemWidth = twoCols
                      ? (constraints.maxWidth - 10) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      SizedBox(
                        width: itemWidth,
                        child: _StudyModeCard(
                          icon: Icons.style_rounded,
                          title: l10n.modeFlashcards,
                          subtitle: l10n.moduleModeFlashcardsSubtitle,
                          highlighted: true,
                          onTap: () => launchStudy(QuizletStudyMode.flashcards),
                        ),
                      ),
                      SizedBox(
                        width: itemWidth,
                        child: _StudyModeCard(
                          icon: Icons.school_rounded,
                          title: l10n.modeLearn,
                          subtitle: l10n.moduleModeLearnSubtitle,
                          onTap: () => launchStudy(QuizletStudyMode.learn),
                        ),
                      ),
                      SizedBox(
                        width: itemWidth,
                        child: _StudyModeCard(
                          icon: Icons.grid_view_rounded,
                          title: l10n.modeMatch,
                          subtitle: l10n.moduleModeMatchSubtitle,
                          onTap: () => launchStudy(QuizletStudyMode.match),
                        ),
                      ),
                      SizedBox(
                        width: itemWidth,
                        child: _StudyModeCard(
                          icon: Icons.quiz_rounded,
                          title: l10n.modeTest,
                          subtitle: l10n.moduleModeTestSubtitle,
                          onTap: () => launchStudy(QuizletStudyMode.test),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              // Filter & Display Controls
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(l10n.studyAllTerms),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(
                      '${l10n.studyOnlyFavorites} (${module.favoritesCount})',
                    ),
                  ),
                ],
                selected: {state.onlyFavorites},
                onSelectionChanged: (sel) => context
                    .read<ModuleDetailBloc>()
                    .add(ModuleOnlyFavoritesToggled(sel.first)),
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
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchCtrl.clear();
                            context
                                .read<ModuleDetailBloc>()
                                .add(const ModuleTermsSearchChanged(''));
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.moduleFilterAllMastery),
                      selected: state.masteryFilter == null,
                      onSelected: (_) => context
                          .read<ModuleDetailBloc>()
                          .add(const ModuleMasteryFilterChanged(null)),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.masteryNew),
                      selected: state.masteryFilter == TermMasteryStatus.newTerm,
                      onSelected: (_) => context.read<ModuleDetailBloc>().add(
                            const ModuleMasteryFilterChanged(
                              TermMasteryStatus.newTerm,
                            ),
                          ),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.masteryLearning),
                      selected:
                          state.masteryFilter == TermMasteryStatus.learning,
                      onSelected: (_) => context.read<ModuleDetailBloc>().add(
                            const ModuleMasteryFilterChanged(
                              TermMasteryStatus.learning,
                            ),
                          ),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l10n.masteryMastered),
                      selected:
                          state.masteryFilter == TermMasteryStatus.mastered,
                      onSelected: (_) => context.read<ModuleDetailBloc>().add(
                            const ModuleMasteryFilterChanged(
                              TermMasteryStatus.mastered,
                            ),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SectionHeaderRow(
                title:
                    '${l10n.moduleTermsSection} (${state.displayedTerms.length})',
                actionLabel: isOwner ? l10n.moduleAddTerm : null,
                onActionTap: isOwner ? () => _showTermDialog(context) : null,
              ),
              const SizedBox(height: 10),
              ...state.displayedTerms.map((term) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _masteryColor(context, term.masteryStatus),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.78),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              term.isFavorite
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: term.isFavorite
                                  ? colors.warningAmber
                                  : null,
                            ),
                            onPressed: () => context
                                .read<ModuleDetailBloc>()
                                .add(ModuleTermFavoriteToggled(term.id)),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (choice) {
                              switch (choice) {
                                case 'new':
                                  context.read<ModuleDetailBloc>().add(
                                        ModuleTermMasteryChanged(
                                          termId: term.id,
                                          status: TermMasteryStatus.newTerm,
                                        ),
                                      );
                                case 'learning':
                                  context.read<ModuleDetailBloc>().add(
                                        ModuleTermMasteryChanged(
                                          termId: term.id,
                                          status: TermMasteryStatus.learning,
                                        ),
                                      );
                                case 'mastered':
                                  context.read<ModuleDetailBloc>().add(
                                        ModuleTermMasteryChanged(
                                          termId: term.id,
                                          status: TermMasteryStatus.mastered,
                                        ),
                                      );
                                case 'edit':
                                  _showTermDialog(context, existing: term);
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
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudyModeCard extends StatelessWidget {
  const _StudyModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: highlighted ? theme.colorScheme.primary : colors.cardBorder,
            width: highlighted ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            TintedIconBadge(icon: icon, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
