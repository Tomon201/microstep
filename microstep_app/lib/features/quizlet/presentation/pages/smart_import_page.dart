import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/media/device_media_picker.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/quizlet_entities.dart';
import '../bloc/smart_import/smart_import_bloc.dart';
import '../bloc/smart_import/smart_import_event.dart';
import '../bloc/smart_import/smart_import_state.dart';

/// Smart Import v11: supports importing cards into an existing [moduleId] OR
/// creating a brand-new deck directly from pasted text or `.txt`/`.csv` file.
class SmartImportPage extends StatelessWidget {
  const SmartImportPage({
    super.key,
    this.moduleId,
    this.initialFolderId,
    this.returnTermsOnly = false,
  });

  final String? moduleId;
  final String? initialFolderId;
  final bool returnTermsOnly;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SmartImportBloc>(
      create: (_) => sl<SmartImportBloc>(),
      child: _SmartImportView(
        moduleId: moduleId,
        initialFolderId: initialFolderId,
        returnTermsOnly: returnTermsOnly,
      ),
    );
  }
}

class _SmartImportView extends StatefulWidget {
  const _SmartImportView({
    this.moduleId,
    this.initialFolderId,
    this.returnTermsOnly = false,
  });

  final String? moduleId;
  final String? initialFolderId;
  final bool returnTermsOnly;

  @override
  State<_SmartImportView> createState() => _SmartImportViewState();
}

class _SmartImportViewState extends State<_SmartImportView> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _rawTextCtrl = TextEditingController();
  final _termDelimCtrl =
      TextEditingController(text: AppConfig.defaultTermDelimiter);
  final _cardDelimCtrl = TextEditingController(text: r'\n');
  bool _isPublic = false;

  bool get _isCreateDeckMode => widget.moduleId == null;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _rawTextCtrl.dispose();
    _termDelimCtrl.dispose();
    _cardDelimCtrl.dispose();
    super.dispose();
  }

  String _resolvedCardDelimiter() {
    final raw = _cardDelimCtrl.text;
    if (raw == r'\n' || raw.isEmpty) return '\n';
    return raw;
  }

  Future<void> _pickFile() async {
    final picked = await sl<DeviceMediaPicker>().pickTextDocument(
      allowedExtensions: const ['txt', 'csv'],
    );
    if (picked == null || !mounted) return;
    context.read<SmartImportBloc>().add(
          SmartImportFileSelected(
            fileBytes: picked.bytes,
            fileName: picked.fileName,
          ),
        );
  }

  void _applyDelimiterPreset(String delim, String displayValue) {
    _termDelimCtrl.text = displayValue;
    context
        .read<SmartImportBloc>()
        .add(SmartImportInputChanged(termDelimiter: delim));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.smartImportTitle)),
      body: BlocConsumer<SmartImportBloc, SmartImportState>(
        listener: (context, state) {
          if (state.status == SmartImportStatus.committed) {
            Navigator.of(context).pop(true);
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
        },
        builder: (context, state) {
          final isCommitting = state.status == SmartImportStatus.committing;
          final isPreviewingFile =
              state.status == SmartImportStatus.previewingFile;
          final busy = isCommitting || isPreviewingFile;

          return SingleChildScrollView(
            child: AdaptiveContentContainer(
              maxWidth: 760,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isCreateDeckMode && !widget.returnTermsOnly) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.smartImportDeckSettingsTitle,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            AnimatedContainer(
                              duration:
                                  AppMotion.resolve(context, AppMotion.fast),
                              curve: AppMotion.curve,
                              padding: (state.canCommit &&
                                      _titleCtrl.text.trim().isEmpty)
                                  ? const EdgeInsets.all(2)
                                  : EdgeInsets.zero,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: (state.canCommit &&
                                          _titleCtrl.text.trim().isEmpty)
                                      ? theme.colorScheme.primary
                                      : Colors.transparent,
                                  width: 1.4,
                                ),
                              ),
                              child: TextField(
                                controller: _titleCtrl,
                                enabled: !busy,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: l10n.moduleTitleLabel,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _descCtrl,
                              enabled: !busy,
                              decoration: InputDecoration(
                                labelText: l10n.moduleDescriptionLabel,
                              ),
                            ),
                            const SizedBox(height: 6),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.commonPublic),
                              value: _isPublic,
                              onChanged: busy
                                  ? null
                                  : (v) => setState(() => _isPublic = v),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Row(
                    children: [
                      AnimatedOpacity(
                        opacity: busy ? 0.55 : 1.0,
                        duration: AppMotion.resolve(context, AppMotion.fast),
                        curve: AppMotion.curve,
                        child: OutlinedButton.icon(
                          onPressed: busy ? null : _pickFile,
                          icon: const Icon(Icons.attach_file_rounded, size: 18),
                          label: Text(l10n.smartImportPickFile),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppAnimatedSwitch(
                          duration: AppMotion.fast,
                          alignment: AlignmentDirectional.centerStart,
                          child: state.hasSelectedFile
                              ? InputChip(
                                  key: ValueKey<String>(
                                    state.selectedFileName ?? 'file',
                                  ),
                                  label: Text(
                                    l10n.smartImportSelectedFile(
                                      state.selectedFileName!,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  onDeleted: busy
                                      ? null
                                      : () => context
                                          .read<SmartImportBloc>()
                                          .add(const SmartImportFileCleared()),
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey<String>('no_file'),
                                ),
                        ),
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: AppMotion.resolve(context, AppMotion.fast),
                    curve: AppMotion.curve,
                    alignment: Alignment.topCenter,
                    child: AnimatedOpacity(
                      opacity: isPreviewingFile ? 1.0 : 0.0,
                      duration: AppMotion.resolve(context, AppMotion.fast),
                      curve: AppMotion.curve,
                      child: isPreviewingFile
                          ? const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: LinearProgressIndicator(),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _rawTextCtrl,
                    enabled: !busy,
                    maxLines: 8,
                    onChanged: (v) => context.read<SmartImportBloc>().add(
                          SmartImportInputChanged(rawText: v),
                        ),
                    decoration: InputDecoration(
                      labelText: l10n.smartImportPasteLabel,
                      hintText: l10n.smartImportPasteHint,
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.smartImportPresetsLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ChoiceChip(
                        label: const Text('[niko]'),
                        selected: state.termDelimiter == '[niko]',
                        onSelected: busy
                            ? null
                            : (_) => _applyDelimiterPreset('[niko]', '[niko]'),
                      ),
                      ChoiceChip(
                        label: const Text('—'),
                        selected: state.termDelimiter == '—',
                        onSelected: busy
                            ? null
                            : (_) => _applyDelimiterPreset('—', '—'),
                      ),
                      ChoiceChip(
                        label: const Text('|'),
                        selected: state.termDelimiter == '|',
                        onSelected: busy
                            ? null
                            : (_) => _applyDelimiterPreset('|', '|'),
                      ),
                      ChoiceChip(
                        label: Text(l10n.smartImportPresetTab),
                        selected: state.termDelimiter == '\t' ||
                            state.termDelimiter == r'\t',
                        onSelected: busy
                            ? null
                            : (_) => _applyDelimiterPreset('\t', r'\t'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _termDelimCtrl,
                          enabled: !busy,
                          onChanged: (v) => context.read<SmartImportBloc>().add(
                                SmartImportInputChanged(
                                  termDelimiter: v == r'\t' ? '\t' : v,
                                ),
                              ),
                          decoration: InputDecoration(
                            labelText: l10n.smartImportTermDelimiter,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _cardDelimCtrl,
                          enabled: !busy,
                          onChanged: (_) => context.read<SmartImportBloc>().add(
                                SmartImportInputChanged(
                                  cardDelimiter: _resolvedCardDelimiter(),
                                ),
                              ),
                          decoration: InputDecoration(
                            labelText: l10n.smartImportCardDelimiter,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: Text(l10n.smartImportCleanupSwitch),
                          subtitle: Text(l10n.smartImportCleanupHint),
                          value: state.smartCleanup,
                          onChanged: busy
                              ? null
                              : (v) => context.read<SmartImportBloc>().add(
                                    SmartImportInputChanged(smartCleanup: v),
                                  ),
                        ),
                        if (!_isCreateDeckMode && !widget.returnTermsOnly) ...[
                          const Divider(height: 1),
                          SwitchListTile(
                            title: Text(l10n.smartImportReplaceSwitch),
                            value: state.replaceExisting,
                            onChanged: busy
                                ? null
                                : (v) => context.read<SmartImportBloc>().add(
                                      SmartImportInputChanged(
                                        replaceExisting: v,
                                      ),
                                    ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.layers_outlined,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppAnimatedSwitch(
                              duration: AppMotion.quick,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                l10n.smartImportPreviewCount(
                                  state.preview.parsedCount,
                                ),
                                key: ValueKey<int>(state.preview.parsedCount),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          AppAnimatedIntCounter(
                            value: state.preview.parsedCount,
                            duration: AppMotion.count,
                            builder: (context, animatedCount) => Text(
                              '$animatedCount',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: AppMotion.resolve(context, AppMotion.fast),
                    curve: AppMotion.curve,
                    alignment: Alignment.topCenter,
                    child: AppAnimatedSwitch(
                      duration: AppMotion.fast,
                      alignment: AlignmentDirectional.centerStart,
                      child: state.preview.skippedLines.isNotEmpty
                          ? Padding(
                              key: ValueKey<int>(
                                state.preview.skippedLines.length,
                              ),
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                l10n.smartImportSkippedCount(
                                  state.preview.skippedLines.length,
                                ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(key: ValueKey<int>(0)),
                    ),
                  ),
                  AnimatedSize(
                    duration: AppMotion.resolve(context, AppMotion.standard),
                    curve: AppMotion.curve,
                    alignment: Alignment.topCenter,
                    child: AppAnimatedSwitch(
                      alignment: Alignment.topCenter,
                      child: state.preview.cards.isNotEmpty
                          ? Padding(
                              key: ValueKey<String>(
                                'preview_${state.preview.parsedCount}_${state.preview.cards.firstOrNull?.term ?? ''}',
                              ),
                              padding: const EdgeInsets.only(top: 12),
                              child: Card(
                                child: Column(
                                  children: [
                                    for (var i = 0;
                                        i < state.preview.cards.take(20).length;
                                        i++) ...[
                                      if (i > 0) const Divider(height: 1),
                                      ListTile(
                                        title: Text(
                                          state.preview.cards[i].term,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        subtitle: Text(
                                          state.preview.cards[i].definition,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(
                              key: ValueKey<String>('preview_empty'),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Builder(
                    builder: (context) {
                      final canPressCommit = state.canCommit &&
                          (widget.returnTermsOnly ||
                              !_isCreateDeckMode ||
                              _titleCtrl.text.trim().isNotEmpty);
                      return AnimatedOpacity(
                        opacity: (canPressCommit || isCommitting) ? 1.0 : 0.55,
                        duration: AppMotion.resolve(context, AppMotion.fast),
                        curve: AppMotion.curve,
                        child: AnimatedContainer(
                          duration: AppMotion.resolve(context, AppMotion.fast),
                          curve: AppMotion.curve,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: canPressCommit
                                  ? theme.colorScheme.primary
                                      .withValues(alpha: 0.4)
                                  : Colors.transparent,
                            ),
                          ),
                          child: FilledButton(
                          onPressed: state.canCommit &&
                                  (widget.returnTermsOnly ||
                                      !_isCreateDeckMode ||
                                      _titleCtrl.text.trim().isNotEmpty)
                              ? () {
                                  if (widget.returnTermsOnly) {
                                    final drafts = state.preview.cards
                                        .map(
                                          (c) => TermDraftInput(
                                            term: c.term,
                                            definition: c.definition,
                                          ),
                                        )
                                        .toList();
                                    Navigator.of(context).pop(drafts);
                                    return;
                                  }
                                  if (_isCreateDeckMode) {
                                    context.read<SmartImportBloc>().add(
                                          SmartImportCreateModuleSubmitted(
                                            title: _titleCtrl.text.trim(),
                                            description: _descCtrl.text.trim(),
                                            folderId: widget.initialFolderId,
                                            isPublic: _isPublic,
                                          ),
                                        );
                                  } else {
                                    context.read<SmartImportBloc>().add(
                                          SmartImportCommitted(
                                            widget.moduleId!,
                                          ),
                                        );
                                  }
                                }
                              : null,
                          child: AppAnimatedSwitch(
                            duration: AppMotion.fast,
                            scaleBegin: 0.92,
                            child: isCommitting
                                ? const SizedBox(
                                    key: ValueKey<String>('committing'),
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    (!widget.returnTermsOnly &&
                                            _isCreateDeckMode)
                                        ? l10n.smartImportCreateModuleButton(
                                            state.preview.parsedCount,
                                          )
                                        : l10n.smartImportCommitButton(
                                            state.preview.parsedCount,
                                          ),
                                    key: ValueKey<String>(
                                      'commit_${state.preview.parsedCount}',
                                    ),
                                  ),
                          ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
