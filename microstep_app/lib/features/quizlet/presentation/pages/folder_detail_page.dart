import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/mastery_progress_bar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/quizlet_entities.dart';
import '../../domain/repositories/quizlet_repository.dart';
import '../widgets/folder_appearance.dart';
import '../widgets/quizlet_v11_widgets.dart';
import 'module_detail_page.dart';
import 'module_editor_page.dart';
import 'smart_import_page.dart';

/// Folder Detail v11 («Модули (N) | Термины (M)», clean module cards,
/// full-width tinted `+ Создать модуль` CTA).
class FolderDetailPage extends StatefulWidget {
  const FolderDetailPage({
    super.key,
    required this.folderId,
    this.initialDetail,
    this.heroTag,
  });

  final String folderId;
  final FolderDetailEntity? initialDetail;
  final String? heroTag;

  @override
  State<FolderDetailPage> createState() => _FolderDetailPageState();
}

class _FolderDetailPageState extends State<FolderDetailPage> {
  FolderDetailEntity? _detail;
  bool _loading = true;
  String? _error;
  int _selectedTab = 0; // 0 = Modules, 1 = Terms
  bool _loadingTerms = false;
  List<({ModuleSummaryEntity module, FlashcardTermEntity term})>?
      _aggregatedTerms;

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
      _aggregatedTerms = null;
    });
    final res = await sl<QuizletRepository>().getFolderDetail(widget.folderId);
    if (!mounted) return;
    res.fold(
      onFailure: (f) => setState(() {
        _loading = false;
        _error = f.message;
      }),
      onSuccess: (d) {
        setState(() {
          _loading = false;
          _detail = d;
        });
        if (_selectedTab == 1) {
          _loadAggregatedTerms(d);
        }
      },
    );
  }

  Future<void> _loadAggregatedTerms(FolderDetailEntity detail) async {
    if (_loadingTerms) return;
    setState(() => _loadingTerms = true);
    final repo = sl<QuizletRepository>();
    final collected =
        <({ModuleSummaryEntity module, FlashcardTermEntity term})>[];
    for (final mod in detail.modules) {
      final res = await repo.getModuleDetail(mod.id);
      if (res.isSuccess) {
        for (final t in res.dataOrNull!.terms) {
          collected.add((module: mod, term: t));
        }
      }
    }
    if (!mounted) return;
    setState(() {
      _loadingTerms = false;
      _aggregatedTerms = collected;
    });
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
                      child: AnimatedScale(
                        scale: selected ? 1.12 : 1.0,
                        duration: AppMotion.resolve(ctx, AppMotion.quick),
                        curve: AppMotion.curve,
                        child: AnimatedContainer(
                          duration: AppMotion.resolve(ctx, AppMotion.fast),
                          curve: AppMotion.curve,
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
                          child: AppAnimatedSwitch(
                            duration: AppMotion.quick,
                            scaleBegin: 0.65,
                            child: selected
                                ? const Icon(
                                    Icons.check,
                                    key: ValueKey<bool>(true),
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : const SizedBox.shrink(
                                    key: ValueKey<bool>(false),
                                  ),
                          ),
                        ),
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
              child: AppAnimatedSwitch(
                duration: AppMotion.fast,
                scaleBegin: 0.9,
                child: saving
                    ? SizedBox(
                        key: const ValueKey<bool>(true),
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(ctx).colorScheme.onPrimary,
                        ),
                      )
                    : Text(
                        l10n.commonSave,
                        key: const ValueKey<bool>(false),
                      ),
              ),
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
      AppPageRoute(
        builder: (_) => ModuleEditorPage(initialFolderId: detail.id),
      ),
    );
    if (created == true && mounted) {
      await _load();
    }
  }

  Future<void> _openSmartImport(FolderDetailEntity detail) async {
    final imported = await Navigator.of(context).push<bool>(
      AppPageRoute(
        builder: (_) => SmartImportPage(initialFolderId: detail.id),
      ),
    );
    if (imported == true && mounted) {
      await _load();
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

    final detail = _detail;
    final isOwner =
        detail != null && currentUserId != null && detail.ownerId == currentUserId;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.heroTag != null && detail != null) ...[
              Hero(
                tag: widget.heroTag!,
                child: Icon(
                  FolderAppearance.resolveIcon(detail.iconName),
                  size: 22,
                  color: FolderAppearance.resolveColor(
                    context,
                    detail.colorHex,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                detail?.title ?? l10n.navFolders,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          if (detail != null && !isOwner && detail.isPublic)
            TextButton.icon(
              onPressed: () => _toggleSave(detail),
              icon: AppAnimatedSwitch(
                duration: AppMotion.fast,
                scaleBegin: 0.8,
                child: Icon(
                  detail.isSaved
                      ? Icons.bookmark_added_rounded
                      : Icons.bookmark_add_outlined,
                  key: ValueKey<bool>(detail.isSaved),
                ),
              ),
              label: AppAnimatedSwitch(
                duration: AppMotion.fast,
                child: Text(
                  detail.isSaved
                      ? l10n.foldersSavedLabel
                      : l10n.foldersSaveAction,
                  key: ValueKey<bool>(detail.isSaved),
                ),
              ),
            ),
          if (detail != null && isOwner)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (val) {
                if (val == 'edit') _editFolder(detail);
                if (val == 'delete') _deleteFolder(detail);
                if (val == 'import') _openSmartImport(detail);
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Text(l10n.commonEdit),
                ),
                PopupMenuItem(
                  value: 'import',
                  child: Text(l10n.quizletCreateDeckImport),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Text(l10n.commonDelete),
                ),
              ],
            ),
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
    final Widget body;
    if (_loading) {
      body = const AdaptiveContentContainer(
        key: ValueKey<String>('folder_loading'),
        maxWidth: 820,
        child: SkeletonListView(itemCount: 4),
      );
    } else if (_error != null && _detail == null) {
      body = ErrorStateView(
        key: const ValueKey<String>('folder_error'),
        message: _error!,
        onRetry: _load,
      );
    } else {
      final detail = _detail;
      if (detail == null) {
        body = const SizedBox.shrink(key: ValueKey<String>('folder_empty'));
      } else {
        final totalTerms = detail.modules.fold<int>(
          0,
          (sum, m) => sum + m.termsCount,
        );

        body = RefreshIndicator(
          key: const ValueKey<String>('folder_loaded'),
          onRefresh: _load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: AdaptiveContentContainer(
              maxWidth: 820,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  QuizletPillTabBar<int>(
                    selectedValue: _selectedTab,
                    options: [
                      QuizletPillTabOption(
                        value: 0,
                        label: l10n.folderTabModules(detail.modules.length),
                      ),
                      QuizletPillTabOption(
                        value: 1,
                        label: l10n.folderTabTerms(totalTerms),
                      ),
                    ],
                    onChanged: (tab) {
                      setState(() => _selectedTab = tab);
                      if (tab == 1 && _aggregatedTerms == null) {
                        _loadAggregatedTerms(detail);
                      }
                    },
                  ),
                  if (detail.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      detail.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  AppAnimatedSwitch(
                    duration: AppMotion.standard,
                    alignment: Alignment.topCenter,
                    slideBegin: const Offset(0.03, 0),
                    child: KeyedSubtree(
                      key: ValueKey<int>(_selectedTab),
                      child: _selectedTab == 0
                          ? _buildModulesTab(
                              context,
                              l10n,
                              theme,
                              detail,
                              isOwner,
                            )
                          : _buildTermsTab(
                              context,
                              l10n,
                              theme,
                              colors,
                              detail,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }

    return AppAnimatedSwitch(alignment: Alignment.topCenter, child: body);
  }

  Widget _buildModulesTab(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    FolderDetailEntity detail,
    bool isOwner,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (detail.modules.isEmpty)
          EmptyStateView(
            icon: Icons.style_outlined,
            title: l10n.foldersNoModulesYet,
            ctaLabel: isOwner ? l10n.folderCreateModuleButton : null,
            onCtaPressed: isOwner ? () => _openCreateDeck(detail) : null,
          )
        else ...[
          ...detail.modules.map((mod) {
            final deckHeroTag = 'folder_deck_${mod.id}';
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PressableScale(
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () async {
                      await Navigator.of(context).push(
                        AppPageRoute(
                          builder: (_) => ModuleDetailPage(
                            moduleId: mod.id,
                            heroTag: deckHeroTag,
                          ),
                        ),
                      );
                      if (mounted) await _load();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Hero(
                                tag: deckHeroTag,
                                child: Icon(
                                  Icons.auto_awesome_motion_rounded,
                                  size: 22,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mod.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.commonTermsCount(mod.termsCount),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.55),
                            ),
                          ],
                        ),
                        if (mod.mastery.masteredCount > 0 ||
                            mod.mastery.learningCount > 0) ...[
                          const SizedBox(height: 10),
                          MasteryProgressBar(
                            mastery: mod.mastery,
                            height: 5,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              ),
            );
          }),
          if (isOwner) ...[
            const SizedBox(height: 8),
            QuizletTintedActionButton(
              icon: Icons.add_rounded,
              label: l10n.folderCreateModuleButton,
              onPressed: () => _openCreateDeck(detail),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildTermsTab(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    MicrostepColorsExtension colors,
    FolderDetailEntity detail,
  ) {
    final Widget content;
    if (_loadingTerms) {
      content = const SkeletonListView(
        key: ValueKey<String>('folder_terms_loading'),
        itemCount: 5,
      );
    } else {
      final items = _aggregatedTerms ?? const [];
      if (items.isEmpty) {
        content = EmptyStateView(
          key: const ValueKey<String>('folder_terms_empty'),
          icon: Icons.style_outlined,
          title: l10n.moduleNoTermsYet,
        );
      } else {
        content = Card(
          key: const ValueKey<String>('folder_terms_list'),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                Builder(
                  builder: (context) {
                    final entry = items[i];
                    final t = entry.term;
                    final mod = entry.module;
                    return InkWell(
                      onTap: () async {
                        await Navigator.of(context).push(
                          AppPageRoute(
                            builder: (_) => ModuleDetailPage(moduleId: mod.id),
                          ),
                        );
                        if (mounted) await _load();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 5,
                              height: 38,
                              decoration: BoxDecoration(
                                color: _masteryColor(context, t.masteryStatus),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.term,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    t.definition,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.78),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    mod.title,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (t.isFavorite)
                              Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: colors.warningAmber,
                              ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.45),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        );
      }
    }

    return AppAnimatedSwitch(alignment: Alignment.topCenter, child: content);
  }
}
