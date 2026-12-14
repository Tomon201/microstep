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
import '../../domain/entities/quizlet_entities.dart';
import '../../domain/repositories/quizlet_repository.dart';
import '../widgets/folder_appearance.dart';
import 'module_detail_page.dart';
import 'module_editor_page.dart';
import 'smart_import_page.dart';

/// Folder detail view displaying custom folder appearance, mastery summary,
/// decks inside the folder, and owner edit/delete/add actions.
class FolderDetailPage extends StatefulWidget {
  const FolderDetailPage({
    super.key,
    required this.folderId,
    this.initialDetail,
  });

  final String folderId;
  final FolderDetailEntity? initialDetail;

  @override
  State<FolderDetailPage> createState() => _FolderDetailPageState();
}

class _FolderDetailPageState extends State<FolderDetailPage> {
  FolderDetailEntity? _detail;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _detail = widget.initialDetail;
    _loading = _detail == null;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _detail == null;
      _error = null;
    });
    final res = await sl<QuizletRepository>().getFolderDetail(widget.folderId);
    if (!mounted) return;
    res.fold(
      onFailure: (f) => setState(() {
        _loading = false;
        _error = f.message;
      }),
      onSuccess: (d) => setState(() {
        _loading = false;
        _detail = d;
      }),
    );
  }

  Future<void> _editFolder(FolderDetailEntity detail) async {
    final l10n = AppLocalizations.of(context);
    final titleCtrl = TextEditingController(text: detail.title);
    final descCtrl = TextEditingController(text: detail.description);
    var colorHex = detail.colorHex;
    var iconName = detail.iconName;
    var isPublic = detail.isPublic;
    var saving = false;

    final updated = await showDialogWithControllers<bool>(
      context: context,
      controllers: [titleCtrl, descCtrl],
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.quizletEditFolderTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleCtrl,
                  enabled: !saving,
                  decoration:
                      InputDecoration(labelText: l10n.foldersTitleLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  enabled: !saving,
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
                      onTap: saving
                          ? null
                          : () => setDialogState(() => colorHex = hex),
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
                      onSelected: saving
                          ? null
                          : (_) => setDialogState(() => iconName = name),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.commonPublic),
                  value: isPublic,
                  onChanged: saving
                      ? null
                      : (v) => setDialogState(() => isPublic = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed:
                  saving ? null : () => Navigator.of(dialogCtx).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final title = titleCtrl.text.trim();
                      if (title.isEmpty) return;
                      setDialogState(() => saving = true);
                      final res = await sl<QuizletRepository>().updateFolder(
                        folderId: detail.id,
                        title: title,
                        description: descCtrl.text.trim(),
                        colorHex: colorHex,
                        iconName: iconName,
                        isPublic: isPublic,
                      );
                      if (!dialogCtx.mounted) return;
                      res.fold(
                        onFailure: (f) {
                          setDialogState(() => saving = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(f.message)),
                          );
                        },
                        onSuccess: (_) => Navigator.of(dialogCtx).pop(true),
                      );
                    },
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
    if (updated == true && mounted) {
      await _load();
    }
  }

  Future<void> _deleteFolder(FolderDetailEntity detail) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.commonDelete),
        content: Text(l10n.quizletDeleteFolderConfirm(detail.title)),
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
    if (confirmed != true || !mounted) return;
    final res = await sl<QuizletRepository>().deleteFolder(detail.id);
    if (!mounted) return;
    res.fold(
      onFailure: (f) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(f.message))),
      onSuccess: (_) => Navigator.of(context).pop(true),
    );
  }

  Future<void> _toggleSave(FolderDetailEntity detail) async {
    final nextSaved = !detail.isSaved;
    final res = await sl<QuizletRepository>().toggleSaveFolder(
      folderId: detail.id,
      save: nextSaved,
    );
    if (!mounted) return;
    res.fold(
      onFailure: (f) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(f.message))),
      onSuccess: (_) => _load(),
    );
  }

  Future<void> _openCreateDeck(FolderDetailEntity detail) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ModuleEditorPage(initialFolderId: detail.id),
      ),
    );
    if (created == true && mounted) {
      await _load();
    }
  }

  Future<void> _openSmartImport(FolderDetailEntity detail) async {
    final imported = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SmartImportPage(initialFolderId: detail.id),
      ),
    );
    if (imported == true && mounted) {
      await _load();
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

    final detail = _detail;
    final isOwner =
        detail != null && currentUserId != null && detail.ownerId == currentUserId;

    return Scaffold(
      appBar: AppBar(
        title: Text(detail?.title ?? l10n.navFolders),
        actions: [
          if (detail != null && !isOwner && detail.isPublic)
            TextButton.icon(
              onPressed: () => _toggleSave(detail),
              icon: Icon(
                detail.isSaved
                    ? Icons.bookmark_added_rounded
                    : Icons.bookmark_add_outlined,
              ),
              label: Text(
                detail.isSaved
                    ? l10n.foldersSavedLabel
                    : l10n.foldersSaveAction,
              ),
            ),
          if (detail != null && isOwner) ...[
            IconButton(
              tooltip: l10n.commonEdit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _editFolder(detail),
            ),
            IconButton(
              tooltip: l10n.commonDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _deleteFolder(detail),
            ),
          ],
        ],
      ),
      body: _buildBody(context, l10n, theme, colors, isOwner),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    MicrostepColorsExtension colors,
    bool isOwner,
  ) {
    if (_loading) {
      return const AdaptiveContentContainer(
        maxWidth: 820,
        child: SkeletonListView(itemCount: 4),
      );
    }
    if (_error != null && _detail == null) {
      return ErrorStateView(message: _error!, onRetry: _load);
    }
    final detail = _detail;
    if (detail == null) return const SizedBox.shrink();

    final folderColor = FolderAppearance.resolveColor(context, detail.colorHex);
    final folderIcon = FolderAppearance.resolveIcon(detail.iconName);

    final totalTerms =
        detail.modules.fold<int>(0, (sum, m) => sum + m.termsCount);
    final masteredTerms = detail.modules.fold<int>(
      0,
      (sum, m) => sum + m.mastery.masteredCount,
    );
    final folderProgress =
        totalTerms == 0 ? 0.0 : (masteredTerms / totalTerms).clamp(0.0, 1.0);

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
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
                      TintedIconBadge(
                        icon: folderIcon,
                        color: folderColor,
                        size: 52,
                        iconSize: 26,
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
                  ctaLabel: isOwner ? l10n.quizletCreateDeckManual : null,
                  onCtaPressed: isOwner ? () => _openCreateDeck(detail) : null,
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
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ModuleDetailPage(moduleId: mod.id),
                            ),
                          );
                          if (mounted) await _load();
                        },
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.65),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    MasteryProgressBar(mastery: mod.mastery),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 40,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isMastered
                                      ? colors.success.withValues(alpha: 0.14)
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
              if (isOwner) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openSmartImport(detail),
                        icon: const Icon(Icons.upload_file_outlined),
                        label: Text(l10n.quizletCreateDeckImport),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.warningAmber,
                          foregroundColor: theme.colorScheme.onSecondary,
                        ),
                        onPressed: () => _openCreateDeck(detail),
                        icon: const Icon(Icons.add),
                        label: Text(l10n.quizletCreateDeckManual),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
