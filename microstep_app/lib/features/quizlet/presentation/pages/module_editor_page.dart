import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/image_upload_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../sync_and_media/domain/entities/sync_media_entities.dart';
import '../../domain/entities/quizlet_entities.dart';
import '../bloc/module_editor/module_editor_bloc.dart';
import '../bloc/module_editor/module_editor_event.dart';
import '../bloc/module_editor/module_editor_state.dart';
import '../widgets/quizlet_v11_widgets.dart';
import 'smart_import_page.dart';

/// Deck Builder & Editor v11 (create new or edit existing flashcard deck).
/// Pops with `true` after a successful save.
class ModuleEditorPage extends StatelessWidget {
  const ModuleEditorPage({
    super.key,
    this.moduleId,
    this.initialFolderId,
  });

  final String? moduleId;
  final String? initialFolderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ModuleEditorBloc>(
      create: (_) => sl<ModuleEditorBloc>()
        ..add(
          ModuleEditorStarted(
            moduleId: moduleId,
            initialFolderId: initialFolderId,
          ),
        ),
      child: _ModuleEditorView(moduleId: moduleId),
    );
  }
}

class _ModuleEditorView extends StatefulWidget {
  const _ModuleEditorView({this.moduleId});

  final String? moduleId;

  @override
  State<_ModuleEditorView> createState() => _ModuleEditorViewState();
}

class _ModuleEditorViewState extends State<_ModuleEditorView> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final Set<String> _expandedImages = {};
  bool _hydrated = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _hydrate(ModuleEditorState state) {
    if (_hydrated) return;
    _titleCtrl.text = state.title;
    _descCtrl.text = state.description;
    for (final c in state.cards) {
      if (c.imageUrl != null && c.imageUrl!.trim().isNotEmpty) {
        _expandedImages.add(c.localKey);
      }
    }
    _hydrated = true;
  }

  Future<bool> _confirmDiscard(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.builderDiscardTitle),
        content: Text(l10n.builderDiscardMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.builderKeepEditing),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.builderDiscardConfirm),
          ),
        ],
      ),
    );
    return res ?? false;
  }

  Future<void> _openSmartImport(BuildContext context) async {
    final bloc = context.read<ModuleEditorBloc>();
    final imported = await Navigator.of(context).push<List<TermDraftInput>>(
      AppPageRoute(
        builder: (_) => const SmartImportPage(returnTermsOnly: true),
      ),
    );
    if (imported != null && imported.isNotEmpty && mounted) {
      bloc.add(ModuleEditorCardsImported(imported));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final state = context.read<ModuleEditorBloc>().state;
        if (state.status == ModuleEditorStatus.saving) return;
        final shouldPop = await _confirmDiscard(context);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop(false);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.moduleId == null
                ? l10n.deckBuilderCreateTitle
                : l10n.deckBuilderEditTitle,
          ),
        ),
        body: BlocConsumer<ModuleEditorBloc, ModuleEditorState>(
          listener: (context, state) {
            if (state.status == ModuleEditorStatus.editing) {
              _hydrate(state);
            }
            if (state.status == ModuleEditorStatus.saved) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.deckBuilderSavedSuccess)),
              );
              Navigator.of(context).pop(true);
              return;
            }
            if (state.validationError != null) {
              final msg = switch (state.validationError!) {
                ModuleEditorValidationError.titleRequired =>
                  l10n.deckBuilderErrTitleRequired,
                ModuleEditorValidationError.atLeastOneCard =>
                  l10n.deckBuilderErrAtLeastOneCard,
              };
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(msg)),
              );
            } else if (state.errorMessage != null &&
                state.status != ModuleEditorStatus.error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            }
          },
          builder: (context, state) {
            if (state.status == ModuleEditorStatus.loading) {
              return const AdaptiveContentContainer(
                maxWidth: 820,
                child: SkeletonListView(itemCount: 4),
              );
            }
            if (state.status == ModuleEditorStatus.error &&
                state.cards.isEmpty) {
              return ErrorStateView(
                message: state.errorMessage ?? l10n.errorServerColdStart,
                onRetry: () => context.read<ModuleEditorBloc>().add(
                      ModuleEditorStarted(moduleId: widget.moduleId),
                    ),
              );
            }

            final isSaving = state.status == ModuleEditorStatus.saving;
            final bloc = context.read<ModuleEditorBloc>();

            return SingleChildScrollView(
              child: AdaptiveContentContainer(
                maxWidth: 820,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _titleCtrl,
                      enabled: !isSaving,
                      onChanged: (v) => bloc.add(
                        ModuleEditorMetadataChanged(title: v),
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.moduleTitleLabel,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _descCtrl,
                      enabled: !isSaving,
                      maxLines: 2,
                      onChanged: (v) => bloc.add(
                        ModuleEditorMetadataChanged(description: v),
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.moduleDescriptionLabel,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Theme(
                      data: theme.copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        initiallyExpanded:
                            state.folderId != null || state.isPublic,
                        title: Text(
                          l10n.smartImportDeckSettingsTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.8),
                          ),
                        ),
                        children: [
                          if (state.availableFolders.isNotEmpty) ...[
                            DropdownButtonFormField<String?>(
                              initialValue: state.availableFolders
                                      .any((f) => f.id == state.folderId)
                                  ? state.folderId
                                  : null,
                              decoration: InputDecoration(
                                labelText: l10n.deckBuilderFolderLabel,
                                prefixIcon: const Icon(Icons.folder_outlined),
                              ),
                              items: [
                                DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text(l10n.deckBuilderNoFolder),
                                ),
                                ...state.availableFolders.map(
                                  (f) => DropdownMenuItem<String?>(
                                    value: f.id,
                                    child: Text(f.title),
                                  ),
                                ),
                              ],
                              onChanged: isSaving
                                  ? null
                                  : (val) => bloc.add(
                                        ModuleEditorMetadataChanged(
                                          folderId: val,
                                          clearFolderId: val == null,
                                        ),
                                      ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              l10n.commonPublic,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              l10n.deckBuilderVisibilityHint,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.65),
                              ),
                            ),
                            value: state.isPublic,
                            onChanged: isSaving
                                ? null
                                : (v) => bloc.add(
                                      ModuleEditorMetadataChanged(isPublic: v),
                                    ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.deckBuilderCardsSection(state.cards.length),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed:
                              isSaving ? null : () => _openSmartImport(context),
                          icon: const Icon(
                            Icons.file_upload_outlined,
                            size: 18,
                          ),
                          label: Text(l10n.moduleSmartImport),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(state.cards.length, (idx) {
                      final card = state.cards[idx];
                      final showImageField =
                          _expandedImages.contains(card.localKey) ||
                              (card.imageUrl != null &&
                                  card.imageUrl!.isNotEmpty);

                      return Padding(
                        key: ValueKey(card.localKey),
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      l10n.deckBuilderCardNumber(idx + 1),
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.62),
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    PopupMenuButton<String>(
                                      enabled: !isSaving,
                                      icon: Icon(
                                        Icons.more_horiz_rounded,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.65),
                                      ),
                                      onSelected: (action) {
                                        if (action == 'image') {
                                          setState(() {
                                            if (_expandedImages
                                                .contains(card.localKey)) {
                                              _expandedImages
                                                  .remove(card.localKey);
                                            } else {
                                              _expandedImages
                                                  .add(card.localKey);
                                            }
                                          });
                                        } else if (action == 'swap') {
                                          bloc.add(
                                            ModuleEditorCardSwapped(idx),
                                          );
                                        } else if (action == 'delete') {
                                          bloc.add(
                                            ModuleEditorCardRemoved(idx),
                                          );
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        PopupMenuItem(
                                          value: 'image',
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.image_outlined,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 10),
                                              Text(l10n.moduleTermImageLabel),
                                            ],
                                          ),
                                        ),
                                        PopupMenuItem(
                                          value: 'swap',
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.swap_horiz_rounded,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 10),
                                              Text(l10n.deckBuilderSwapSides),
                                            ],
                                          ),
                                        ),
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete_outline_rounded,
                                                size: 18,
                                                color: theme.colorScheme.error,
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                l10n.commonDelete,
                                                style: TextStyle(
                                                  color:
                                                      theme.colorScheme.error,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              const SizedBox(height: 10),
                              _SyncedTextField(
                                initialValue: card.term,
                                enabled: !isSaving,
                                labelText: l10n.lessonTermLabel,
                                onChanged: (v) => bloc.add(
                                  ModuleEditorCardUpdated(
                                    index: idx,
                                    term: v,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              _SyncedTextField(
                                initialValue: card.definition,
                                enabled: !isSaving,
                                labelText: l10n.lessonDefinitionLabel,
                                maxLines: 2,
                                onChanged: (v) => bloc.add(
                                  ModuleEditorCardUpdated(
                                    index: idx,
                                    definition: v,
                                  ),
                                ),
                              ),
                              AnimatedSize(
                                duration: AppMotion.resolve(
                                  context,
                                  AppMotion.standard,
                                ),
                                curve: AppMotion.curve,
                                alignment: Alignment.topCenter,
                                child: showImageField
                                    ? Padding(
                                        padding: const EdgeInsets.only(top: 10),
                                        child: ImageUploadField(
                                          imageUrl: card.imageUrl,
                                          folder: MediaUploadFolder.flashcards,
                                          compact: true,
                                          label: l10n.moduleTermImageLabel,
                                          onChanged: (url) => bloc.add(
                                            ModuleEditorCardUpdated(
                                              index: idx,
                                              imageUrl: url,
                                              clearImage: url == null,
                                            ),
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                    }),
                    QuizletTintedActionButton(
                      icon: Icons.add_rounded,
                      label: l10n.deckBuilderAddCard,
                      onPressed: isSaving
                          ? null
                          : () => bloc.add(const ModuleEditorCardAdded()),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: isSaving
                          ? null
                          : () => bloc.add(const ModuleEditorSubmitted()),
                      icon: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(
                        state.isEditingExisting
                            ? l10n.deckBuilderSaveUpdate
                            : l10n.deckBuilderSaveCreate,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SyncedTextField extends StatefulWidget {
  const _SyncedTextField({
    required this.initialValue,
    required this.enabled,
    required this.labelText,
    required this.onChanged,
    this.maxLines = 1,
  });

  final String initialValue;
  final bool enabled;
  final String labelText;
  final ValueChanged<String> onChanged;
  final int maxLines;

  @override
  State<_SyncedTextField> createState() => _SyncedTextFieldState();
}

class _SyncedTextFieldState extends State<_SyncedTextField> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant _SyncedTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != _ctrl.text &&
        oldWidget.initialValue != widget.initialValue) {
      _ctrl.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _ctrl,
      enabled: widget.enabled,
      maxLines: widget.maxLines,
      onChanged: widget.onChanged,
      decoration: InputDecoration(labelText: widget.labelText),
    );
  }
}
