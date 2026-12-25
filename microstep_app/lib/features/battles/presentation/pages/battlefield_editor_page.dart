import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../profile/presentation/bloc/profile/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile/profile_event.dart';
import '../../../profile/presentation/bloc/wallet/wallet_bloc.dart';
import '../../../profile/presentation/bloc/wallet/wallet_event.dart';
import '../../domain/entities/battle_entities.dart';
import '../bloc/battlefield_editor/battlefield_editor_bloc.dart';
import '../bloc/battlefield_editor/battlefield_editor_event.dart';
import '../bloc/battlefield_editor/battlefield_editor_state.dart';
import '../widgets/battle_ai_sheet.dart';
import '../widgets/battle_error_localizer.dart';
import '../widgets/battle_offline_view.dart';

/// Battlefield create/edit screen with live chars+words counters, dynamic 2-4
/// options, safe `correct_index` shifting, and paid AI question generator sheet.
class BattlefieldEditorPage extends StatelessWidget {
  const BattlefieldEditorPage({super.key, this.battlefieldId});

  final String? battlefieldId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BattlefieldEditorBloc>(
      create: (_) {
        final bloc = sl<BattlefieldEditorBloc>();
        if (battlefieldId != null) {
          bloc.add(BattlefieldEditorLoadRequested(battlefieldId!));
        }
        return bloc;
      },
      child: _BattlefieldEditorView(battlefieldId: battlefieldId),
    );
  }
}

class _QuestionDraft {
  _QuestionDraft({
    String text = '',
    String pickerLabel = '',
    String difficulty = 'medium',
    List<String>? options,
    this.correctIndex = 0,
  })  : textCtrl = TextEditingController(text: text),
        pickerLabelCtrl = TextEditingController(text: pickerLabel),
        difficulty = BattleLimits.questionDifficulties.contains(difficulty)
            ? difficulty
            : 'medium',
        optionCtrls = (options != null && options.length >= 2)
            ? options.map((o) => TextEditingController(text: o)).toList()
            : [
                TextEditingController(),
                TextEditingController(),
                TextEditingController(),
                TextEditingController(),
              ] {
    if (correctIndex < 0 || correctIndex >= optionCtrls.length) {
      correctIndex = 0;
    }
  }

  final TextEditingController textCtrl;
  final TextEditingController pickerLabelCtrl;
  final List<TextEditingController> optionCtrls;
  static int _nextDraftId = 0;
  final String localKey = 'draft_${_nextDraftId++}';
  String difficulty;
  int correctIndex;

  bool get hasContent {
    if (textCtrl.text.trim().isNotEmpty) return true;
    if (pickerLabelCtrl.text.trim().isNotEmpty) return true;
    return optionCtrls.any((c) => c.text.trim().isNotEmpty);
  }

  void dispose() {
    textCtrl.dispose();
    pickerLabelCtrl.dispose();
    for (final ctrl in optionCtrls) {
      ctrl.dispose();
    }
  }
}

class _BattlefieldEditorView extends StatefulWidget {
  const _BattlefieldEditorView({this.battlefieldId});

  final String? battlefieldId;

  @override
  State<_BattlefieldEditorView> createState() => _BattlefieldEditorViewState();
}

class _BattlefieldEditorViewState extends State<_BattlefieldEditorView> {
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _maxQuestionsCtrl = TextEditingController();

  int _answerTimeSec = 15;
  int _pickTimeSec = 7;
  String _scoringMode = 'speed_bonus';
  String _visibility = 'code';
  final List<_QuestionDraft> _questions = [];
  bool _hydrated = false;
  bool _settingsExpanded = false;
  int _lastAppliedAiRevision = 0;
  int _lastHandledAiErrorRevision = 0;
  bool _isAiSheetOpen = false;

  bool get _isEditMode => widget.battlefieldId != null;

  @override
  void initState() {
    super.initState();
    final initialAiRev = context.read<BattlefieldEditorBloc>().state.aiRevision;
    _lastAppliedAiRevision = initialAiRev;
    _lastHandledAiErrorRevision = initialAiRev;
    if (!_isEditMode) {
      _questions.addAll([
        _QuestionDraft(),
        _QuestionDraft(),
        _QuestionDraft(),
      ]);
      _hydrated = true;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _maxQuestionsCtrl.dispose();
    for (final q in _questions) {
      q.dispose();
    }
    super.dispose();
  }

  void _hydrateFromDetail(BattlefieldDetailEntity detail) {
    if (_hydrated) return;
    _hydrated = true;
    _titleCtrl.text = detail.title;
    _descriptionCtrl.text = detail.description;
    _maxQuestionsCtrl.text =
        detail.maxQuestions != null ? detail.maxQuestions.toString() : '';
    _answerTimeSec = BattleLimits.answerTimeOptions.contains(detail.answerTimeSec)
        ? detail.answerTimeSec
        : 15;
    _pickTimeSec = BattleLimits.pickTimeOptions.contains(detail.pickTimeSec)
        ? detail.pickTimeSec
        : 7;
    _scoringMode = BattleLimits.scoringModes.contains(detail.scoringMode)
        ? detail.scoringMode
        : 'speed_bonus';
    _visibility = BattleLimits.visibilityOptions.contains(detail.visibility)
        ? detail.visibility
        : 'code';

    for (final q in _questions) {
      q.dispose();
    }
    _questions
      ..clear()
      ..addAll(
        detail.questions.map(
          (q) => _QuestionDraft(
            text: q.text,
            pickerLabel: q.pickerLabel ?? '',
            difficulty: q.difficulty,
            options: q.options,
            correctIndex: q.correctIndex ?? 0,
          ),
        ),
      );
    while (_questions.length < BattleLimits.minBattlefieldQuestions) {
      _questions.add(_QuestionDraft());
    }
  }

  void _syncWalletBalances(int balanceAfter) {
    try {
      context
          .read<AuthBloc>()
          .add(AuthUserSnapshotUpdated(coinsBalance: balanceAfter));
    } catch (_) {}
    try {
      context
          .read<ProfileBloc>()
          .add(const ProfileDashboardRequested(silent: true));
    } catch (_) {}
    try {
      context.read<WalletBloc>().add(const WalletRequested());
    } catch (_) {}
  }

  void _applyAiResult(
    GenerateBattleQuestionsResultEntity result,
    int revision,
  ) {
    if (_lastAppliedAiRevision == revision || !mounted) return;
    _lastAppliedAiRevision = revision;

    final l10n = AppLocalizations.of(context);
    _syncWalletBalances(result.balanceAfter);

    setState(() {
      final hasManualContent = _questions.any((q) => q.hasContent);
      final incoming = result.questions
          .map(
            (q) => _QuestionDraft(
              text: q.text,
              pickerLabel: q.pickerLabel ?? '',
              difficulty: q.difficulty,
              options: q.options,
              correctIndex: q.correctIndex,
            ),
          )
          .toList();

      if (!hasManualContent) {
        for (final q in _questions) {
          q.dispose();
        }
        _questions.clear();
        _questions.addAll(incoming);
        while (_questions.length < BattleLimits.minBattlefieldQuestions) {
          _questions.add(_QuestionDraft());
        }
      } else {
        final remainingSlots =
            BattleLimits.maxBattlefieldQuestions - _questions.length;
        if (remainingSlots > 0) {
          final toAdd = incoming.take(remainingSlots).toList();
          for (final extra in incoming.skip(remainingSlots)) {
            extra.dispose();
          }
          _questions.addAll(toAdd);
        } else {
          for (final extra in incoming) {
            extra.dispose();
          }
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.battleAiQuestionsAdded(result.questions.length)),
      ),
    );
  }

  Future<void> _openAiGenerator() async {
    final editorBloc = context.read<BattlefieldEditorBloc>();
    _isAiSheetOpen = true;
    GenerateBattleQuestionsResultEntity? result;
    try {
      result = await showBattleAiGeneratorSheet(
        context: context,
        editorBloc: editorBloc,
        initialTopic: _titleCtrl.text,
        initialDescription: _descriptionCtrl.text,
      );
    } finally {
      _isAiSheetOpen = false;
    }
    if (result != null && mounted) {
      _applyAiResult(result, editorBloc.state.aiRevision);
    }
  }

  void _addQuestion() {
    if (_questions.length >= BattleLimits.maxBattlefieldQuestions) return;
    setState(() => _questions.add(_QuestionDraft()));
  }

  void _removeQuestion(int index) {
    if (_questions.length <= BattleLimits.minBattlefieldQuestions) return;
    setState(() {
      final removed = _questions.removeAt(index);
      removed.dispose();
    });
  }

  void _addOption(_QuestionDraft draft) {
    if (draft.optionCtrls.length >= BattleLimits.maxOptions) return;
    setState(() => draft.optionCtrls.add(TextEditingController()));
  }

  void _removeOption(_QuestionDraft draft, int optIndex) {
    if (draft.optionCtrls.length <= BattleLimits.minOptions) return;
    setState(() {
      final removed = draft.optionCtrls.removeAt(optIndex);
      removed.dispose();
      // Safely shift correctIndex when removing an option.
      if (optIndex == draft.correctIndex) {
        draft.correctIndex = 0;
      } else if (optIndex < draft.correctIndex) {
        draft.correctIndex -= 1;
      }
    });
  }

  String? _validate(AppLocalizations l10n) {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      return l10n.battleValTitleRequired;
    }

    final rawMaxQ = _maxQuestionsCtrl.text.trim();
    if (rawMaxQ.isNotEmpty) {
      final parsed = int.tryParse(rawMaxQ);
      if (parsed == null ||
          parsed < BattleLimits.minBattlefieldQuestions ||
          parsed > BattleLimits.maxBattlefieldQuestions) {
        return l10n.battleValMaxQuestionsRange;
      }
    }

    if (_questions.length < BattleLimits.minBattlefieldQuestions) {
      return l10n.battleErrNotEnoughQuestions;
    }

    for (var i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      final numLabel = i + 1;
      final qText = q.textCtrl.text.trim();
      if (qText.isEmpty) {
        return l10n.battleValQuestionTextEmpty(numLabel);
      }
      if (qText.length > BattleLimits.questionMaxChars ||
          BattleLimits.countWords(qText) > BattleLimits.questionMaxWords) {
        return l10n.battleValQuestionTextLimit(numLabel);
      }

      final label = q.pickerLabelCtrl.text.trim();
      if (label.isNotEmpty &&
          (label.length > BattleLimits.pickerLabelMaxChars ||
              BattleLimits.countWords(label) >
                  BattleLimits.pickerLabelMaxWords)) {
        return l10n.battleValPickerLabelLimit(numLabel);
      }

      final seen = <String>{};
      for (final optCtrl in q.optionCtrls) {
        final opt = optCtrl.text.trim();
        if (opt.isEmpty) {
          return l10n.battleValOptionEmpty(numLabel);
        }
        if (opt.length > BattleLimits.optionMaxChars ||
            BattleLimits.countWords(opt) > BattleLimits.optionMaxWords) {
          return l10n.battleValOptionLimit(numLabel);
        }
        if (!seen.add(opt)) {
          return l10n.battleValOptionsDuplicate(numLabel);
        }
      }
    }

    return null;
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    final err = _validate(l10n);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }

    final rawMaxQ = _maxQuestionsCtrl.text.trim();
    final maxQuestions = rawMaxQ.isEmpty ? null : int.tryParse(rawMaxQ);
    final payload = BattlefieldWriteInput(
      title: _titleCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      visibility: _visibility,
      answerTimeSec: _answerTimeSec,
      pickTimeSec: _pickTimeSec,
      scoringMode: _scoringMode,
      maxQuestions: maxQuestions,
      questions: _questions.map((q) {
        final label = q.pickerLabelCtrl.text.trim();
        return BattleQuestionInput(
          text: q.textCtrl.text.trim(),
          options: q.optionCtrls.map((c) => c.text.trim()).toList(),
          correctIndex: q.correctIndex.clamp(0, q.optionCtrls.length - 1),
          pickerLabel: label.isEmpty ? null : label,
          difficulty: q.difficulty,
        );
      }).toList(),
    );

    context.read<BattlefieldEditorBloc>().add(
          BattlefieldEditorSaveRequested(
            battlefieldId: widget.battlefieldId,
            input: payload,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return BlocConsumer<BattlefieldEditorBloc, BattlefieldEditorState>(
      listenWhen: (prev, curr) =>
          prev.initialDetail != curr.initialDetail ||
          prev.saveRevision != curr.saveRevision ||
          prev.aiRevision != curr.aiRevision,
      listener: (context, state) {
        if (state.initialDetail != null && !_hydrated) {
          setState(() => _hydrateFromDetail(state.initialDetail!));
        }
        if (state.aiRevision != _lastAppliedAiRevision &&
            state.lastAiResult != null &&
            state.aiError == null) {
          _applyAiResult(state.lastAiResult!, state.aiRevision);
        } else if (!_isAiSheetOpen &&
            state.aiRevision != _lastHandledAiErrorRevision &&
            state.aiError != null) {
          _lastHandledAiErrorRevision = state.aiRevision;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                localizeBattleError(
                  l10n,
                  state.aiError,
                  isNetwork: state.aiErrorOffline,
                ),
              ),
            ),
          );
        }
        if (state.savedDetail != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.battleEditorSavedSuccess)),
          );
          Navigator.of(context).pop(true);
        } else if (state.saveError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                localizeBattleError(
                  l10n,
                  state.saveError,
                  isNetwork: state.saveOffline,
                ),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = _isEditMode && !_hydrated && state.isLoadingInitial;
        final loadFailed = _isEditMode && !_hydrated && state.loadError != null;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              _isEditMode
                  ? l10n.battleEditorEditTitle
                  : l10n.battleEditorCreateTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          bottomNavigationBar: isLoading || loadFailed
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: state.isSaving ? null : _save,
                            child: AnimatedSize(
                              duration:
                                  AppMotion.resolve(context, AppMotion.fast),
                              curve: AppMotion.curve,
                              child: AppAnimatedSwitch(
                                duration: AppMotion.fast,
                                scaleBegin: 0.9,
                                child: state.isSaving
                                    ? SizedBox(
                                        key: const ValueKey<bool>(true),
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: theme.colorScheme.onPrimary,
                                        ),
                                      )
                                    : Text(
                                        _isEditMode
                                            ? l10n.battleEditorSaveSubmit
                                            : l10n.battleEditorCreateSubmit,
                                        key: const ValueKey<bool>(false),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
          body: SafeArea(
            child: _buildBody(context, state, l10n, theme, isLoading, loadFailed),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    BattlefieldEditorState state,
    AppLocalizations l10n,
    ThemeData theme,
    bool isLoading,
    bool loadFailed,
  ) {
    final Widget body;
    if (isLoading) {
      body = const AdaptiveContentContainer(
        key: ValueKey<String>('editor_loading'),
        maxWidth: 720,
        child: SkeletonListView(itemCount: 3, itemHeight: 112),
      );
    } else if (loadFailed) {
      if (state.loadOffline) {
        body = BattleOfflineView(
          key: const ValueKey<String>('editor_offline'),
          onRetry: () => context
              .read<BattlefieldEditorBloc>()
              .add(BattlefieldEditorLoadRequested(widget.battlefieldId!)),
        );
      } else {
        body = ErrorStateView(
          key: const ValueKey<String>('editor_error'),
          message: localizeBattleError(l10n, state.loadError),
          onRetry: () => context
              .read<BattlefieldEditorBloc>()
              .add(BattlefieldEditorLoadRequested(widget.battlefieldId!)),
        );
      }
    } else {
      final summaryText = [
        l10n.battleSecondsShort(_answerTimeSec),
        l10n.battleSecondsShort(_pickTimeSec),
        localizeBattleScoring(l10n, _scoringMode),
        _visibility == 'public'
            ? l10n.battleVisibilityPublic
            : l10n.battleVisibilityCode,
      ].join(' · ');
      final canAddQuestion =
          _questions.length < BattleLimits.maxBattlefieldQuestions;

      body = CustomScrollView(
        key: const ValueKey<String>('editor_content'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: AdaptiveContentContainer(
              maxWidth: 720,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _titleCtrl,
                    maxLength: BattleLimits.titleMaxChars,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.battleEditorTitleLabel,
                      hintText: l10n.battleEditorTitleHint,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descriptionCtrl,
                    maxLength: BattleLimits.descriptionMaxChars,
                    maxLines: 3,
                    minLines: 1,
                    decoration: InputDecoration(
                      labelText: l10n.battleEditorDescriptionLabel,
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InkWell(
                          onTap: () => setState(
                            () => _settingsExpanded = !_settingsExpanded,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.battleEditorSettingsTitle,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      AppAnimatedSwitch(
                                        duration: AppMotion.fast,
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: Text(
                                          summaryText,
                                          key: ValueKey<String>(summaryText),
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: 0.65),
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AnimatedRotation(
                                  turns: _settingsExpanded ? 0.5 : 0.0,
                                  duration: AppMotion.resolve(
                                    context,
                                    AppMotion.standard,
                                  ),
                                  curve: AppMotion.curve,
                                  child: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.68),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        AnimatedSize(
                          duration:
                              AppMotion.resolve(context, AppMotion.standard),
                          curve: AppMotion.curve,
                          alignment: Alignment.topCenter,
                          child: AnimatedCrossFade(
                            duration: AppMotion.resolve(
                              context,
                              AppMotion.stateSwitch,
                            ),
                            firstCurve: AppMotion.curve,
                            secondCurve: Curves.easeInCubic,
                            sizeCurve: AppMotion.curve,
                            crossFadeState: _settingsExpanded
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            firstChild: const SizedBox(
                              width: double.infinity,
                              height: 0,
                            ),
                            secondChild: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _OptionChipGroup<int>(
                                    label: l10n.battleEditorAnswerTimeLabel,
                                    options: BattleLimits.answerTimeOptions,
                                    selected: _answerTimeSec,
                                    labelBuilder: (v) =>
                                        l10n.battleSecondsShort(v),
                                    onSelected: (v) =>
                                        setState(() => _answerTimeSec = v),
                                  ),
                                  const SizedBox(height: 12),
                                  _OptionChipGroup<int>(
                                    label: l10n.battleEditorPickTimeLabel,
                                    options: BattleLimits.pickTimeOptions,
                                    selected: _pickTimeSec,
                                    labelBuilder: (v) =>
                                        l10n.battleSecondsShort(v),
                                    onSelected: (v) =>
                                        setState(() => _pickTimeSec = v),
                                  ),
                                  const SizedBox(height: 12),
                                  _OptionChipGroup<String>(
                                    label: l10n.battleEditorScoringLabel,
                                    options: BattleLimits.scoringModes,
                                    selected: _scoringMode,
                                    labelBuilder: (v) =>
                                        localizeBattleScoring(l10n, v),
                                    onSelected: (v) =>
                                        setState(() => _scoringMode = v),
                                  ),
                                  const SizedBox(height: 12),
                                  _OptionChipGroup<String>(
                                    label: l10n.battleEditorVisibilityLabel,
                                    options: BattleLimits.visibilityOptions,
                                    selected: _visibility,
                                    labelBuilder: (v) => v == 'public'
                                        ? l10n.battleVisibilityPublic
                                        : l10n.battleVisibilityCode,
                                    onSelected: (v) =>
                                        setState(() => _visibility = v),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _maxQuestionsCtrl,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: InputDecoration(
                                      labelText:
                                          l10n.battleEditorMaxQuestionsLabel,
                                      hintText:
                                          l10n.battleEditorMaxQuestionsHint,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AppAnimatedSwitch(
                        duration: AppMotion.fast,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          l10n.battleEditorQuestionsHeader(_questions.length),
                          key: ValueKey<int>(_questions.length),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: state.isSaving ? null : _openAiGenerator,
                        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                        label: Text(
                          l10n.battleAiGenerateButton,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.builder(
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                final draft = _questions[index];
                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 688),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _QuestionEditorCard(
                        key: ValueKey<String>(draft.localKey),
                        index: index,
                        draft: draft,
                        canRemoveQuestion: _questions.length >
                            BattleLimits.minBattlefieldQuestions,
                        onRemoveQuestion: () => _removeQuestion(index),
                        onDifficultyChanged: (diff) =>
                            setState(() => _questions[index].difficulty = diff),
                        onCorrectIndexChanged: (optIdx) => setState(
                          () => _questions[index].correctIndex = optIdx,
                        ),
                        onAddOption: () => _addOption(_questions[index]),
                        onRemoveOption: (optIdx) =>
                            _removeOption(_questions[index], optIdx),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: AdaptiveContentContainer(
              maxWidth: 720,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: AnimatedOpacity(
                opacity: canAddQuestion ? 1.0 : 0.45,
                duration: AppMotion.resolve(context, AppMotion.fast),
                curve: AppMotion.curve,
                child: OutlinedButton.icon(
                  onPressed:
                      _questions.length < BattleLimits.maxBattlefieldQuestions
                          ? _addQuestion
                          : null,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.battleEditorAddQuestion),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return AppAnimatedSwitch(alignment: Alignment.topCenter, child: body);
  }
}

class _OptionChipGroup<T> extends StatelessWidget {
  const _OptionChipGroup({
    required this.label,
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
  });

  final String label;
  final List<T> options;
  final T selected;
  final String Function(T value) labelBuilder;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final opt in options)
              ChoiceChip(
                label: Text(labelBuilder(opt)),
                selected: selected == opt,
                onSelected: (_) => onSelected(opt),
              ),
          ],
        ),
      ],
    );
  }
}

class _AnimatedSelectorPill extends StatelessWidget {
  const _AnimatedSelectorPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.resolve(context, AppMotion.fast),
          curve: AppMotion.curve,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? theme.colorScheme.primary.withValues(alpha: 0.14)
                : colors.surfaceMuted,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : colors.cardBorder.withValues(alpha: 0.7),
              width: selected ? 1.4 : 1.0,
            ),
          ),
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.resolve(context, AppMotion.fast),
            curve: AppMotion.curve,
            style: (theme.textTheme.labelMedium ?? const TextStyle()).copyWith(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.78),
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

class _QuestionEditorCard extends StatelessWidget {
  const _QuestionEditorCard({
    super.key,
    required this.index,
    required this.draft,
    required this.canRemoveQuestion,
    required this.onRemoveQuestion,
    required this.onDifficultyChanged,
    required this.onCorrectIndexChanged,
    required this.onAddOption,
    required this.onRemoveOption,
  });

  final int index;
  final _QuestionDraft draft;
  final bool canRemoveQuestion;
  final VoidCallback onRemoveQuestion;
  final ValueChanged<String> onDifficultyChanged;
  final ValueChanged<int> onCorrectIndexChanged;
  final VoidCallback onAddOption;
  final ValueChanged<int> onRemoveOption;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canRemoveOption = draft.optionCtrls.length > BattleLimits.minOptions;
    final canAddOption = draft.optionCtrls.length < BattleLimits.maxOptions;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: AnimatedSize(
          duration: AppMotion.resolve(context, AppMotion.standard),
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.battleEditorQuestionNumber(index + 1),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IgnorePointer(
                    ignoring: !canRemoveQuestion,
                    child: Semantics(
                      enabled: canRemoveQuestion,
                      child: AnimatedOpacity(
                        opacity: canRemoveQuestion ? 1.0 : 0.28,
                        duration: AppMotion.resolve(context, AppMotion.fast),
                        curve: AppMotion.curve,
                        child: IconButton(
                          tooltip: l10n.battleEditorRemoveQuestionTooltip,
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                          ),
                          onPressed: onRemoveQuestion,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: draft.textCtrl,
                maxLines: null,
                minLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.battleEditorQuestionTextLabel,
                ),
              ),
              _LiveLimitCounter(
                controller: draft.textCtrl,
                maxChars: BattleLimits.questionMaxChars,
                maxWords: BattleLimits.questionMaxWords,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: draft.pickerLabelCtrl,
                maxLines: 1,
                decoration: InputDecoration(
                  labelText: l10n.battleEditorPickerLabel,
                  hintText: l10n.battleEditorPickerLabelHint,
                ),
              ),
              _LiveLimitCounter(
                controller: draft.pickerLabelCtrl,
                maxChars: BattleLimits.pickerLabelMaxChars,
                maxWords: BattleLimits.pickerLabelMaxWords,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final diff in BattleLimits.questionDifficulties)
                    _AnimatedSelectorPill(
                      label: localizeBattleDifficulty(l10n, diff),
                      selected: draft.difficulty == diff,
                      onTap: () => onDifficultyChanged(diff),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              for (var optIdx = 0; optIdx < draft.optionCtrls.length; optIdx++) ...[
                Builder(
                  builder: (context) {
                    final isCorrect = draft.correctIndex == optIdx;
                    return AnimatedContainer(
                      duration: AppMotion.resolve(context, AppMotion.fast),
                      curve: AppMotion.curve,
                      padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? theme.colorScheme.primary.withValues(alpha: 0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isCorrect
                              ? theme.colorScheme.primary
                                  .withValues(alpha: 0.35)
                              : Colors.transparent,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton(
                            tooltip: l10n.battleEditorMarkCorrectTooltip,
                            onPressed: () => onCorrectIndexChanged(optIdx),
                            icon: AppAnimatedSwitch(
                              duration: AppMotion.quick,
                              scaleBegin: 0.85,
                              child: Icon(
                                isCorrect
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                key: ValueKey<bool>(isCorrect),
                                color: isCorrect
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface
                                        .withValues(alpha: 0.55),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextField(
                                  controller: draft.optionCtrls[optIdx],
                                  maxLines: null,
                                  minLines: 1,
                                  decoration: InputDecoration(
                                    labelText:
                                        l10n.battleEditorOptionLabel(optIdx + 1),
                                  ),
                                ),
                                _LiveLimitCounter(
                                  controller: draft.optionCtrls[optIdx],
                                  maxChars: BattleLimits.optionMaxChars,
                                  maxWords: BattleLimits.optionMaxWords,
                                ),
                              ],
                            ),
                          ),
                          IgnorePointer(
                            ignoring: !canRemoveOption,
                            child: Semantics(
                              enabled: canRemoveOption,
                              child: AnimatedOpacity(
                                opacity: canRemoveOption ? 1.0 : 0.28,
                                duration:
                                    AppMotion.resolve(context, AppMotion.fast),
                                curve: AppMotion.curve,
                                child: IconButton(
                                  tooltip: l10n.battleEditorRemoveOptionTooltip,
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 20,
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.6),
                                  ),
                                  onPressed: () => onRemoveOption(optIdx),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
              AnimatedSize(
                duration: AppMotion.resolve(context, AppMotion.fast),
                curve: AppMotion.curve,
                alignment: AlignmentDirectional.centerStart,
                child: AppAnimatedSwitch(
                  duration: AppMotion.fast,
                  alignment: AlignmentDirectional.centerStart,
                  child: canAddOption
                      ? Align(
                          key: const ValueKey<bool>(true),
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: onAddOption,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(l10n.battleEditorAddOption),
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey<bool>(false)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveLimitCounter extends StatelessWidget {
  const _LiveLimitCounter({
    required this.controller,
    required this.maxChars,
    required this.maxWords,
  });

  final TextEditingController controller;
  final int maxChars;
  final int maxWords;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final trimmed = value.text.trim();
        final chars = trimmed.length;
        final words = BattleLimits.countWords(trimmed);
        final isOver = chars > maxChars || words > maxWords;
        final isNear = !isOver &&
            (chars >= (maxChars * 0.85).ceil() ||
                words >= (maxWords * 0.85).ceil());
        final color = isOver
            ? theme.colorScheme.error
            : (isNear
                ? colors.warningAmber
                : theme.colorScheme.onSurface.withValues(alpha: 0.56));
        final fontWeight = isOver
            ? FontWeight.w700
            : (isNear ? FontWeight.w600 : FontWeight.w400);

        return Padding(
          padding: const EdgeInsets.only(top: 4, right: 4),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AnimatedDefaultTextStyle(
              duration: AppMotion.resolve(context, AppMotion.fast),
              curve: AppMotion.curve,
              style: (theme.textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: color,
                fontWeight: fontWeight,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              child: Text(
                l10n.battleCounterCharsWords(chars, maxChars, words, maxWords),
              ),
            ),
          ),
        );
      },
    );
  }
}
