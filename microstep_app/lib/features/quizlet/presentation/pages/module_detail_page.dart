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
import '../../domain/entities/quizlet_entities.dart';
import '../bloc/module_detail/module_detail_bloc.dart';
import '../bloc/module_detail/module_detail_event.dart';
import '../bloc/module_detail/module_detail_state.dart';
import 'quizlet_study_page.dart';
import 'smart_import_page.dart';

/// Module Detail styled after Photos 4 & 8: 3-color mastery bar, vertical study
/// mode cards («Карточки», «Заучивание», «Подбор»), favorites toggle, and terms list.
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

class _ModuleDetailView extends StatelessWidget {
  const _ModuleDetailView({required this.moduleId});

  final String moduleId;

  Future<void> _showAddTermDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final termCtrl = TextEditingController();
    final defCtrl = TextEditingController();

    await showDialogWithControllers<void>(
      context: context,
      controllers: [termCtrl, defCtrl],
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.moduleAddTerm),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: termCtrl,
              decoration: InputDecoration(labelText: l10n.lessonTermLabel),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: defCtrl,
              decoration:
                  InputDecoration(labelText: l10n.lessonDefinitionLabel),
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
              final t = termCtrl.text.trim();
              final d = defCtrl.text.trim();
              if (t.isEmpty || d.isEmpty) return;
              context.read<ModuleDetailBloc>().add(
                    ModuleTermAdded(TermDraftInput(term: t, definition: d)),
                  );
              Navigator.of(dialogCtx).pop();
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.modeFlashcards),
        actions: [
          IconButton(
            tooltip: l10n.moduleSmartImport,
            icon: const Icon(Icons.upload_file_outlined),
            onPressed: () async {
              final imported = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => SmartImportPage(moduleId: moduleId),
                ),
              );
              if (imported == true && context.mounted) {
                context
                    .read<ModuleDetailBloc>()
                    .add(ModuleDetailRequested(moduleId));
              }
            },
          ),
          IconButton(
            tooltip: l10n.moduleAddTerm,
            icon: const Icon(Icons.add),
            onPressed: () => _showAddTermDialog(context),
          ),
        ],
      ),
      body: BlocBuilder<ModuleDetailBloc, ModuleDetailState>(
        builder: (context, state) {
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
                  .add(ModuleDetailRequested(moduleId)),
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
                      ctaLabel: state.isFavoritesFilterActive
                          ? null
                          : l10n.moduleSmartImport,
                      onCtaPressed: state.isFavoritesFilterActive
                          ? null
                          : () async {
                              final imported =
                                  await Navigator.of(context).push<bool>(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      SmartImportPage(moduleId: moduleId),
                                ),
                              );
                              if (imported == true && context.mounted) {
                                context
                                    .read<ModuleDetailBloc>()
                                    .add(ModuleDetailRequested(moduleId));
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
                  .add(ModuleDetailRequested(moduleId));
            }
          }

          return SingleChildScrollView(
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
                  // Study Modes vertical cards (Photos 4 & 8)
                  _StudyModeCard(
                    icon: Icons.style_rounded,
                    title: l10n.modeFlashcards,
                    subtitle: l10n.moduleTapToFlip,
                    highlighted: true,
                    onTap: () => launchStudy(QuizletStudyMode.flashcards),
                  ),
                  const SizedBox(height: 10),
                  _StudyModeCard(
                    icon: Icons.school_rounded,
                    title: l10n.modeLearn,
                    subtitle: l10n.commonCheck,
                    onTap: () => launchStudy(QuizletStudyMode.learn),
                  ),
                  const SizedBox(height: 10),
                  _StudyModeCard(
                    icon: Icons.grid_view_rounded,
                    title: l10n.modeMatch,
                    subtitle: l10n.moduleMatchInstruction,
                    onTap: () => launchStudy(QuizletStudyMode.match),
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
                  const SizedBox(height: 20),
                  SectionHeaderRow(
                    title:
                        '${l10n.moduleTermsSection} (${state.displayedTerms.length})',
                    actionLabel: l10n.moduleAddTerm,
                    onActionTap: () => _showAddTermDialog(context),
                  ),
                  const SizedBox(height: 10),
                  ...state.displayedTerms.map((term) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          leading: Container(
                            width: 8,
                            height: 36,
                            decoration: BoxDecoration(
                              color: _masteryColor(context, term.masteryStatus),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          title: Text(
                            term.term,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(term.definition),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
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
                              PopupMenuButton<TermMasteryStatus>(
                                onSelected: (status) => context
                                    .read<ModuleDetailBloc>()
                                    .add(
                                      ModuleTermMasteryChanged(
                                        termId: term.id,
                                        status: status,
                                      ),
                                    ),
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: TermMasteryStatus.newTerm,
                                    child: Text(l10n.masteryNew),
                                  ),
                                  PopupMenuItem(
                                    value: TermMasteryStatus.learning,
                                    child: Text(l10n.masteryLearning),
                                  ),
                                  PopupMenuItem(
                                    value: TermMasteryStatus.mastered,
                                    child: Text(l10n.masteryMastered),
                                  ),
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
          );
        },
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
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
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
