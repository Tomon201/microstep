import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/battle_entities.dart';
import '../bloc/battlefield_editor/battlefield_editor_bloc.dart';
import '../bloc/battlefield_editor/battlefield_editor_event.dart';
import '../bloc/battlefield_editor/battlefield_editor_state.dart';
import 'battle_error_localizer.dart';

/// Opens the paid one-shot AI battle questions generator bottom sheet.
/// Never auto-starts generation; requires explicit tap on the priced button.
Future<GenerateBattleQuestionsResultEntity?> showBattleAiGeneratorSheet({
  required BuildContext context,
  required BattlefieldEditorBloc editorBloc,
  required String initialTopic,
  String? initialDescription,
}) {
  editorBloc.add(const BattlefieldEditorAiErrorCleared());
  if (editorBloc.state.aiConfig == null &&
      !editorBloc.state.isLoadingAiConfig) {
    editorBloc.add(const BattlefieldEditorAiConfigRequested());
  }

  return showModalBottomSheet<GenerateBattleQuestionsResultEntity>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetCtx) => BlocProvider<BattlefieldEditorBloc>.value(
      value: editorBloc,
      child: _BattleAiSheetContent(
        initialTopic: initialTopic,
        initialDescription: initialDescription,
      ),
    ),
  );
}

class _BattleAiSheetContent extends StatefulWidget {
  const _BattleAiSheetContent({
    required this.initialTopic,
    this.initialDescription,
  });

  final String initialTopic;
  final String? initialDescription;

  @override
  State<_BattleAiSheetContent> createState() => _BattleAiSheetContentState();
}

class _BattleAiSheetContentState extends State<_BattleAiSheetContent> {
  late final TextEditingController _topicCtrl;
  late final TextEditingController _descCtrl;
  int _questionCount = BattleLimits.aiDefaultQuestions;
  int _optionsCount = BattleLimits.maxOptions;
  String _difficulty = 'mixed';
  int _initialAiRevision = 0;

  @override
  void initState() {
    super.initState();
    final safeTopic = widget.initialTopic.trim();
    final clippedTopic = safeTopic.length > BattleLimits.aiTopicMaxChars
        ? safeTopic.substring(0, BattleLimits.aiTopicMaxChars)
        : safeTopic;
    final safeDesc = widget.initialDescription?.trim() ?? '';
    final clippedDesc = safeDesc.length > BattleLimits.aiDescriptionMaxChars
        ? safeDesc.substring(0, BattleLimits.aiDescriptionMaxChars)
        : safeDesc;

    _topicCtrl = TextEditingController(text: clippedTopic);
    _descCtrl = TextEditingController(text: clippedDesc);
    _topicCtrl.addListener(_onTopicChanged);
    _initialAiRevision = context.read<BattlefieldEditorBloc>().state.aiRevision;

    final cfg = context.read<BattlefieldEditorBloc>().state.aiConfig;
    if (cfg != null) {
      _questionCount = cfg.defaultQuestions.clamp(
        cfg.minQuestions,
        cfg.maxQuestions,
      );
      _optionsCount = cfg.defaultOptions.clamp(cfg.minOptions, cfg.maxOptions);
    }
  }

  void _onTopicChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _topicCtrl.removeListener(_onTopicChanged);
    _topicCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit(BattleAiConfigEntity config, String languageCode) {
    final topic = _topicCtrl.text.trim();
    if (topic.length < config.topicMinLength ||
        topic.length > config.topicMaxLength) {
      return;
    }
    FocusScope.of(context).unfocus();
    final supportedLang = config.supportedLanguages.contains(languageCode)
        ? languageCode
        : 'ru';
    final desc = _descCtrl.text.trim();
    context.read<BattlefieldEditorBloc>().add(
          BattlefieldEditorAiGenerateRequested(
            GenerateBattleQuestionsInput(
              topic: topic,
              description: desc.isEmpty ? null : desc,
              questionCount: _questionCount,
              optionsCount: _optionsCount,
              difficulty: _difficulty,
              language: supportedLang,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final localeCode = Localizations.localeOf(context).languageCode;

    int? balance;
    try {
      balance = context.watch<AuthBloc>().state.user?.coinsBalance;
    } catch (_) {
      balance = null;
    }

    return BlocConsumer<BattlefieldEditorBloc, BattlefieldEditorState>(
      listenWhen: (prev, curr) => prev.aiRevision != curr.aiRevision,
      listener: (ctx, state) {
        if (state.aiRevision > _initialAiRevision &&
            state.lastAiResult != null &&
            state.aiError == null) {
          Navigator.of(ctx).pop(state.lastAiResult);
        }
      },
      builder: (context, state) {
        final config = state.aiConfig;
        final isBusy = state.isGeneratingAi;
        final topicLen = _topicCtrl.text.trim().length;
        final minTopic = config?.topicMinLength ?? BattleLimits.aiTopicMinChars;
        final maxTopic = config?.topicMaxLength ?? BattleLimits.aiTopicMaxChars;
        final maxDesc =
            config?.descriptionMaxLength ?? BattleLimits.aiDescriptionMaxChars;
        final topicValid = topicLen >= minTopic && topicLen <= maxTopic;
        final canSubmit = config != null &&
            config.available &&
            topicValid &&
            !isBusy &&
            !state.isLoadingAiConfig;

        final minQ = config?.minQuestions ?? BattleLimits.aiMinQuestions;
        final maxQ = config?.maxQuestions ?? BattleLimits.aiMaxQuestions;
        final safeQ = _questionCount.clamp(minQ, maxQ);
        final minOpts = config?.minOptions ?? BattleLimits.minOptions;
        final maxOpts = config?.maxOptions ?? BattleLimits.maxOptions;
        final safeOpts = _optionsCount.clamp(minOpts, maxOpts);
        final difficulties =
            config?.supportedDifficulties ?? BattleLimits.aiDifficulties;

        return PopScope(
          canPop: !isBusy,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragDown: isBusy ? (_) {} : null,
            onVerticalDragStart: isBusy ? (_) {} : null,
            onVerticalDragUpdate: isBusy ? (_) {} : null,
            onVerticalDragEnd: isBusy ? (_) {} : null,
            child: Padding(
              padding: EdgeInsets.only(bottom: viewInsets),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.battleAiSheetTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (balance != null) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            flex: 0,
                            child: Text(
                              l10n.battleAiBalanceLabel(balance),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 4),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip:
                              MaterialLocalizations.of(context).closeButtonTooltip,
                          onPressed: isBusy
                              ? null
                              : () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                const SizedBox(height: 16),
                AnimatedSize(
                  duration: AppMotion.resolve(context, AppMotion.standard),
                  curve: AppMotion.curve,
                  alignment: Alignment.topCenter,
                  child: AppAnimatedSwitch(
                    alignment: Alignment.topCenter,
                    duration: AppMotion.stateSwitch,
                    child: (state.isLoadingAiConfig && config == null)
                        ? const KeyedSubtree(
                            key: ValueKey<String>('ai_config_loading'),
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 28),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                          )
                        : (state.aiConfigError != null && config == null)
                            ? Column(
                                key: const ValueKey<String>('ai_config_error'),
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    localizeBattleError(
                                      l10n,
                                      state.aiConfigError,
                                      isNetwork: state.aiConfigOffline,
                                    ),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.error,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton.icon(
                                    onPressed: () => context
                                        .read<BattlefieldEditorBloc>()
                                        .add(
                                          const BattlefieldEditorAiConfigRequested(),
                                        ),
                                    icon: const Icon(Icons.refresh_rounded),
                                    label: Text(l10n.retryAction),
                                  ),
                                ],
                              )
                            : config != null
                                ? Column(
                                    key: const ValueKey<String>('ai_form'),
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      TextField(
                                        controller: _topicCtrl,
                                        enabled: !isBusy,
                                        maxLength: maxTopic,
                                        textInputAction: TextInputAction.next,
                                        decoration: InputDecoration(
                                          labelText: l10n.battleAiTopicLabel,
                                          hintText: l10n.battleAiTopicHint,
                                          errorText: topicLen > 0 &&
                                                  topicLen < minTopic
                                              ? l10n.battleErrAiTopicTooShort
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      TextField(
                                        controller: _descCtrl,
                                        enabled: !isBusy,
                                        maxLength: maxDesc,
                                        maxLines: 2,
                                        minLines: 1,
                                        textInputAction: TextInputAction.done,
                                        decoration: InputDecoration(
                                          labelText: l10n.battleAiDescLabel,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: AppAnimatedSwitch(
                                              duration: AppMotion.quick,
                                              alignment: AlignmentDirectional
                                                  .centerStart,
                                              child: Text(
                                                l10n.battleAiQuestionCountLabel(
                                                  safeQ,
                                                ),
                                                key: ValueKey<int>(safeQ),
                                                style: theme
                                                    .textTheme.labelLarge
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  fontFeatures: const [
                                                    FontFeature
                                                        .tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Slider(
                                        value: safeQ.toDouble(),
                                        min: minQ.toDouble(),
                                        max: maxQ.toDouble(),
                                        divisions: (maxQ - minQ).clamp(1, 20),
                                        label: '$safeQ',
                                        onChanged: isBusy
                                            ? null
                                            : (v) => setState(
                                                  () => _questionCount =
                                                      v.round(),
                                                ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        l10n.battleAiOptionsCountLabel,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          for (var opt = minOpts;
                                              opt <= maxOpts;
                                              opt++)
                                            ChoiceChip(
                                              label: Text('$opt'),
                                              selected: safeOpts == opt,
                                              onSelected: isBusy
                                                  ? null
                                                  : (_) => setState(
                                                        () =>
                                                            _optionsCount = opt,
                                                      ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        l10n.battleAiDifficultyLabel,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          for (final diff in difficulties)
                                            ChoiceChip(
                                              label: Text(
                                                localizeBattleDifficulty(
                                                  l10n,
                                                  diff,
                                                ),
                                              ),
                                              selected: _difficulty == diff,
                                              onSelected: isBusy
                                                  ? null
                                                  : (_) => setState(
                                                        () =>
                                                            _difficulty = diff,
                                                      ),
                                            ),
                                        ],
                                      ),
                                      AnimatedSize(
                                        duration: AppMotion.resolve(
                                          context,
                                          AppMotion.fast,
                                        ),
                                        curve: AppMotion.curve,
                                        alignment: Alignment.topCenter,
                                        child: AppAnimatedSwitch(
                                          duration: AppMotion.fast,
                                          alignment: Alignment.topCenter,
                                          child: state.aiError != null
                                              ? Padding(
                                                  key: ValueKey<String>(
                                                    state.aiError!,
                                                  ),
                                                  padding:
                                                      const EdgeInsets.only(
                                                    top: 14,
                                                  ),
                                                  child: Container(
                                                    width: double.infinity,
                                                    padding:
                                                        const EdgeInsets.all(
                                                      12,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: theme
                                                          .colorScheme.error
                                                          .withValues(
                                                        alpha: 0.08,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        12,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      localizeBattleError(
                                                        l10n,
                                                        state.aiError,
                                                        isNetwork:
                                                            state.aiErrorOffline,
                                                      ),
                                                      style: theme
                                                          .textTheme.bodySmall
                                                          ?.copyWith(
                                                        color: theme
                                                            .colorScheme.error,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              : (!config.available
                                                  ? Padding(
                                                      key: const ValueKey<
                                                          String>(
                                                        'ai_unavail',
                                                      ),
                                                      padding:
                                                          const EdgeInsets.only(
                                                        top: 14,
                                                      ),
                                                      child: Text(
                                                        l10n
                                                            .battleErrAiUnavailable,
                                                        style: theme
                                                            .textTheme.bodySmall
                                                            ?.copyWith(
                                                          color: theme
                                                              .colorScheme
                                                              .error,
                                                        ),
                                                      ),
                                                    )
                                                  : const SizedBox.shrink(
                                                      key: ValueKey<String>(
                                                        'ai_ok',
                                                      ),
                                                    )),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      AnimatedOpacity(
                                        opacity: (canSubmit || isBusy)
                                            ? 1.0
                                            : 0.62,
                                        duration: AppMotion.resolve(
                                          context,
                                          AppMotion.fast,
                                        ),
                                        curve: AppMotion.curve,
                                        child: FilledButton(
                                          onPressed: canSubmit
                                              ? () =>
                                                  _submit(config, localeCode)
                                              : null,
                                          child: AnimatedSize(
                                            duration: AppMotion.resolve(
                                              context,
                                              AppMotion.fast,
                                            ),
                                            curve: AppMotion.curve,
                                            child: AppAnimatedSwitch(
                                              duration: AppMotion.fast,
                                              scaleBegin: 0.92,
                                              child: isBusy
                                                  ? Row(
                                                      key: const ValueKey<
                                                          String>(
                                                        'ai_btn_busy',
                                                      ),
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        SizedBox(
                                                          width: 18,
                                                          height: 18,
                                                          child:
                                                              CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                            color: theme
                                                                .colorScheme
                                                                .onPrimary,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 10,
                                                        ),
                                                        Flexible(
                                                          child: Text(
                                                            l10n
                                                                .battleAiGeneratingLabel,
                                                            maxLines: 1,
                                                            overflow: TextOverflow
                                                                .ellipsis,
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : Row(
                                                      key: ValueKey<String>(
                                                        'ai_btn_cost_${config.cost}',
                                                      ),
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Flexible(
                                                          child: Text(
                                                            l10n
                                                                .battleAiConfirmButton(
                                                              config.cost,
                                                            ),
                                                            maxLines: 1,
                                                            overflow: TextOverflow
                                                                .ellipsis,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 6,
                                                        ),
                                                        Icon(
                                                          Icons
                                                              .monetization_on_rounded,
                                                          size: 17,
                                                          color: canSubmit
                                                              ? colors
                                                                  .warningAmber
                                                              : theme
                                                                  .colorScheme
                                                                  .onSurface
                                                                  .withValues(
                                                                  alpha: 0.38,
                                                                ),
                                                        ),
                                                      ],
                                                    ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : const SizedBox.shrink(
                                    key: ValueKey<String>('ai_empty'),
                                  ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
        );
      },
    );
  }
}
