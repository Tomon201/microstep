import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/course_categories.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/image_upload_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../sync_and_media/domain/entities/sync_media_entities.dart';
import '../../domain/entities/course_entities.dart';
import '../../domain/entities/lesson_entities.dart';
import '../bloc/course_editor/course_editor_bloc.dart';
import '../bloc/course_editor/course_editor_event.dart';
import '../bloc/course_editor/course_editor_state.dart';
import 'lesson_editor_page.dart';

/// Course constructor (create or edit): header summary, tabs
/// «Structure / Settings / Preview», module + lesson management and
/// «Save draft» / «Publish» actions. Pops with `true` after a successful save.
class CourseBuilderPage extends StatelessWidget {
  const CourseBuilderPage({super.key, this.courseId});

  /// When set, the existing course is loaded and edited.
  final String? courseId;

  @override
  Widget build(BuildContext context) {
    final fallbackModuleTitle =
        AppLocalizations.of(context).builderDefaultModuleTitle;
    return BlocProvider<CourseEditorBloc>(
      create: (_) => sl<CourseEditorBloc>()
        ..add(
          CourseEditorStarted(
            courseId: courseId,
            fallbackModuleTitle: fallbackModuleTitle,
          ),
        ),
      child: const _CourseBuilderView(),
    );
  }
}

class _CourseBuilderView extends StatefulWidget {
  const _CourseBuilderView();

  @override
  State<_CourseBuilderView> createState() => _CourseBuilderViewState();
}

class _CourseBuilderViewState extends State<_CourseBuilderView>
    with SingleTickerProviderStateMixin {
  static const int _structureTab = 0;
  static const int _settingsTab = 1;

  late final TabController _tabs;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  final _priceCtrl = TextEditingController(text: '0');
  final Set<int> _collapsed = {};
  bool _hydrated = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _tagsCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  CourseEditorBloc get _bloc => context.read<CourseEditorBloc>();

  void _hydrate(CourseEditorState s) {
    _titleCtrl.text = s.title;
    _descCtrl.text = s.description;
    _tagsCtrl.text = s.tags.join(', ');
    _priceCtrl.text = s.priceCoins.toString();
  }

  void _onStateChanged(BuildContext context, CourseEditorState state) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (!_hydrated &&
        state.original != null &&
        state.status == CourseEditorStatus.editing) {
      _hydrate(state);
      _hydrated = true;
    }

    if (state.status == CourseEditorStatus.saved) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            state.savedAsDraft
                ? l10n.builderDraftSaved
                : (state.isEditingExisting && !state.isDraft
                    ? l10n.builderChangesSaved
                    : l10n.builderPublished),
          ),
        ),
      );
      Navigator.of(context).pop(true);
      return;
    }

    switch (state.error) {
      case CourseEditorError.titleTooShort:
        _tabs.animateTo(_settingsTab);
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.builderErrTitleTooShort)),
        );
      case CourseEditorError.noLessons:
        _tabs.animateTo(_structureTab);
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.builderErrNoLessons)),
        );
      case CourseEditorError.save:
        messenger.showSnackBar(
          SnackBar(content: Text(state.errorMessage ?? l10n.builderErrSave)),
        );
      case CourseEditorError.load:
      case CourseEditorError.none:
        break;
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    String? cancelLabel,
  }) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancelLabel ?? l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<String?> _askModuleTitle({String? initial, required String title}) {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: initial ?? '');
    return showDialogWithControllers<String>(
      context: context,
      controllers: [ctrl],
      builder: (dialogCtx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 200,
          decoration: InputDecoration(labelText: l10n.builderModuleNameLabel),
          onSubmitted: (v) {
            if (v.trim().isNotEmpty) Navigator.of(dialogCtx).pop(v.trim());
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              final v = ctrl.text.trim();
              if (v.isNotEmpty) Navigator.of(dialogCtx).pop(v);
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }

  Future<void> _addModule() async {
    final l10n = AppLocalizations.of(context);
    final count = _bloc.state.modules.length;
    final title = await _askModuleTitle(
      title: l10n.builderAddModule,
      initial: l10n.builderNewModuleDefault(count + 1),
    );
    if (title != null && mounted) _bloc.add(CourseEditorModuleAdded(title));
  }

  Future<void> _renameModule(int index) async {
    final l10n = AppLocalizations.of(context);
    final title = await _askModuleTitle(
      title: l10n.builderModuleRename,
      initial: _bloc.state.modules[index].title,
    );
    if (title != null && mounted) {
      _bloc.add(CourseEditorModuleRenamed(index: index, title: title));
    }
  }

  Future<void> _deleteModule(int index) async {
    final l10n = AppLocalizations.of(context);
    final module = _bloc.state.modules[index];
    if (module.lessons.isNotEmpty) {
      final ok = await _confirm(
        title: l10n.commonDelete,
        message: l10n.builderDeleteModuleConfirm(module.title),
        confirmLabel: l10n.commonDelete,
      );
      if (!ok || !mounted) return;
    }
    _collapsed.clear();
    _bloc.add(CourseEditorModuleRemoved(index));
  }

  Future<void> _openLessonEditor({
    required int moduleIndex,
    int? lessonIndex,
  }) async {
    final module = _bloc.state.modules[moduleIndex];
    final result = await Navigator.of(context).push<LessonDraftInput>(
      AppPageRoute(
        builder: (_) => LessonEditorPage(
          initialLesson:
              lessonIndex == null ? null : module.lessons[lessonIndex],
        ),
      ),
    );
    if (result == null || !mounted) return;
    if (lessonIndex == null) {
      _bloc.add(CourseEditorLessonAdded(moduleIndex: moduleIndex, lesson: result));
    } else {
      _bloc.add(
        CourseEditorLessonUpdated(
          moduleIndex: moduleIndex,
          lessonIndex: lessonIndex,
          lesson: result,
        ),
      );
    }
  }

  Future<void> _deleteLesson(int moduleIndex, int lessonIndex) async {
    final l10n = AppLocalizations.of(context);
    final lesson = _bloc.state.modules[moduleIndex].lessons[lessonIndex];
    final ok = await _confirm(
      title: l10n.commonDelete,
      message: l10n.builderDeleteLessonConfirm(lesson.title),
      confirmLabel: l10n.commonDelete,
    );
    if (ok && mounted) {
      _bloc.add(
        CourseEditorLessonRemoved(
          moduleIndex: moduleIndex,
          lessonIndex: lessonIndex,
        ),
      );
    }
  }

  Future<void> _moveLesson(int moduleIndex, int lessonIndex) async {
    final l10n = AppLocalizations.of(context);
    final modules = _bloc.state.modules;
    final target = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.builderLessonMoveTo,
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            for (var i = 0; i < modules.length; i++)
              if (i != moduleIndex)
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text('${i + 1}. ${modules[i].title}'),
                  onTap: () => Navigator.of(ctx).pop(i),
                ),
          ],
        ),
      ),
    );
    if (target != null && mounted) {
      _bloc.add(
        CourseEditorLessonMovedToModule(
          fromModuleIndex: moduleIndex,
          lessonIndex: lessonIndex,
          toModuleIndex: target,
        ),
      );
    }
  }

  void _syncMetadata() {
    final tags = _tagsCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    _bloc.add(
      CourseEditorMetadataUpdated(
        title: _titleCtrl.text,
        description: _descCtrl.text,
        tags: tags,
        priceCoins: (int.tryParse(_priceCtrl.text.trim()) ?? 0).clamp(0, 10000),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<CourseEditorBloc, CourseEditorState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.error != curr.error ||
          prev.original != curr.original,
      listener: (context, state) {
        _onStateChanged(context, state);
      },
      builder: (context, state) {
        return PopScope(
          canPop: !state.isDirty || state.status == CourseEditorStatus.saved,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final leave = await _confirm(
              title: l10n.builderDiscardTitle,
              message: l10n.builderDiscardMessage,
              confirmLabel: l10n.builderDiscardConfirm,
              cancelLabel: l10n.builderKeepEditing,
            );
            if (leave && context.mounted) Navigator.of(context).pop();
          },
          child: Scaffold(
            appBar: AppBar(title: Text(l10n.builderTitle)),
            body: _buildBody(context, state),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, CourseEditorState state) {
    final l10n = AppLocalizations.of(context);

    if (state.status == CourseEditorStatus.loading) {
      return const SkeletonListView(itemCount: 5);
    }
    if (state.status == CourseEditorStatus.loadError) {
      return ErrorStateView(
        message: state.errorMessage ?? l10n.builderErrSave,
        onRetry: () => _bloc.add(
          CourseEditorStarted(
            courseId: state.courseId,
            fallbackModuleTitle: l10n.builderDefaultModuleTitle,
          ),
        ),
      );
    }

    return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: Column(
            children: [
              _CourseHeader(
                state: state,
                onEdit: () => _tabs.animateTo(_settingsTab),
              ),
              TabBar(
                controller: _tabs,
                tabs: [
                  Tab(text: l10n.builderTabStructure),
                  Tab(text: l10n.builderTabSettings),
                  Tab(text: l10n.builderTabPreview),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    _buildStructureTab(context, state),
                    _buildSettingsTab(context, state),
                    _PreviewTab(state: state),
                  ],
                ),
              ),
              _buildActionBar(context, state),
            ],
          ),
        ),
    );
  }

  Widget _buildActionBar(BuildContext context, CourseEditorState state) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final saving = state.isSaving;
    final publishLabel = state.isEditingExisting && !state.isDraft
        ? l10n.builderSaveChanges
        : l10n.builderPublish;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: colors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: saving
                      ? null
                      : () => _bloc.add(
                            const CourseEditorSubmitted(asDraft: true),
                          ),
                  child: Text(l10n.builderSaveDraft),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: saving
                      ? null
                      : () => _bloc.add(
                            const CourseEditorSubmitted(asDraft: false),
                          ),
                  icon: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(publishLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------- structure

  Widget _buildStructureTab(BuildContext context, CourseEditorState state) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (state.modules.isEmpty) {
      return EmptyStateView(
        icon: Icons.folder_open_rounded,
        title: l10n.builderEmptyTitle,
        subtitle: l10n.builderEmptySubtitle,
        ctaLabel: l10n.builderAddModule,
        onCtaPressed: _addModule,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.builderModulesTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${l10n.commonModulesCount(state.modules.length)} · '
              '${l10n.commonLessonsCount(state.lessonsCount)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var m = 0; m < state.modules.length; m++)
          _ModuleCard(
            index: m,
            module: state.modules[m],
            moduleCount: state.modules.length,
            expanded: !_collapsed.contains(m),
            onToggle: () => setState(() {
              if (!_collapsed.remove(m)) _collapsed.add(m);
            }),
            onRename: () => _renameModule(m),
            onDelete: () => _deleteModule(m),
            onMoveUp: m == 0
                ? null
                : () => _bloc.add(
                      CourseEditorModuleReordered(oldIndex: m, newIndex: m - 1),
                    ),
            onMoveDown: m == state.modules.length - 1
                ? null
                : () => _bloc.add(
                      CourseEditorModuleReordered(oldIndex: m, newIndex: m + 1),
                    ),
            onAddLesson: () => _openLessonEditor(moduleIndex: m),
            onEditLesson: (l) =>
                _openLessonEditor(moduleIndex: m, lessonIndex: l),
            onDeleteLesson: (l) => _deleteLesson(m, l),
            onMoveLesson: state.modules.length > 1
                ? (l) => _moveLesson(m, l)
                : null,
            onReorderLessons: (oldIndex, newIndex) => _bloc.add(
              CourseEditorLessonReordered(
                moduleIndex: m,
                oldIndex: oldIndex,
                newIndex: newIndex,
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: _addModule,
          icon: const Icon(Icons.add),
          label: Text(l10n.builderAddModule),
        ),
      ],
    );
  }

  // --------------------------------------------------------------- settings

  Widget _buildSettingsTab(BuildContext context, CourseEditorState state) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final categories = [
      ...CourseCategories.all,
      if (!CourseCategories.all.contains(state.category)) state.category,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        TextField(
          controller: _titleCtrl,
          maxLength: 200,
          onChanged: (_) => _syncMetadata(),
          decoration: InputDecoration(labelText: l10n.courseTitleLabel),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _descCtrl,
          maxLines: 4,
          minLines: 3,
          maxLength: 4000,
          onChanged: (_) => _syncMetadata(),
          decoration: InputDecoration(labelText: l10n.courseDescriptionLabel),
        ),
        const SizedBox(height: 8),
        ImageUploadField(
          imageUrl: state.coverUrl,
          folder: MediaUploadFolder.courseCovers,
          label: l10n.builderCoverLabel,
          onChanged: (url) => _bloc.add(
            url == null || url.isEmpty
                ? const CourseEditorMetadataUpdated(clearCover: true)
                : CourseEditorMetadataUpdated(coverUrl: url),
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: state.category,
          decoration: InputDecoration(labelText: l10n.courseCategoryLabel),
          items: [
            for (final c in categories)
              DropdownMenuItem(
                value: c,
                child: Text(CourseCategories.label(l10n, c)),
              ),
          ],
          onChanged: (v) {
            if (v != null) {
              _bloc.add(CourseEditorMetadataUpdated(category: v));
            }
          },
        ),
        const SizedBox(height: 16),
        Text(
          l10n.courseDifficultyLabel,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: 'beginner',
              label: Text(l10n.difficultyBeginner),
            ),
            ButtonSegment(
              value: 'intermediate',
              label: Text(l10n.difficultyIntermediate),
            ),
            ButtonSegment(
              value: 'advanced',
              label: Text(l10n.difficultyAdvanced),
            ),
          ],
          selected: {state.difficulty},
          onSelectionChanged: (s) =>
              _bloc.add(CourseEditorMetadataUpdated(difficulty: s.first)),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _tagsCtrl,
          onChanged: (_) => _syncMetadata(),
          decoration: InputDecoration(labelText: l10n.courseTagsLabel),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _priceCtrl,
          keyboardType: TextInputType.number,
          onChanged: (_) => _syncMetadata(),
          decoration: InputDecoration(
            labelText: l10n.coursePriceCoinsLabel,
            prefixText: '₸ ',
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.coursePublicSwitch),
          subtitle: Text(l10n.builderPublicHint),
          value: state.isPublic,
          onChanged: (v) => _bloc.add(CourseEditorMetadataUpdated(isPublic: v)),
        ),
        if (state.isEditingExisting) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Chip(
              avatar: Icon(
                state.isDraft ? Icons.edit_note_rounded : Icons.public_rounded,
                size: 18,
              ),
              label: Text(
                state.isDraft
                    ? l10n.builderStatusDraft
                    : l10n.builderStatusPublished,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ======================================================================
// Header
// ======================================================================

class _CourseHeader extends StatelessWidget {
  const _CourseHeader({required this.state, required this.onEdit});

  final CourseEditorState state;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final title = state.title.trim();
    final cover = state.coverUrl;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onEdit,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: 88,
                    height: 88,
                    child: (cover == null || cover.isEmpty)
                        ? Container(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.14),
                            child: Icon(
                              Icons.image_outlined,
                              size: 34,
                              color: theme.colorScheme.primary,
                            ),
                          )
                        : Image.network(
                            cover,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: colors.cardBorder,
                              child: const Icon(Icons.broken_image_outlined),
                            ),
                          ),
                  ),
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: theme.colorScheme.surface,
                    child: Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title.isEmpty ? l10n.builderUntitledCourse : title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: title.isEmpty
                              ? theme.colorScheme.onSurface
                                  .withValues(alpha: 0.5)
                              : null,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                  ],
                ),
                Text(
                  state.description.trim().isEmpty
                      ? l10n.courseAboutNoDescription
                      : state.description.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _MiniChip(
                      icon: CourseCategories.icon(state.category),
                      label: CourseCategories.label(l10n, state.category),
                    ),
                    _MiniChip(
                      icon: Icons.bar_chart_rounded,
                      label: _difficultyLabel(l10n, state.difficulty),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _difficultyLabel(AppLocalizations l10n, String value) =>
    switch (value) {
      'intermediate' => l10n.difficultyIntermediate,
      'advanced' => l10n.difficultyAdvanced,
      _ => l10n.difficultyBeginner,
    };

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================================
// Module card + lesson rows
// ======================================================================

IconData _lessonTypeIcon(String type) => switch (type) {
      'practice' => Icons.code_rounded,
      'quiz' => Icons.checklist_rounded,
      _ => Icons.menu_book_outlined,
    };

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.index,
    required this.module,
    required this.moduleCount,
    required this.expanded,
    required this.onToggle,
    required this.onRename,
    required this.onDelete,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onAddLesson,
    required this.onEditLesson,
    required this.onDeleteLesson,
    required this.onMoveLesson,
    required this.onReorderLessons,
  });

  final int index;
  final CourseModuleDraft module;
  final int moduleCount;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onRename;
  final VoidCallback onDelete;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback onAddLesson;
  final ValueChanged<int> onEditLesson;
  final ValueChanged<int> onDeleteLesson;
  final ValueChanged<int>? onMoveLesson;
  final void Function(int oldIndex, int newIndex) onReorderLessons;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 4, 10),
              child: Row(
                children: [
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_right_rounded,
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.folder_outlined, color: theme.colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${index + 1}. ${module.title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${l10n.commonLessonsCount(module.lessons.length)} · '
                          '~${module.totalMinutes} ${l10n.commonMinutesShort}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      switch (v) {
                        case 'rename':
                          onRename();
                        case 'up':
                          onMoveUp?.call();
                        case 'down':
                          onMoveDown?.call();
                        case 'delete':
                          onDelete();
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'rename',
                        child: Text(l10n.builderModuleRename),
                      ),
                      PopupMenuItem(
                        value: 'up',
                        enabled: onMoveUp != null,
                        child: Text(l10n.builderMoveUp),
                      ),
                      PopupMenuItem(
                        value: 'down',
                        enabled: onMoveDown != null,
                        child: Text(l10n.builderMoveDown),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(l10n.commonDelete),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (module.lessons.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        l10n.builderModuleNoLessons,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    )
                  else
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      itemCount: module.lessons.length,
                      onReorder: (oldIndex, newIndex) {
                        final target =
                            newIndex > oldIndex ? newIndex - 1 : newIndex;
                        onReorderLessons(oldIndex, target);
                      },
                      itemBuilder: (context, i) {
                        final lesson = module.lessons[i];
                        return _LessonRow(
                          key: ObjectKey(lesson),
                          position: i,
                          lesson: lesson,
                          onEdit: () => onEditLesson(i),
                          onDelete: () => onDeleteLesson(i),
                          onMove: onMoveLesson == null
                              ? null
                              : () => onMoveLesson!(i),
                        );
                      },
                    ),
                  const SizedBox(height: 6),
                  FilledButton.tonalIcon(
                    onPressed: onAddLesson,
                    icon: const Icon(Icons.add),
                    label: Text(l10n.courseAddLessonButton),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    super.key,
    required this.position,
    required this.lesson,
    required this.onEdit,
    required this.onDelete,
    required this.onMove,
  });

  final int position;
  final LessonDraftInput lesson;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: position,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.drag_indicator_rounded, size: 22),
                ),
              ),
              Icon(
                _lessonTypeIcon(lesson.lessonType),
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${position + 1}. ${lesson.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      lesson.hasVideo
                          ? '${lesson.estimatedMinutes} ${l10n.commonMinutesShort} · ${l10n.lessonVideoBadge}'
                          : '${lesson.estimatedMinutes} ${l10n.commonMinutesShort}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'move') onMove?.call();
                  if (v == 'delete') onDelete();
                },
                itemBuilder: (_) => [
                  if (onMove != null)
                    PopupMenuItem(
                      value: 'move',
                      child: Text(l10n.builderLessonMoveTo),
                    ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(l10n.commonDelete),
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

// ======================================================================
// Preview
// ======================================================================

class _PreviewTab extends StatelessWidget {
  const _PreviewTab({required this.state});

  final CourseEditorState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final cover = state.coverUrl;
    final title = state.title.trim();

    final visibility = state.isPublic
        ? l10n.commonPublic
        : l10n.commonPrivate;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        if (cover != null && cover.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                cover,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(color: colors.cardBorder),
              ),
            ),
          ),
        const SizedBox(height: 14),
        Text(
          title.isEmpty ? l10n.builderUntitledCourse : title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          state.description.trim().isEmpty
              ? l10n.courseAboutNoDescription
              : state.description.trim(),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _MiniChip(
              icon: CourseCategories.icon(state.category),
              label: CourseCategories.label(l10n, state.category),
            ),
            _MiniChip(
              icon: Icons.bar_chart_rounded,
              label: _difficultyLabel(l10n, state.difficulty),
            ),
            _MiniChip(
              icon: Icons.schedule_rounded,
              label: '~${state.totalMinutes} ${l10n.commonMinutesShort}',
            ),
            _MiniChip(
              icon: Icons.layers_outlined,
              label: l10n.commonLessonsCount(state.lessonsCount),
            ),
            _MiniChip(
              icon: state.isPublic ? Icons.public_rounded : Icons.lock_outline,
              label: visibility,
            ),
            _MiniChip(
              icon: Icons.toll_rounded,
              label: state.priceCoins == 0
                  ? l10n.commonFree
                  : '₸${state.priceCoins}',
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          l10n.builderModulesTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        if (state.modules.isEmpty)
          Text(l10n.builderEmptySubtitle, style: theme.textTheme.bodyMedium),
        for (var m = 0; m < state.modules.length; m++)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${m + 1}. ${state.modules[m].title}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final lesson in state.modules[m].lessons)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(
                            _lessonTypeIcon(lesson.lessonType),
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(lesson.title)),
                          Text(
                            lesson.hasVideo
                                ? '${lesson.estimatedMinutes} ${l10n.commonMinutesShort} · ${l10n.lessonVideoBadge}'
                                : '${lesson.estimatedMinutes} ${l10n.commonMinutesShort}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
