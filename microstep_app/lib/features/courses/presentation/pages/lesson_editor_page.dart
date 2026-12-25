import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/image_upload_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../sync_and_media/domain/entities/sync_media_entities.dart';
import '../../domain/entities/lesson_entities.dart';
import '../widgets/lesson_video_card.dart';
import 'lesson_task_editor_page.dart';

enum _BlockKind { quiz, matching, freeAnswer, example }

/// Lesson constructor: title + type, markdown theory block with a formatting
/// toolbar, images, and additional blocks (tasks of all 3 kinds, code
/// examples, key terms). Pops with the edited [LessonDraftInput].
class LessonEditorPage extends StatefulWidget {
  const LessonEditorPage({super.key, this.initialLesson});

  final LessonDraftInput? initialLesson;

  @override
  State<LessonEditorPage> createState() => _LessonEditorPageState();
}

class _LessonEditorPageState extends State<LessonEditorPage> {
  static const int _titleMaxLength = 60;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _minutesCtrl;
  late final TextEditingController _theoryCtrl;
  late final TextEditingController _videoUrlCtrl;
  final _theoryFocus = FocusNode();
  late String _lessonType;
  late final List<QuizQuestionEntity> _quizzes;
  late final List<LessonExampleEntity> _examples;
  late final List<String> _imageUrls;
  int _imageFieldKey = 0;

  @override
  void initState() {
    super.initState();
    final init = widget.initialLesson;
    _titleCtrl = TextEditingController(text: init?.title ?? '');
    _titleCtrl.addListener(() => setState(() {}));
    _minutesCtrl = TextEditingController(
      text: (init?.estimatedMinutes ?? 5).toString(),
    );
    _theoryCtrl = TextEditingController(text: init?.theoryMarkdown ?? '');
    _videoUrlCtrl = TextEditingController(text: init?.videoUrl ?? '');
    _videoUrlCtrl.addListener(() => setState(() {}));
    _lessonType = init?.lessonType ?? 'theory';
    _quizzes = List.of(init?.quizzes ?? const []);
    _examples = List.of(init?.examples ?? const []);
    _imageUrls = List.of(init?.imageUrls ?? const []);

    // Unify legacy keyTerms into a Matching task if not already represented.
    final legacyTerms = init?.keyTerms ?? const <LessonKeyTermEntity>[];
    if (legacyTerms.isNotEmpty) {
      final existingMatchingLefts = <String>{
        for (final q in _quizzes)
          if (q.questionType == QuizQuestionType.matching)
            for (final p in q.pairs) p.left.trim().toLowerCase(),
      };
      final missingPairs = [
        for (final kt in legacyTerms)
          if (kt.term.trim().isNotEmpty &&
              kt.definition.trim().isNotEmpty &&
              !existingMatchingLefts.contains(kt.term.trim().toLowerCase()))
            MatchingPairEntity(
              left: kt.term.trim(),
              right: kt.definition.trim(),
            ),
      ];
      if (missingPairs.isNotEmpty) {
        _quizzes.add(
          QuizQuestionEntity(
            question: init?.title.trim().isNotEmpty == true ? init!.title : '',
            questionType: QuizQuestionType.matching,
            pairs: missingPairs,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _minutesCtrl.dispose();
    _theoryCtrl.dispose();
    _videoUrlCtrl.dispose();
    _theoryFocus.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- toolbar

  void _wrapSelection(String prefix, String suffix, String placeholder) {
    final value = _theoryCtrl.value;
    final sel = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    final selected = sel.textInside(value.text);
    final inner = selected.isEmpty ? placeholder : selected;
    final replaced = value.text.replaceRange(
      sel.start,
      sel.end,
      '$prefix$inner$suffix',
    );
    _theoryCtrl.value = TextEditingValue(
      text: replaced,
      selection: TextSelection(
        baseOffset: sel.start + prefix.length,
        extentOffset: sel.start + prefix.length + inner.length,
      ),
    );
    _theoryFocus.requestFocus();
  }

  void _prefixLine(String prefix) {
    final value = _theoryCtrl.value;
    final offset =
        value.selection.isValid ? value.selection.start : value.text.length;
    final lineStart = offset == 0
        ? 0
        : value.text.lastIndexOf('\n', offset - 1) + 1;
    final text = value.text.replaceRange(lineStart, lineStart, prefix);
    _theoryCtrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset + prefix.length),
    );
    _theoryFocus.requestFocus();
  }

  void _insertCodeBlock() {
    final value = _theoryCtrl.value;
    final sel = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    final selected = sel.textInside(value.text);
    final needsBreak = sel.start > 0 && value.text[sel.start - 1] != '\n';
    final block = '${needsBreak ? '\n' : ''}```\n$selected\n```\n';
    final text = value.text.replaceRange(sel.start, sel.end, block);
    final caret = sel.start + (needsBreak ? 1 : 0) + 4;
    _theoryCtrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret + selected.length),
    );
    _theoryFocus.requestFocus();
  }

  // ----------------------------------------------------------------- blocks

  Future<void> _showAddBlockSheet() async {
    final l10n = AppLocalizations.of(context);
    final kind = await showModalBottomSheet<_BlockKind>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetTile(
              icon: Icons.check_box_outlined,
              title: l10n.taskTypeQuiz,
              onTap: () => Navigator.of(ctx).pop(_BlockKind.quiz),
            ),
            _SheetTile(
              icon: Icons.compare_arrows_rounded,
              title: '${l10n.taskTypeMatching} / ${l10n.lessonBlockKeyTerm}',
              onTap: () => Navigator.of(ctx).pop(_BlockKind.matching),
            ),
            _SheetTile(
              icon: Icons.edit_note_rounded,
              title: l10n.taskTypeFreeAnswer,
              onTap: () => Navigator.of(ctx).pop(_BlockKind.freeAnswer),
            ),
            _SheetTile(
              icon: Icons.lightbulb_outline_rounded,
              title: l10n.lessonBlockExample,
              onTap: () => Navigator.of(ctx).pop(_BlockKind.example),
            ),
          ],
        ),
      ),
    );
    if (kind == null || !mounted) return;
    switch (kind) {
      case _BlockKind.quiz:
        await _editTask(kind: LessonTaskKind.quiz);
      case _BlockKind.matching:
        await _editTask(kind: LessonTaskKind.matching);
      case _BlockKind.freeAnswer:
        await _editTask(kind: LessonTaskKind.freeAnswer);
      case _BlockKind.example:
        await _editExample();
    }
  }

  Future<void> _editTask({
    int? index,
    LessonTaskKind kind = LessonTaskKind.quiz,
  }) async {
    final result = await Navigator.of(context).push<QuizQuestionEntity>(
      AppPageRoute(
        builder: (_) => LessonTaskEditorPage(
          initial: index == null ? null : _quizzes[index],
          initialKind: kind,
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (index == null) {
        _quizzes.add(result);
      } else {
        _quizzes[index] = result;
      }
    });
  }

  Future<void> _editExample({int? index}) async {
    final l10n = AppLocalizations.of(context);
    final init = index == null ? null : _examples[index];
    final titleCtrl = TextEditingController(text: init?.title ?? '');
    final langCtrl = TextEditingController(text: init?.language ?? '');
    final codeCtrl = TextEditingController(text: init?.code ?? '');
    final explCtrl = TextEditingController(text: init?.explanation ?? '');

    final result = await showDialogWithControllers<LessonExampleEntity>(
      context: context,
      controllers: [titleCtrl, langCtrl, codeCtrl, explCtrl],
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.lessonBlockExample),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration:
                    InputDecoration(labelText: l10n.lessonExampleTitleLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: langCtrl,
                decoration:
                    InputDecoration(labelText: l10n.lessonExampleLanguageLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: codeCtrl,
                maxLines: 5,
                minLines: 3,
                style: const TextStyle(fontFamily: 'monospace'),
                decoration:
                    InputDecoration(labelText: l10n.lessonExampleCodeLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: explCtrl,
                maxLines: 3,
                minLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.lessonExampleExplanationLabel,
                ),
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
              if (codeCtrl.text.trim().isEmpty &&
                  explCtrl.text.trim().isEmpty) {
                return;
              }
              Navigator.of(dialogCtx).pop(
                LessonExampleEntity(
                  title: titleCtrl.text.trim(),
                  language: langCtrl.text.trim(),
                  code: codeCtrl.text,
                  explanation: explCtrl.text.trim(),
                ),
              );
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (index == null) {
        _examples.add(result);
      } else {
        _examples[index] = result;
      }
    });
  }

  // ------------------------------------------------------------------- save

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final minutes = (int.tryParse(_minutesCtrl.text.trim()) ?? 5).clamp(1, 30);

    // Key terms and Matching pairs are unified: derive keyTerms from all
    // Matching tasks in this lesson (deduplicated by term).
    final syncedKeyTerms = <LessonKeyTermEntity>[];
    final seenTerms = <String>{};
    for (final q in _quizzes) {
      if (q.questionType == QuizQuestionType.matching) {
        for (final p in q.pairs) {
          final term = p.left.trim();
          final def = p.right.trim();
          if (term.isNotEmpty &&
              def.isNotEmpty &&
              seenTerms.add(term.toLowerCase())) {
            syncedKeyTerms.add(LessonKeyTermEntity(term: term, definition: def));
          }
        }
      }
    }

    final cleanedVideo = _videoUrlCtrl.text.trim();
    Navigator.of(context).pop(
      (widget.initialLesson ??
              const LessonDraftInput(title: '', theoryMarkdown: ''))
          .copyWith(
        title: _titleCtrl.text.trim(),
        lessonType: _lessonType,
        estimatedMinutes: minutes,
        theoryMarkdown: _theoryCtrl.text.trim(),
        videoUrl: cleanedVideo.isEmpty ? null : cleanedVideo,
        clearVideoUrl: cleanedVideo.isEmpty,
        imageUrls: List.unmodifiable(_imageUrls),
        examples: List.unmodifiable(_examples),
        quizzes: List.unmodifiable(_quizzes),
        keyTerms: List.unmodifiable(syncedKeyTerms),
      ),
    );
  }

  String _taskTypeLabel(AppLocalizations l10n, QuizQuestionEntity q) =>
      switch (taskKindOf(q.questionType)) {
        LessonTaskKind.quiz => l10n.taskTypeQuiz,
        LessonTaskKind.matching => l10n.taskTypeMatching,
        LessonTaskKind.freeAnswer => l10n.taskTypeFreeAnswer,
      };

  IconData _taskIcon(QuizQuestionEntity q) =>
      switch (taskKindOf(q.questionType)) {
        LessonTaskKind.quiz => Icons.check_box_outlined,
        LessonTaskKind.matching => Icons.compare_arrows_rounded,
        LessonTaskKind.freeAnswer => Icons.edit_note_rounded,
      };

  String _taskSubtitle(AppLocalizations l10n, QuizQuestionEntity q) {
    final type = _taskTypeLabel(l10n, q);
    switch (taskKindOf(q.questionType)) {
      case LessonTaskKind.quiz:
        return '$type · ${l10n.lessonBlockOptionsCount(q.options.length)}';
      case LessonTaskKind.matching:
        return '$type · ${l10n.lessonBlockPairsCount(q.pairs.length)}';
      case LessonTaskKind.freeAnswer:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final hasBlocks = _quizzes.isNotEmpty || _examples.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.lessonEditorTitle)),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: AdaptiveContentContainer(
                  maxWidth: 760,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: colors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _titleCtrl,
                              maxLength: _titleMaxLength,
                              decoration: InputDecoration(
                                labelText: l10n.lessonTitleLabel,
                                counterText:
                                    '${_titleCtrl.text.length}/$_titleMaxLength',
                              ),
                              validator: (v) => (v == null || v.trim().length < 2)
                                  ? l10n.authFieldRequired
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _lessonType,
                                    decoration: InputDecoration(
                                      labelText: l10n.lessonEditorTypeLabel,
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'theory',
                                        child: Text(l10n.lessonTypeTheory),
                                      ),
                                      DropdownMenuItem(
                                        value: 'practice',
                                        child: Text(l10n.lessonTypePractice),
                                      ),
                                      DropdownMenuItem(
                                        value: 'quiz',
                                        child: Text(l10n.lessonTypeQuiz),
                                      ),
                                    ],
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() => _lessonType = v);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: TextFormField(
                                    controller: _minutesCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: l10n.lessonMinutesLabel,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _SectionTitle(l10n.lessonEditorContentTitle),
                      const SizedBox(height: 8),
                      _FormattingToolbar(
                        onH1: () => _prefixLine('# '),
                        onH2: () => _prefixLine('## '),
                        onBold: () => _wrapSelection('**', '**', 'text'),
                        onItalic: () => _wrapSelection('*', '*', 'text'),
                        onCode: _insertCodeBlock,
                        onList: () => _prefixLine('- '),
                        codeTooltip: l10n.lessonToolbarCode,
                        listTooltip: l10n.lessonToolbarList,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _theoryCtrl,
                        focusNode: _theoryFocus,
                        maxLines: 12,
                        minLines: 6,
                        decoration: InputDecoration(
                          hintText: l10n.lessonEditorTheoryHint,
                        ),
                        validator: (v) {
                          final hasTheory = v != null && v.trim().isNotEmpty;
                          final hasVideo = LessonVideoCard.isValidVideoUrl(
                            _videoUrlCtrl.text,
                          );
                          return (hasTheory || hasVideo)
                              ? null
                              : l10n.lessonContentOrVideoRequired;
                        },
                      ),
                      const SizedBox(height: 20),
                      _SectionTitle(l10n.lessonEditorVideoTitle),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _videoUrlCtrl,
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: l10n.lessonVideoUrlLabel,
                          hintText: l10n.lessonVideoUrlHint,
                          prefixIcon: const Icon(
                            Icons.play_circle_outline_rounded,
                          ),
                          suffixIcon: _videoUrlCtrl.text.isNotEmpty
                              ? IconButton(
                                  tooltip: l10n.commonDelete,
                                  onPressed: _videoUrlCtrl.clear,
                                  icon: const Icon(Icons.close_rounded),
                                )
                              : null,
                        ),
                        validator: (v) {
                          final cleaned = v?.trim() ?? '';
                          if (cleaned.isEmpty) return null;
                          return LessonVideoCard.isValidVideoUrl(cleaned)
                              ? null
                              : l10n.lessonVideoInvalidUrl;
                        },
                      ),
                      if (LessonVideoCard.isValidVideoUrl(
                        _videoUrlCtrl.text,
                      )) ...[
                        const SizedBox(height: 10),
                        LessonVideoCard(
                          videoUrl: _videoUrlCtrl.text.trim(),
                          compact: true,
                        ),
                      ],
                      const SizedBox(height: 20),
                      _SectionTitle(l10n.lessonEditorImagesTitle),
                      const SizedBox(height: 8),
                      if (_imageUrls.isNotEmpty)
                        SizedBox(
                          height: 84,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _imageUrls.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 8),
                            itemBuilder: (_, i) => Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    _imageUrls[i],
                                    width: 84,
                                    height: 84,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 84,
                                      height: 84,
                                      color: colors.cardBorder,
                                      child: const Icon(
                                        Icons.broken_image_outlined,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: InkWell(
                                    onTap: () => setState(
                                      () => _imageUrls.removeAt(i),
                                    ),
                                    child: CircleAvatar(
                                      radius: 11,
                                      backgroundColor: theme.colorScheme.surface,
                                      child: const Icon(Icons.close, size: 14),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ImageUploadField(
                        key: ValueKey(_imageFieldKey),
                        imageUrl: null,
                        folder: MediaUploadFolder.lessonImages,
                        compact: true,
                        onChanged: (url) {
                          if (url == null || url.isEmpty) return;
                          setState(() {
                            _imageUrls.add(url);
                            _imageFieldKey++;
                          });
                        },
                      ),
                      const SizedBox(height: 20),
                      _SectionTitle(l10n.lessonEditorBlocksTitle),
                      const SizedBox(height: 8),
                      if (!hasBlocks)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            l10n.lessonEditorNoBlocks,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      for (var i = 0; i < _quizzes.length; i++)
                        _BlockTile(
                          icon: _taskIcon(_quizzes[i]),
                          title: _quizzes[i].question,
                          subtitle: _taskSubtitle(l10n, _quizzes[i]),
                          onTap: () => _editTask(index: i),
                          onDelete: () => setState(() => _quizzes.removeAt(i)),
                          deleteTooltip: l10n.commonDelete,
                        ),
                      for (var i = 0; i < _examples.length; i++)
                        _BlockTile(
                          icon: Icons.lightbulb_outline_rounded,
                          title: _examples[i].title.isEmpty
                              ? l10n.lessonBlockExample
                              : _examples[i].title,
                          subtitle: l10n.lessonBlockExample,
                          onTap: () => _editExample(index: i),
                          onDelete: () =>
                              setState(() => _examples.removeAt(i)),
                          deleteTooltip: l10n.commonDelete,
                        ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _showAddBlockSheet,
                        icon: const Icon(Icons.add),
                        label: Text(l10n.lessonEditorAddBlock),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _BottomBar(
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.commonCancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(l10n.lessonEditorSaveLesson),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
    );
  }
}

class _FormattingToolbar extends StatelessWidget {
  const _FormattingToolbar({
    required this.onH1,
    required this.onH2,
    required this.onBold,
    required this.onItalic,
    required this.onCode,
    required this.onList,
    required this.codeTooltip,
    required this.listTooltip,
  });

  final VoidCallback onH1;
  final VoidCallback onH2;
  final VoidCallback onBold;
  final VoidCallback onItalic;
  final VoidCallback onCode;
  final VoidCallback onList;
  final String codeTooltip;
  final String listTooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    Widget textButton(String label, VoidCallback onTap, {FontStyle? style}) =>
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 40),
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontStyle: style,
            ),
          ),
        );

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.cardBorder),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            textButton('H1', onH1),
            textButton('H2', onH2),
            textButton('B', onBold),
            textButton('I', onItalic, style: FontStyle.italic),
            IconButton(
              tooltip: codeTooltip,
              onPressed: onCode,
              icon: const Icon(Icons.code_rounded),
            ),
            IconButton(
              tooltip: listTooltip,
              onPressed: onList,
              icon: const Icon(Icons.format_list_bulleted_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlockTile extends StatelessWidget {
  const _BlockTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.onDelete,
    required this.deleteTooltip,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final String deleteTooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.cardBorder),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
          child: Icon(icon, color: theme.colorScheme.primary),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.chevron_right_rounded),
            IconButton(
              tooltip: deleteTooltip,
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetTile extends StatelessWidget {
  const _SheetTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      onTap: onTap,
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: colors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
