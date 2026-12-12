import 'package:flutter/material.dart';

import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/lesson_entities.dart';

/// Editor page for creating or updating a single 5-minute lesson draft.
class LessonEditorPage extends StatefulWidget {
  const LessonEditorPage({super.key, this.initialLesson});

  final LessonDraftInput? initialLesson;

  @override
  State<LessonEditorPage> createState() => _LessonEditorPageState();
}

class _LessonEditorPageState extends State<LessonEditorPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _minutesCtrl;
  late final TextEditingController _theoryCtrl;
  late final List<QuizQuestionEntity> _quizzes;
  late final List<LessonKeyTermEntity> _keyTerms;

  @override
  void initState() {
    super.initState();
    final init = widget.initialLesson;
    _titleCtrl = TextEditingController(text: init?.title ?? '');
    _minutesCtrl = TextEditingController(
      text: (init?.estimatedMinutes ?? 5).toString(),
    );
    _theoryCtrl = TextEditingController(text: init?.theoryMarkdown ?? '');
    _quizzes = List.of(init?.quizzes ?? const []);
    _keyTerms = List.of(init?.keyTerms ?? const []);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _minutesCtrl.dispose();
    _theoryCtrl.dispose();
    super.dispose();
  }

  Future<void> _addQuizDialog() async {
    final l10n = AppLocalizations.of(context);
    final promptCtrl = TextEditingController();
    final optionsCtrl = TextEditingController(text: 'Вариант A\nВариант B');
    final correctIdxCtrl = TextEditingController(text: '1');
    final correctTextCtrl = TextEditingController();
    final explanationCtrl = TextEditingController();
    var qType = QuizQuestionType.singleChoice;

    final result = await showDialogWithControllers<QuizQuestionEntity>(
      context: context,
      controllers: [
        promptCtrl,
        optionsCtrl,
        correctIdxCtrl,
        correctTextCtrl,
        explanationCtrl,
      ],
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.lessonAddQuizButton),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<QuizQuestionType>(
                  initialValue: qType,
                  decoration: InputDecoration(labelText: l10n.lessonQuizTypeLabel),
                  items: [
                    DropdownMenuItem(
                      value: QuizQuestionType.singleChoice,
                      child: Text(l10n.lessonQuizTypeSingle),
                    ),
                    DropdownMenuItem(
                      value: QuizQuestionType.multipleChoice,
                      child: Text(l10n.lessonQuizTypeMultiple),
                    ),
                    DropdownMenuItem(
                      value: QuizQuestionType.trueFalse,
                      child: Text(l10n.lessonQuizTypeTrueFalse),
                    ),
                    DropdownMenuItem(
                      value: QuizQuestionType.textInput,
                      child: Text(l10n.lessonQuizTypeText),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => qType = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: promptCtrl,
                  decoration: InputDecoration(labelText: l10n.lessonQuizPromptLabel),
                ),
                const SizedBox(height: 12),
                if (qType == QuizQuestionType.textInput)
                  TextField(
                    controller: correctTextCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.lessonQuizCorrectTextLabel,
                    ),
                  )
                else ...[
                  if (qType != QuizQuestionType.trueFalse)
                    TextField(
                      controller: optionsCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: l10n.lessonQuizOptionsLabel,
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: correctIdxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.lessonQuizCorrectIndexLabel,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: explanationCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.lessonQuizExplanationLabel,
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
                final prompt = promptCtrl.text.trim();
                if (prompt.isEmpty) return;

                if (qType == QuizQuestionType.textInput) {
                  Navigator.of(dialogCtx).pop(
                    QuizQuestionEntity(
                      question: prompt,
                      questionType: qType,
                      correctText: correctTextCtrl.text.trim(),
                      explanation: explanationCtrl.text.trim(),
                    ),
                  );
                  return;
                }

                final options = qType == QuizQuestionType.trueFalse
                    ? const ['True', 'False']
                    : optionsCtrl.text
                        .split('\n')
                        .map((e) => e.trim())
                        .where((e) => e.isNotEmpty)
                        .toList();
                final parsedIdx =
                    ((int.tryParse(correctIdxCtrl.text.trim()) ?? 1) - 1)
                        .clamp(0, options.isEmpty ? 0 : options.length - 1);

                Navigator.of(dialogCtx).pop(
                  QuizQuestionEntity(
                    question: prompt,
                    questionType: qType,
                    options: options,
                    correctOptionIndex:
                        qType == QuizQuestionType.multipleChoice
                            ? null
                            : parsedIdx,
                    correctOptionIndices:
                        qType == QuizQuestionType.multipleChoice
                            ? [parsedIdx]
                            : const [],
                    explanation: explanationCtrl.text.trim(),
                  ),
                );
              },
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      setState(() => _quizzes.add(result));
    }
  }

  Future<void> _addKeyTermDialog() async {
    final l10n = AppLocalizations.of(context);
    final termCtrl = TextEditingController();
    final defCtrl = TextEditingController();

    final result = await showDialogWithControllers<LessonKeyTermEntity>(
      context: context,
      controllers: [termCtrl, defCtrl],
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.lessonAddTermButton),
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
              decoration: InputDecoration(labelText: l10n.lessonDefinitionLabel),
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
              Navigator.of(dialogCtx)
                  .pop(LessonKeyTermEntity(term: t, definition: d));
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );

    if (result != null) {
      setState(() => _keyTerms.add(result));
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final minutes = (int.tryParse(_minutesCtrl.text.trim()) ?? 5).clamp(1, 30);
    Navigator.of(context).pop(
      LessonDraftInput(
        title: _titleCtrl.text.trim(),
        estimatedMinutes: minutes,
        theoryMarkdown: _theoryCtrl.text.trim(),
        quizzes: List.unmodifiable(_quizzes),
        keyTerms: List.unmodifiable(_keyTerms),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.lessonEditorTitle),
        actions: [
          TextButton(onPressed: _save, child: Text(l10n.commonSave)),
        ],
      ),
      body: SingleChildScrollView(
        child: AdaptiveContentContainer(
          maxWidth: 760,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: InputDecoration(labelText: l10n.lessonTitleLabel),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.authFieldRequired : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _minutesCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.lessonMinutesLabel),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _theoryCtrl,
                  maxLines: 6,
                  decoration: InputDecoration(labelText: l10n.lessonTheoryLabel),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.authFieldRequired : null,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      l10n.lessonQuizzesSection,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: _addQuizDialog,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.lessonAddQuizButton),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...List.generate(_quizzes.length, (i) {
                  final q = _quizzes[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(q.question),
                      subtitle: Text(q.readableCorrectAnswer()),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => setState(() => _quizzes.removeAt(i)),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      l10n.lessonKeyTermsTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: _addKeyTermDialog,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.lessonAddTermButton),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...List.generate(_keyTerms.length, (i) {
                  final kt = _keyTerms[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(kt.term),
                      subtitle: Text(kt.definition),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => setState(() => _keyTerms.removeAt(i)),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _save,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(l10n.commonSave),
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
