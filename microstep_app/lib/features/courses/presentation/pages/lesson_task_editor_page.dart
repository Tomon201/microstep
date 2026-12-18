import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/lesson_entities.dart';

/// The three task kinds offered by the lesson constructor.
enum LessonTaskKind { quiz, matching, freeAnswer }

LessonTaskKind taskKindOf(QuizQuestionType type) => switch (type) {
      QuizQuestionType.matching => LessonTaskKind.matching,
      QuizQuestionType.selfCheck ||
      QuizQuestionType.textInput =>
        LessonTaskKind.freeAnswer,
      _ => LessonTaskKind.quiz,
    };

class _OptionRow {
  _OptionRow(String text, {this.correct = false})
      : controller = TextEditingController(text: text);

  final TextEditingController controller;
  bool correct;
}

class _PairRow {
  _PairRow(String left, String right)
      : left = TextEditingController(text: left),
        right = TextEditingController(text: right);

  final TextEditingController left;
  final TextEditingController right;
}

/// Full-screen constructor for one lesson task: quiz (options + correct
/// answer), matching pairs, or free answer with a reference answer.
/// Pops with the resulting [QuizQuestionEntity].
class LessonTaskEditorPage extends StatefulWidget {
  const LessonTaskEditorPage({
    super.key,
    this.initial,
    this.initialKind = LessonTaskKind.quiz,
  });

  final QuizQuestionEntity? initial;
  final LessonTaskKind initialKind;

  @override
  State<LessonTaskEditorPage> createState() => _LessonTaskEditorPageState();
}

class _LessonTaskEditorPageState extends State<LessonTaskEditorPage> {
  static const int _maxOptions = 6;
  static const int _maxPairs = 8;

  late LessonTaskKind _kind;
  final _questionCtrl = TextEditingController();
  final _explanationCtrl = TextEditingController();
  final _referenceCtrl = TextEditingController();
  final List<_OptionRow> _options = [];
  final List<_PairRow> _pairs = [];
  bool _multiple = false;
  bool _autoCheck = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final init = widget.initial;
    _kind = init == null ? widget.initialKind : taskKindOf(init.questionType);

    if (init != null) {
      _questionCtrl.text = init.question;
      _explanationCtrl.text = init.explanation;
      _multiple = init.questionType == QuizQuestionType.multipleChoice;
      _autoCheck = init.questionType == QuizQuestionType.textInput;
      _referenceCtrl.text = init.questionType == QuizQuestionType.textInput
          ? (init.correctText ?? '')
          : init.effectiveReferenceAnswer;
      final correct = {
        if (init.correctOptionIndex != null) init.correctOptionIndex!,
        ...init.correctOptionIndices,
      };
      for (var i = 0; i < init.options.length; i++) {
        _options.add(_OptionRow(init.options[i], correct: correct.contains(i)));
      }
      for (final p in init.pairs) {
        _pairs.add(_PairRow(p.left, p.right));
      }
    }
    if (_options.isEmpty) {
      _options
        ..add(_OptionRow('', correct: true))
        ..add(_OptionRow(''));
    }
    while (_pairs.length < 2) {
      _pairs.add(_PairRow('', ''));
    }
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    _explanationCtrl.dispose();
    _referenceCtrl.dispose();
    for (final o in _options) {
      o.controller.dispose();
    }
    for (final p in _pairs) {
      p.left.dispose();
      p.right.dispose();
    }
    super.dispose();
  }

  void _toggleCorrect(int index) {
    setState(() {
      if (_multiple) {
        _options[index].correct = !_options[index].correct;
      } else {
        for (var i = 0; i < _options.length; i++) {
          _options[i].correct = i == index;
        }
      }
    });
  }

  void _removeOption(int index) {
    if (_options.length <= 2) return;
    setState(() {
      final removed = _options.removeAt(index);
      removed.controller.dispose();
      if (!_multiple && !_options.any((o) => o.correct)) {
        _options.first.correct = true;
      }
    });
  }

  void _removePair(int index) {
    if (_pairs.length <= 2) return;
    setState(() {
      final removed = _pairs.removeAt(index);
      removed.left.dispose();
      removed.right.dispose();
    });
  }

  void _setMultiple(bool value) {
    setState(() {
      _multiple = value;
      if (!value) {
        var seen = false;
        for (final o in _options) {
          if (o.correct && !seen) {
            seen = true;
          } else {
            o.correct = false;
          }
        }
        if (!seen) _options.first.correct = true;
      }
    });
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final question = _questionCtrl.text.trim();
    final explanation = _explanationCtrl.text.trim();

    void fail(String message) => setState(() => _error = message);

    if (question.length < 2) {
      fail(l10n.taskErrQuestion);
      return;
    }

    switch (_kind) {
      case LessonTaskKind.quiz:
        final filled = <(String, bool)>[
          for (final o in _options)
            if (o.controller.text.trim().isNotEmpty)
              (o.controller.text.trim(), o.correct),
        ];
        if (filled.length < 2) {
          fail(l10n.taskErrOptions);
          return;
        }
        final correctIdx = [
          for (var i = 0; i < filled.length; i++)
            if (filled[i].$2) i,
        ];
        if (correctIdx.isEmpty) {
          fail(l10n.taskErrCorrect);
          return;
        }
        Navigator.of(context).pop(
          QuizQuestionEntity(
            question: question,
            questionType: _multiple
                ? QuizQuestionType.multipleChoice
                : QuizQuestionType.singleChoice,
            options: [for (final f in filled) f.$1],
            correctOptionIndex: _multiple ? null : correctIdx.first,
            correctOptionIndices: _multiple ? correctIdx : const [],
            explanation: explanation,
          ),
        );
      case LessonTaskKind.matching:
        final pairs = <MatchingPairEntity>[
          for (final p in _pairs)
            if (p.left.text.trim().isNotEmpty && p.right.text.trim().isNotEmpty)
              MatchingPairEntity(
                left: p.left.text.trim(),
                right: p.right.text.trim(),
              ),
        ];
        if (pairs.length < 2) {
          fail(l10n.taskErrPairs);
          return;
        }
        Navigator.of(context).pop(
          QuizQuestionEntity(
            question: question,
            questionType: QuizQuestionType.matching,
            pairs: pairs,
            explanation: explanation,
          ),
        );
      case LessonTaskKind.freeAnswer:
        final reference = _referenceCtrl.text.trim();
        if (reference.isEmpty) {
          fail(l10n.taskErrReference);
          return;
        }
        Navigator.of(context).pop(
          QuizQuestionEntity(
            question: question,
            questionType: _autoCheck
                ? QuizQuestionType.textInput
                : QuizQuestionType.selfCheck,
            correctText: reference,
            referenceAnswer: reference,
            explanation: explanation,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.taskEditorTitle)),
      body: SingleChildScrollView(
        child: AdaptiveContentContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<LessonTaskKind>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: LessonTaskKind.quiz,
                    icon: const Icon(Icons.check_box_outlined),
                    label: Text(l10n.taskTypeQuiz),
                  ),
                  ButtonSegment(
                    value: LessonTaskKind.matching,
                    icon: const Icon(Icons.compare_arrows_rounded),
                    label: Text(l10n.taskTypeMatching),
                  ),
                  ButtonSegment(
                    value: LessonTaskKind.freeAnswer,
                    icon: const Icon(Icons.edit_note_rounded),
                    label: Text(l10n.taskTypeFreeAnswer),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (s) => setState(() {
                  _kind = s.first;
                  _error = null;
                }),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _questionCtrl,
                maxLines: 3,
                minLines: 1,
                maxLength: 1000,
                decoration: InputDecoration(
                  labelText: _kind == LessonTaskKind.matching
                      ? l10n.taskInstructionLabel
                      : l10n.taskQuestionLabel,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 16),
              AnimatedSize(
                duration: AppMotion.resolve(context, AppMotion.standard),
                curve: AppMotion.curve,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: AppMotion.resolve(context, AppMotion.standard),
                  switchInCurve: AppMotion.curve,
                  child: KeyedSubtree(
                    key: ValueKey<LessonTaskKind>(_kind),
                    child: switch (_kind) {
                      LessonTaskKind.quiz => _buildQuiz(context),
                      LessonTaskKind.matching => _buildMatching(context),
                      LessonTaskKind.freeAnswer => _buildFreeAnswer(context),
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _explanationCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.lessonQuizExplanationLabel,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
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
                      label: Text(l10n.commonSave),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuiz(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.microstepColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.taskMultipleCorrectSwitch),
          value: _multiple,
          onChanged: _setMultiple,
        ),
        for (var i = 0; i < _options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                IconButton(
                  tooltip: l10n.taskMarkCorrectTooltip,
                  onPressed: () => _toggleCorrect(i),
                  icon: Icon(
                    _multiple
                        ? (_options[i].correct
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded)
                        : (_options[i].correct
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded),
                    color: _options[i].correct
                        ? colors.success
                        : Theme.of(context).colorScheme.outline,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _options[i].controller,
                    decoration: InputDecoration(
                      labelText: l10n.taskOptionLabel(i + 1),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.commonDelete,
                  onPressed: _options.length > 2 ? () => _removeOption(i) : null,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: _options.length >= _maxOptions
                ? null
                : () => setState(() => _options.add(_OptionRow(''))),
            icon: const Icon(Icons.add),
            label: Text(l10n.taskAddOption),
          ),
        ),
      ],
    );
  }

  Widget _buildMatching(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _pairs.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _pairs[i].left,
                    decoration:
                        InputDecoration(labelText: l10n.lessonTermLabel),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.compare_arrows_rounded),
                ),
                Expanded(
                  child: TextField(
                    controller: _pairs[i].right,
                    decoration:
                        InputDecoration(labelText: l10n.lessonDefinitionLabel),
                  ),
                ),
                IconButton(
                  tooltip: l10n.commonDelete,
                  onPressed: _pairs.length > 2 ? () => _removePair(i) : null,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: _pairs.length >= _maxPairs
                ? null
                : () => setState(() => _pairs.add(_PairRow('', ''))),
            icon: const Icon(Icons.add),
            label: Text(l10n.taskAddPair),
          ),
        ),
      ],
    );
  }

  Widget _buildFreeAnswer(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _referenceCtrl,
          maxLines: 4,
          minLines: 2,
          decoration: InputDecoration(labelText: l10n.taskReferenceLabel),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.taskAutoCheckSwitch),
          subtitle: Text(l10n.taskAutoCheckHint),
          value: _autoCheck,
          onChanged: (v) => setState(() => _autoCheck = v),
        ),
      ],
    );
  }
}
