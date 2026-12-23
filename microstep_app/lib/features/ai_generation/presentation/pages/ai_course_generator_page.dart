import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/course_categories.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/media/device_media_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../courses/presentation/pages/course_detail_page.dart';
import '../../../profile/presentation/pages/wallet_page.dart';
import '../bloc/ai_course_bloc.dart';
import '../bloc/ai_course_event.dart';
import '../bloc/ai_course_state.dart';

/// AI Course Generator: topic, category, level, learning goals, language,
/// lessons count and coin cost (with balance check) + staged loading card.
/// On success it replaces itself with the freshly created course.
class AiCourseGeneratorPage extends StatelessWidget {
  const AiCourseGeneratorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AiCourseBloc>(
      create: (_) => sl<AiCourseBloc>()..add(const AiCourseConfigRequested()),
      child: const _AiCourseGeneratorView(),
    );
  }
}

class _AiCourseGeneratorView extends StatefulWidget {
  const _AiCourseGeneratorView();

  @override
  State<_AiCourseGeneratorView> createState() => _AiCourseGeneratorViewState();
}

class _AiCourseGeneratorViewState extends State<_AiCourseGeneratorView> {
  final _topicCtrl = TextEditingController();
  final _extraPromptCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  String _category = CourseCategories.programming;
  String _difficulty = 'beginner';
  String _language = 'ru';
  double _lessonsCount = 5;
  final Set<String> _goals = {'understand_topic'};
  PickedTextDocument? _file;
  bool _extraExpanded = false;

  @override
  void initState() {
    super.initState();
    _topicCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _topicCtrl.dispose();
    _extraPromptCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  bool get _topicValid => _topicCtrl.text.trim().length >= 2;

  void _submit(BuildContext context) {
    if (!_topicValid) return;
    FocusScope.of(context).unfocus();
    context.read<AiCourseBloc>().add(
          AiCourseGenerationRequested(
            topic: _topicCtrl.text.trim(),
            coinsBalance: context.read<AuthBloc>().state.user?.coinsBalance ?? 0,
            category: _category,
            difficulty: _difficulty,
            language: _language,
            lessonsCount: _lessonsCount.round(),
            learningGoals: _goals.toList(),
            extraPrompt: _extraPromptCtrl.text.trim(),
            fileBytes: _file?.bytes,
            fileName: _file?.fileName,
          ),
        );
  }

  Future<void> _pickFile() async {
    final doc = await sl<DeviceMediaPicker>().pickTextDocument();
    if (doc != null && mounted) setState(() => _file = doc);
  }

  void _onStateChanged(BuildContext context, AiCourseState state) {
    final balance = state.remainingCoinsBalance;
    if (balance != null) {
      context
          .read<AuthBloc>()
          .add(AuthUserSnapshotUpdated(coinsBalance: balance));
    }
    if (state.status == AiCourseStatus.success && state.createdCourse != null) {
      Navigator.of(context).pushReplacement<void, bool>(
        AppPageRoute(
          builder: (_) => CourseDetailPage(courseId: state.createdCourse!.id),
        ),
        result: true,
      );
    } else if (state.isBusy && _scrollCtrl.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollCtrl.hasClients) return;
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final balanceForAppBar =
        context.watch<AuthBloc>().state.user?.coinsBalance ?? 0;

    return BlocConsumer<AiCourseBloc, AiCourseState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.remainingCoinsBalance != curr.remainingCoinsBalance,
      listener: _onStateChanged,
      builder: (context, state) {
        final balance = balanceForAppBar;
        final cost = state.config.costCoins;
        final canAfford = balance >= cost;
        final busy = state.isBusy;
        final lessons = _lessonsCount.round();

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.aiCourseTitle),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: CoinsBadgePill(
                  balance: balance,
                  onTap: () => Navigator.of(context).push(
                    AppPageRoute(builder: (_) => const WalletPage()),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  top: BorderSide(color: context.microstepColors.cardBorder),
                ),
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: SizedBox(
                    width: double.infinity,
                    child: canAfford
                        ? FilledButton.icon(
                            onPressed: (_topicValid && !busy)
                                ? () => _submit(context)
                                : null,
                            icon: const Icon(Icons.auto_awesome_rounded),
                            label: Text('${l10n.aiGenerateButton} · ₸$cost'),
                          )
                        : FilledButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              AppPageRoute(builder: (_) => const WalletPage()),
                            ),
                            icon: const Icon(Icons.toll_rounded),
                            label: Text(l10n.aiGenTopUpAction),
                          ),
                  ),
                ),
              ),
            ),
          ),
          body: SingleChildScrollView(
            controller: _scrollCtrl,
            child: AdaptiveContentContainer(
              maxWidth: 720,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AbsorbPointer(
                    absorbing: busy,
                    child: AnimatedOpacity(
                      duration: AppMotion.resolve(context, AppMotion.standard),
                      opacity: busy ? 0.55 : 1.0,
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Hero(subtitle: l10n.aiGenHeroSubtitle),
                      const SizedBox(height: 20),
                      _SectionLabel(l10n.aiTopicLabel),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _topicCtrl,
                        maxLength: 300,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: l10n.aiTopicHint,
                          counterText: '',
                          suffixIcon: _topicCtrl.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: _topicCtrl.clear,
                                ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _SectionLabel(l10n.courseCategoryLabel),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in CourseCategories.all)
                            ChoiceChip(
                              avatar: Icon(CourseCategories.icon(c), size: 18),
                              label: Text(CourseCategories.label(l10n, c)),
                              selected: _category == c,
                              onSelected: (_) => setState(() => _category = c),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _SectionLabel(l10n.courseDifficultyLabel),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _DifficultyCard(
                              icon: Icons.eco_outlined,
                              label: l10n.difficultyBeginner,
                              selected: _difficulty == 'beginner',
                              onTap: () =>
                                  setState(() => _difficulty = 'beginner'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _DifficultyCard(
                              icon: Icons.bar_chart_rounded,
                              label: l10n.difficultyIntermediate,
                              selected: _difficulty == 'intermediate',
                              onTap: () =>
                                  setState(() => _difficulty = 'intermediate'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _DifficultyCard(
                              icon: Icons.workspace_premium_outlined,
                              label: l10n.difficultyAdvanced,
                              selected: _difficulty == 'advanced',
                              onTap: () =>
                                  setState(() => _difficulty = 'advanced'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(child: _SectionLabel(l10n.aiGenGoalsLabel)),
                          Text(
                            l10n.aiGenGoalsMultiHint,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final g in state.config.learningGoals)
                            FilterChip(
                              label: Text(_goalLabel(l10n, g)),
                              selected: _goals.contains(g),
                              onSelected: (on) => setState(
                                () => on ? _goals.add(g) : _goals.remove(g),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _SectionLabel(l10n.aiLanguageLabel),
                      const SizedBox(height: 8),
                      MicrostepSegmentedBar<String>(
                        selectedValue: _language,
                        options: const [
                          MicrostepSegmentOption(value: 'ru', label: 'RU'),
                          MicrostepSegmentOption(value: 'kk', label: 'KK'),
                          MicrostepSegmentOption(value: 'en', label: 'EN'),
                        ],
                        onChanged: (lang) => setState(() => _language = lang),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _SectionLabel(l10n.aiLessonsCountLabel),
                          ),
                          AnimatedSwitcher(
                            duration: AppMotion.resolve(context, AppMotion.fast),
                            child: Text(
                              l10n.commonLessonsCount(lessons),
                              key: ValueKey<int>(lessons),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _lessonsCount,
                        min: state.config.minLessonsCount.toDouble(),
                        max: state.config.maxLessonsCount.toDouble(),
                        divisions: state.config.maxLessonsCount -
                            state.config.minLessonsCount,
                        label: '$lessons',
                        onChanged: (v) => setState(() => _lessonsCount = v),
                      ),
                      _InfoBar(
                        durationValue:
                            '≈ ${lessons * 5} ${l10n.commonMinutesShort}',
                        formatValue: l10n.aiGenFormatValue(lessons),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            InkWell(
                              onTap: () => setState(
                                () => _extraExpanded = !_extraExpanded,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        l10n.aiGenExtraSection,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    AnimatedRotation(
                                      turns: _extraExpanded ? 0.5 : 0.0,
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
                            AppCollapsibleSection(
                              expanded: _extraExpanded,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  0,
                                  14,
                                  12,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    TextField(
                                      controller: _extraPromptCtrl,
                                      maxLines: 3,
                                      maxLength: 3000,
                                      decoration: InputDecoration(
                                        labelText: l10n.aiExtraPromptLabel,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      child: AnimatedSwitcher(
                                        duration: AppMotion.resolve(
                                          context,
                                          AppMotion.standard,
                                        ),
                                        switchInCurve: AppMotion.curve,
                                        child: _file == null
                                            ? OutlinedButton.icon(
                                                key: const ValueKey('attach_btn'),
                                                onPressed: _pickFile,
                                                icon: const Icon(
                                                  Icons.attach_file,
                                                ),
                                                label: Text(
                                                  l10n.aiGenAttachFile,
                                                ),
                                              )
                                            : InputChip(
                                                key: ValueKey(_file!.fileName),
                                                avatar: const Icon(
                                                  Icons.description_outlined,
                                                ),
                                                label: Text(_file!.fileName),
                                                onDeleted: () => setState(
                                                  () => _file = null,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      _CostCard(
                        cost: cost,
                        balance: balance,
                        canAfford: canAfford,
                        onTopUp: () => Navigator.of(context).push(
                          AppPageRoute(builder: (_) => const WalletPage()),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.aiGenPrivateNote,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color:
                              theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: AppMotion.resolve(context, AppMotion.standard),
                    curve: AppMotion.curve,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: AppMotion.resolve(context, AppMotion.standard),
                      child: busy
                          ? Padding(
                              key: const ValueKey('ai_busy'),
                              padding: const EdgeInsets.only(top: 16),
                              child: _GeneratingCard(state: state),
                            )
                          : state.status == AiCourseStatus.error
                              ? Padding(
                                  key: const ValueKey('ai_err'),
                                  padding: const EdgeInsets.only(top: 16),
                                  child: _ErrorCard(
                                    state: state,
                                    onRetryGenerate: () => _submit(context),
                                  ),
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey('ai_idle'),
                                ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _goalLabel(AppLocalizations l10n, String goal) {
    switch (goal) {
      case 'understand_topic':
        return l10n.aiGoalUnderstandTopic;
      case 'practice':
        return l10n.aiGoalPractice;
      case 'exam_prep':
        return l10n.aiGoalExamPrep;
      case 'vocabulary':
        return l10n.aiGoalVocabulary;
      default:
        return goal;
    }
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.subtitle});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.aiCourseTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Icon(
          Icons.auto_awesome_rounded,
          size: 32,
          color: theme.colorScheme.primary,
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
    );
  }
}

class _InfoBar extends StatelessWidget {
  const _InfoBar({required this.durationValue, required this.formatValue});

  final String durationValue;
  final String formatValue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    Widget cell(IconData icon, String label, String value) => Expanded(
          child: Row(
            children: [
              Icon(icon, size: 22, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.6),
                      ),
                    ),
                    Text(
                      value,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          cell(
            Icons.schedule_rounded,
            l10n.aiGenDurationLabel,
            durationValue,
          ),
          Container(width: 1, height: 36, color: colors.cardBorder),
          const SizedBox(width: 12),
          cell(Icons.layers_outlined, l10n.aiGenFormatLabel, formatValue),
        ],
      ),
    );
  }
}

class _CostCard extends StatelessWidget {
  const _CostCard({
    required this.cost,
    required this.balance,
    required this.canAfford,
    required this.onTopUp,
  });

  final int cost;
  final int balance;
  final bool canAfford;
  final VoidCallback onTopUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final accent = canAfford ? colors.warningAmber : theme.colorScheme.error;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.toll_rounded, color: accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.aiGenCostLabel,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              Text(
                '₸$cost',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const SizedBox(width: 34),
              Expanded(
                child: Text(
                  '${l10n.aiGenBalanceLabel}: ₸$balance',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
          if (!canAfford) ...[
            const SizedBox(height: 8),
            Text(
              l10n.aiGenInsufficientCoins(cost, balance),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: onTopUp,
                child: Text(l10n.aiGenTopUpAction),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GeneratingCard extends StatelessWidget {
  const _GeneratingCard({required this.state});

  final AiCourseState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final steps = [
      l10n.aiGenStepAnalyze,
      l10n.aiGenStepStructure,
      l10n.aiGenStepMaterials,
      l10n.aiGenStepQuiz,
    ];
    final percent = (state.progress * 100).round();

    return Material(
      elevation: 6,
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 26,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.aiGenGeneratingTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        l10n.aiGenGeneratingSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: state.progress,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$percent%',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < steps.length; i++)
              _StepRow(
                label: steps[i],
                done: i < state.currentStepIndex ||
                    state.status == AiCourseStatus.saving,
                active: i == state.currentStepIndex &&
                    state.status == AiCourseStatus.generating,
              ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.done,
    required this.active,
  });

  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    Widget leading;
    if (done) {
      leading = Icon(Icons.check_circle_rounded, size: 22, color: primary);
    } else if (active) {
      leading = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: primary),
      );
    } else {
      leading = Icon(
        Icons.radio_button_unchecked,
        size: 22,
        color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(width: 24, height: 24, child: Center(child: leading)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                color: (done || active)
                    ? null
                    : theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.state, required this.onRetryGenerate});

  final AiCourseState state;
  final VoidCallback onRetryGenerate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bloc = context.read<AiCourseBloc>();
    final isSave = state.errorKind == AiCourseErrorKind.save;
    final isCoins = state.errorKind == AiCourseErrorKind.insufficientCoins;

    final message = isCoins
        ? l10n.aiGenInsufficientCoins(
            state.config.costCoins,
            context.read<AuthBloc>().state.user?.coinsBalance ?? 0,
          )
        : isSave
            ? l10n.aiGenSaveErrorHint
            : (state.errorMessage ?? l10n.errorAiInvalidResponse);

    return Material(
      elevation: 6,
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.error_outline_rounded, color: theme.colorScheme.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.aiGenErrorTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => bloc.add(const AiCourseErrorDismissed()),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(message, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            if (isCoins)
              FilledButton(
                onPressed: () {
                  bloc.add(const AiCourseErrorDismissed());
                  Navigator.of(context).push(
                    AppPageRoute(builder: (_) => const WalletPage()),
                  );
                },
                child: Text(l10n.aiGenTopUpAction),
              )
            else
              FilledButton.icon(
                onPressed: isSave
                    ? () => bloc.add(const AiCourseSaveRetryRequested())
                    : () {
                        bloc.add(const AiCourseErrorDismissed());
                        onRetryGenerate();
                      },
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.retryAction),
              ),
          ],
        ),
      ),
    );
  }
}

class _DifficultyCard extends StatelessWidget {
  const _DifficultyCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return PressableScale(
      enableHaptics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.resolve(context, AppMotion.fast),
          curve: AppMotion.curve,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: selected
                ? theme.colorScheme.primary.withValues(alpha: 0.12)
                : colors.surfaceMuted,
            borderRadius: BorderRadius.circular(16),
            border: selected
                ? Border.all(color: theme.colorScheme.primary, width: 1.8)
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 22,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: selected ? theme.colorScheme.primary : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
