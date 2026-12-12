import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/smart_import/smart_import_bloc.dart';
import '../bloc/smart_import/smart_import_event.dart';
import '../bloc/smart_import/smart_import_state.dart';

/// Smart Import styled after Photo 6 (left): clean paste card, delimiter config
/// row, replace toggle card, parsed count badge card, live preview, full-width CTA.
class SmartImportPage extends StatelessWidget {
  const SmartImportPage({super.key, required this.moduleId});

  final String moduleId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SmartImportBloc>(
      create: (_) => sl<SmartImportBloc>(),
      child: _SmartImportView(moduleId: moduleId),
    );
  }
}

class _SmartImportView extends StatefulWidget {
  const _SmartImportView({required this.moduleId});

  final String moduleId;

  @override
  State<_SmartImportView> createState() => _SmartImportViewState();
}

class _SmartImportViewState extends State<_SmartImportView> {
  final _rawTextCtrl = TextEditingController();
  final _termDelimCtrl =
      TextEditingController(text: AppConfig.defaultTermDelimiter);
  final _cardDelimCtrl = TextEditingController(text: r'\n');

  @override
  void dispose() {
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

          return SingleChildScrollView(
            child: AdaptiveContentContainer(
              maxWidth: 760,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _rawTextCtrl,
                    enabled: !isCommitting,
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
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _termDelimCtrl,
                          enabled: !isCommitting,
                          onChanged: (v) => context.read<SmartImportBloc>().add(
                                SmartImportInputChanged(termDelimiter: v),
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
                          enabled: !isCommitting,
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
                    child: SwitchListTile(
                      title: Text(l10n.smartImportReplaceSwitch),
                      value: state.replaceExisting,
                      onChanged: isCommitting
                          ? null
                          : (v) => context.read<SmartImportBloc>().add(
                                SmartImportInputChanged(replaceExisting: v),
                              ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Parsed summary card (Photo 6 bottom)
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
                            child: Text(
                              l10n.smartImportPreviewCount(
                                state.preview.parsedCount,
                              ),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${state.preview.parsedCount}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (state.preview.skippedLines.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.smartImportSkippedCount(
                        state.preview.skippedLines.length,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  ...state.preview.cards.take(20).map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: ListTile(
                              title: Text(
                                c.term,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(c.definition),
                            ),
                          ),
                        ),
                      ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: state.canCommit
                        ? () => context
                            .read<SmartImportBloc>()
                            .add(SmartImportCommitted(widget.moduleId))
                        : null,
                    child: Text(
                      l10n.smartImportCommitButton(state.preview.parsedCount),
                    ),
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
