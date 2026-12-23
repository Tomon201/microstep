import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/confetti_celebration_widget.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../courses/presentation/widgets/lesson_quiz_task_widgets.dart';
import '../../../courses/presentation/widgets/lesson_step_progress_bar.dart';
import '../../domain/entities/mistake_entities.dart';
import '../bloc/mistakes_workout_bloc.dart';
import '../bloc/mistakes_workout_event.dart';
import '../bloc/mistakes_workout_state.dart';

/// «Работа над ошибками» (`MistakesWorkoutPage`):
/// - Fast 2-minute workout over unresolved mistakes from lesson tasks & flashcards.
/// - Supports multiple-choice radio cards + free-response with auto-check and
///   self-check fallback («Показать эталонный ответ» -> «Я ответил верно» / «Была ошибка»).
/// - Pops remaining unresolved mistakes count so Home `pendingMistakesCount` updates immediately.
class MistakesWorkoutPage extends StatelessWidget {
  const MistakesWorkoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MistakesWorkoutBloc>(
      create: (_) =>
          sl<MistakesWorkoutBloc>()..add(const MistakesWorkoutRequested()),
      child: const _MistakesWorkoutView(),
    );
  }
}

class _MistakesWorkoutView extends StatefulWidget {
  const _MistakesWorkoutView();

  @override
  State<_MistakesWorkoutView> createState() => _MistakesWorkoutViewState();
}

class _MistakesWorkoutViewState extends State<_MistakesWorkoutView> {
  final _answerCtrl = TextEditingController();
  String? _selectedOption;
  bool _isReferenceRevealed = false;
  int? _completedRemainingCount;
  int _wrongShakeTrigger = 0;
  bool _wasChecked = false;

  @override
  void dispose() {
    _answerCtrl.dispose();
    super.dispose();
  }

  void _resetItemInputs() {
    _answerCtrl.clear();
    _selectedOption = null;
    _isReferenceRevealed = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<MistakesWorkoutBloc, MistakesWorkoutState>(
      listener: (context, state) {
        if (state is MistakesWorkoutActive) {
          final isNewlyWrong = state.isAnswerChecked &&
              !_wasChecked &&
              state.isLastCorrect == false;
          _wasChecked = state.isAnswerChecked;
          if (isNewlyWrong) {
            setState(() => _wrongShakeTrigger++);
          }
        } else {
          _wasChecked = false;
        }
        if (state is MistakesWorkoutCompleted) {
          _completedRemainingCount = state.result.remainingUnresolved;
          context.read<AuthBloc>().add(
                AuthUserSnapshotUpdated(
                  xpTotal: state.result.newXpTotal,
                  coinsBalance: state.result.coinsBalance,
                  currentStreak: state.result.currentStreak,
                ),
              );
        } else if (state is MistakesWorkoutEmpty) {
          _completedRemainingCount = 0;
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: _completedRemainingCount == null,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && mounted) {
              Navigator.of(context).pop(_completedRemainingCount);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: l10n.commonCancel,
                icon: const Icon(Icons.close_rounded),
                onPressed: () =>
                    Navigator.of(context).pop(_completedRemainingCount),
              ),
              title: Text(l10n.mistakesWorkoutTitle),
            ),
            body: _buildBody(context, state),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, MistakesWorkoutState state) {
    final l10n = AppLocalizations.of(context);

    if (state is MistakesWorkoutLoading) {
      return const AdaptiveContentContainer(
        maxWidth: 700,
        child: SkeletonListView(itemCount: 3),
      );
    }
    if (state is MistakesWorkoutEmpty) {
      return EmptyStateView(
        icon: Icons.verified_outlined,
        title: l10n.mistakesEmptyTitle,
        subtitle: l10n.mistakesEmptySubtitle,
        ctaLabel: l10n.commonDone,
        onCtaPressed: () => Navigator.of(context).pop(0),
      );
    }
    if (state is MistakesWorkoutError) {
      return ErrorStateView(
        message: state.message,
        onRetry: () => context
            .read<MistakesWorkoutBloc>()
            .add(const MistakesWorkoutRequested()),
      );
    }
    if (state is MistakesWorkoutCompleted) {
      return _buildCompleted(context, state.result);
    }
    if (state is! MistakesWorkoutActive) return const SizedBox.shrink();
    final item = state.currentMistake;
    if (item == null) return const SizedBox.shrink();

    final total = state.queue.items.length;
    final current = state.currentIndex + 1;

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 700,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Chip(
                  label: Text(
                    item.sourceType == MistakeSourceType.lessonQuiz
                        ? l10n.mistakesSourceLesson
                        : l10n.mistakesSourceFlashcard,
                  ),
                ),
                if (item.wrongCount > 1) ...[
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(l10n.mistakesRepeatCountBadge(item.wrongCount)),
                  ),
                ],
                const Spacer(),
                Text(
                  l10n.mistakesEstimatedTime(
                    state.queue.estimatedMinutes,
                    total - state.currentIndex,
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 10),
            LessonStepProgressBar(currentStep: current, totalSteps: total),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: AppMotion.resolve(context, AppMotion.pageTransition),
              switchInCurve: AppMotion.curve,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.03, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey('mistake_${item.id}_${state.currentIndex}'),
                child: ShakeWidget(
                  trigger: _wrongShakeTrigger,
                  child: _buildMistakeCard(context, state, item),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMistakeCard(
    BuildContext context,
    MistakesWorkoutActive state,
    MistakeItemEntity item,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.prompt,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (item.userAnswer.trim().isNotEmpty &&
                    !state.isAnswerChecked) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.mistakesPreviousAnswerLabel(item.userAnswer.trim()),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (item.hasMultipleChoiceOptions) ...[
          ...item.options.map((opt) {
            final isChecked = state.isAnswerChecked;
            final isSelected = _selectedOption == opt;
            final isCorrectOption = item.checkAnswer(opt);

            final isDimmed = isChecked && !isCorrectOption && !isSelected;
            Color bg = colors.surfaceMuted;
            Color? border;
            Color textColor = theme.colorScheme.onSurface;
            Widget? trailing;
            if (isChecked && isCorrectOption) {
              bg = colors.success.withValues(alpha: 0.12);
              border = colors.success;
              textColor = colors.success;
              trailing = Icon(
                Icons.check_circle,
                key: const ValueKey<String>('mk_correct'),
                color: colors.success,
              );
            } else if (isChecked && isSelected && !isCorrectOption) {
              bg = theme.colorScheme.error.withValues(alpha: 0.12);
              border = theme.colorScheme.error;
              textColor = theme.colorScheme.error;
              trailing = Icon(
                Icons.cancel,
                key: const ValueKey<String>('mk_wrong'),
                color: theme.colorScheme.error,
              );
            } else if (isSelected) {
              bg = theme.colorScheme.primary.withValues(alpha: 0.10);
              border = theme.colorScheme.primary;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PressableScale(
                enabled: !isChecked,
                enableHaptics: true,
                child: AnimatedOpacity(
                  opacity: isDimmed ? 0.55 : 1.0,
                  duration: AppMotion.resolve(context, AppMotion.standard),
                  curve: AppMotion.curve,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: isChecked
                        ? null
                        : () {
                            setState(() => _selectedOption = opt);
                            context
                                .read<MistakesWorkoutBloc>()
                                .add(MistakeAnswerSubmitted(opt));
                          },
                    child: AnimatedContainer(
                      duration: AppMotion.resolve(context, AppMotion.fast),
                      curve: AppMotion.curve,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(16),
                        border: border != null
                            ? Border.all(color: border, width: 1.6)
                            : null,
                      ),
                      child: Row(
                        children: [
                          AppAnimatedSwitch(
                            duration: AppMotion.quick,
                            scaleBegin: 0.8,
                            child: Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              key: ValueKey<bool>(isSelected),
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurface
                                      .withValues(alpha: 0.45),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AnimatedDefaultTextStyle(
                              duration:
                                  AppMotion.resolve(context, AppMotion.fast),
                              curve: AppMotion.curve,
                              style: (theme.textTheme.bodyLarge ??
                                      const TextStyle())
                                  .copyWith(
                                color: textColor,
                                fontWeight: (isSelected ||
                                        (isChecked && isCorrectOption))
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                              child: Text(opt),
                            ),
                          ),
                          AppAnimatedSwitch(
                            duration: AppMotion.quick,
                            scaleBegin: 0.8,
                            child: trailing ??
                                const SizedBox.shrink(
                                  key: ValueKey<String>('mk_none'),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ] else ...[
          TextField(
            controller: _answerCtrl,
            enabled: !state.isAnswerChecked && !_isReferenceRevealed,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: l10n.lessonTypeAnswerHint,
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSize(
            duration: AppMotion.resolve(context, AppMotion.standard),
            curve: AppMotion.curve,
            alignment: Alignment.topCenter,
            child: AppAnimatedSwitch(
              alignment: Alignment.topCenter,
              child: (!state.isAnswerChecked && !_isReferenceRevealed)
                  ? FilledButton(
                      key: ValueKey<String>(
                        '${state.isAnswerChecked}_$_isReferenceRevealed',
                      ),
                      onPressed: () {
                        final typed = _answerCtrl.text.trim();
                        if (typed.isNotEmpty && item.checkAnswer(typed)) {
                          context
                              .read<MistakesWorkoutBloc>()
                              .add(MistakeAnswerSubmitted(typed));
                        } else {
                          setState(() => _isReferenceRevealed = true);
                        }
                      },
                      child: Text(l10n.commonCheck),
                    )
                  : (!state.isAnswerChecked && _isReferenceRevealed)
                      ? Column(
                          key: ValueKey<String>(
                            '${state.isAnswerChecked}_$_isReferenceRevealed',
                          ),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.lessonReferenceAnswerLabel,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  SelectableText(
                                    item.correctAnswer,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: theme.colorScheme.error,
                                      side: BorderSide(
                                        color: theme.colorScheme.error,
                                      ),
                                    ),
                                    onPressed: () => context.read<MistakesWorkoutBloc>().add(
                                          MistakeSelfEvaluated(
                                            isCorrect: false,
                                            userAnswer: _answerCtrl.text.trim(),
                                          ),
                                        ),
                                    icon: const Icon(Icons.close_rounded),
                                    label: Text(l10n.lessonSelfCheckWrongBtn),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: colors.success,
                                      foregroundColor:
                                          theme.colorScheme.onPrimary,
                                    ),
                                    onPressed: () => context.read<MistakesWorkoutBloc>().add(
                                          MistakeSelfEvaluated(
                                            isCorrect: true,
                                            userAnswer: _answerCtrl.text.trim(),
                                          ),
                                        ),
                                    icon: const Icon(Icons.check_rounded),
                                    label: Text(l10n.lessonSelfCheckCorrectBtn),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        )
                      : const SizedBox.shrink(
                          key: ValueKey<String>('mk_free_checked'),
                        ),
            ),
          ),
        ],
        AnimatedSize(
          duration: AppMotion.resolve(context, AppMotion.standard),
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: AppAnimatedSwitch(
            alignment: Alignment.topCenter,
            child: state.isAnswerChecked
                ? Padding(
                    key: const ValueKey<bool>(true),
                    padding: const EdgeInsets.only(top: 14),
                    child: LessonFeedbackBanner(
                      isCorrect: state.isLastCorrect == true,
                      feedbackTitle: state.isLastCorrect == true
                          ? l10n.lessonCorrectFeedback
                          : l10n.lessonWrongFeedback(item.correctAnswer),
                      explanation: item.explanation,
                      isLastQuestion: state.isLastItem,
                      isSubmitting: state.isSubmitting,
                      onNextPressed: () {
                        setState(_resetItemInputs);
                        context
                            .read<MistakesWorkoutBloc>()
                            .add(const MistakeNextItemPressed());
                      },
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey<bool>(false)),
          ),
        ),
      ],
    );
  }

  Widget _buildCompleted(
    BuildContext context,
    MistakesSessionCompleteResultEntity res,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Stack(
      children: [
        SingleChildScrollView(
          child: AdaptiveContentContainer(
            maxWidth: 640,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: colors.success.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.task_alt_rounded,
                          color: colors.success,
                          size: 40,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.mistakesCompletedTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        Chip(
                          label: Text(
                            l10n.mistakesResolvedCount(res.resolvedCount),
                          ),
                        ),
                        Chip(
                          label: Text(
                            l10n.mistakesRemainingCount(
                              res.remainingUnresolved,
                            ),
                          ),
                        ),
                        Chip(
                          avatar: Icon(Icons.bolt, color: colors.warningAmber),
                          label: Text(l10n.commonXpAwarded(res.xpAwarded)),
                        ),
                        if (res.currentStreak > 0)
                          Chip(
                            avatar: Icon(
                              Icons.local_fire_department_rounded,
                              color: colors.warningAmber,
                            ),
                            label: Text(
                              l10n.profileStreakDays(res.currentStreak),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (res.remainingUnresolved > 0) ...[
                      OutlinedButton.icon(
                        onPressed: () {
                          setState(_resetItemInputs);
                          context
                              .read<MistakesWorkoutBloc>()
                              .add(const MistakesWorkoutRequested());
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(l10n.mistakesRepeatRemaining),
                      ),
                      const SizedBox(height: 10),
                    ],
                    FilledButton(
                      onPressed: () =>
                          Navigator.of(context).pop(res.remainingUnresolved),
                      child: Text(l10n.commonDone),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (res.resolvedCount > 0)
          const Positioned.fill(child: ConfettiCelebrationWidget()),
      ],
    );
  }
}
