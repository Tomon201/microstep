import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/confetti_celebration_widget.dart';
import '../../../../core/widgets/mastery_progress_bar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../domain/entities/quizlet_entities.dart';
import '../bloc/quizlet_study/quizlet_study_bloc.dart';
import '../bloc/quizlet_study/quizlet_study_event.dart';
import '../bloc/quizlet_study/quizlet_study_state.dart';
import '../widgets/flashcard_flip_widget.dart';
import '../widgets/quizlet_v11_widgets.dart';

/// Quizlet Study Modes v11 aligned with attached mockups:
/// - Flashcards (3D flip + horizontal swipe + Know/Repeat buttons)
/// - Learn (Choices or typed input + bottom feedback banner with `Далее ->`)
/// - Match (2-column pair matching with glowing curved bezier lines & bottom feedback)
/// - Test (Multiple choice, True/False, Written answers + mistake review)
/// - Session Summary (v11 celebration badge, XP/streak pill, 2-column metrics, CTAs)
class QuizletStudyPage extends StatelessWidget {
  const QuizletStudyPage({
    super.key,
    required this.moduleId,
    required this.mode,
    this.onlyFavorites = false,
    this.showTermFirst = true,
    this.shuffle = false,
  });

  final String moduleId;
  final QuizletStudyMode mode;
  final bool onlyFavorites;
  final bool showTermFirst;
  final bool shuffle;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuizletStudyBloc>(
      create: (_) => sl<QuizletStudyBloc>()
        ..add(
          QuizletStudyStarted(
            moduleId: moduleId,
            mode: mode,
            onlyFavorites: onlyFavorites,
            showTermFirst: showTermFirst,
            shuffle: shuffle,
          ),
        ),
      child: _QuizletStudyView(
        moduleId: moduleId,
        mode: mode,
        onlyFavorites: onlyFavorites,
        showTermFirst: showTermFirst,
        shuffle: shuffle,
      ),
    );
  }
}

class _QuizletStudyView extends StatefulWidget {
  const _QuizletStudyView({
    required this.moduleId,
    required this.mode,
    required this.onlyFavorites,
    required this.showTermFirst,
    required this.shuffle,
  });

  final String moduleId;
  final QuizletStudyMode mode;
  final bool onlyFavorites;
  final bool showTermFirst;
  final bool shuffle;

  @override
  State<_QuizletStudyView> createState() => _QuizletStudyViewState();
}

class _QuizletStudyViewState extends State<_QuizletStudyView> {
  final _typedAnswerCtrl = TextEditingController();
  Timer? _matchTimer;
  int _matchElapsedSeconds = 0;
  int _matchMismatchTrigger = 0;
  bool _hadMismatch = false;

  @override
  void dispose() {
    _matchTimer?.cancel();
    _typedAnswerCtrl.dispose();
    super.dispose();
  }

  void _ensureMatchTimerRunning(QuizletStudyState state) {
    if (state is QuizletStudyActive && state.mode == QuizletStudyMode.match) {
      if (_matchTimer == null) {
        _matchElapsedSeconds = 0;
        _matchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) {
            setState(() => _matchElapsedSeconds += 1);
          }
        });
      }
    } else {
      _matchTimer?.cancel();
      _matchTimer = null;
    }
  }

  String _modeTitle(AppLocalizations l10n) {
    switch (widget.mode) {
      case QuizletStudyMode.flashcards:
        return l10n.modeFlashcards;
      case QuizletStudyMode.learn:
        return l10n.modeLearn;
      case QuizletStudyMode.match:
        return l10n.modeMatch;
      case QuizletStudyMode.test:
        return l10n.modeTest;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_modeTitle(l10n)),
        actions: [
          BlocBuilder<QuizletStudyBloc, QuizletStudyState>(
            builder: (context, state) {
              if (state is QuizletStudyActive &&
                  (state.mode == QuizletStudyMode.flashcards ||
                      state.mode == QuizletStudyMode.learn)) {
                return IconButton(
                  tooltip: l10n.studySwapFrontBack,
                  icon: const Icon(Icons.swap_horiz_rounded),
                  onPressed: () => context
                      .read<QuizletStudyBloc>()
                      .add(const StudyCardDirectionToggled()),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocConsumer<QuizletStudyBloc, QuizletStudyState>(
        listener: (context, state) {
          _ensureMatchTimerRunning(state);
          if (state is QuizletStudyActive &&
              state.mode == QuizletStudyMode.match) {
            final hasMismatch = state.mismatchedTileIds.isNotEmpty;
            if (hasMismatch && !_hadMismatch) {
              setState(() => _matchMismatchTrigger++);
            }
            _hadMismatch = hasMismatch;
          } else {
            _hadMismatch = false;
          }
          if (state is QuizletStudyFinished) {
            context.read<AuthBloc>().add(
                  AuthUserSnapshotUpdated(
                    xpTotal: state.result.newXpTotal,
                    coinsBalance: state.result.coinsBalance,
                    currentStreak: state.result.currentStreak,
                  ),
                );
          }
        },
        builder: (context, state) {
          final Widget body;
          if (state is QuizletStudyLoading) {
            body = const AdaptiveContentContainer(
              key: ValueKey<String>('study_loading'),
              maxWidth: 700,
              child: SkeletonListView(itemCount: 2, itemHeight: 160),
            );
          } else if (state is QuizletStudyEmpty) {
            body = EmptyStateView(
              key: const ValueKey<String>('study_empty'),
              icon: Icons.style_outlined,
              title: state.onlyFavorites
                  ? l10n.favoritesEmptyTitle
                  : l10n.moduleNoTermsYet,
            );
          } else if (state is QuizletStudyError) {
            body = ErrorStateView(
              key: const ValueKey<String>('study_error'),
              message: state.message,
              onRetry: () => context.read<QuizletStudyBloc>().add(
                    QuizletStudyStarted(
                      moduleId: widget.moduleId,
                      mode: widget.mode,
                      onlyFavorites: widget.onlyFavorites,
                      showTermFirst: widget.showTermFirst,
                      shuffle: widget.shuffle,
                    ),
                  ),
            );
          } else if (state is QuizletStudyFinished) {
            body = KeyedSubtree(
              key: const ValueKey<String>('study_finished'),
              child: _buildFinishedView(context, state),
            );
          } else if (state is! QuizletStudyActive) {
            body = const SizedBox.shrink(key: ValueKey<String>('study_idle'));
          } else {
            body = KeyedSubtree(
              key: ValueKey<String>('study_active_${state.mode.name}'),
              child: switch (state.mode) {
                QuizletStudyMode.flashcards =>
                  _buildFlashcardsMode(context, state),
                QuizletStudyMode.learn => _buildLearnMode(context, state),
                QuizletStudyMode.match => _buildMatchMode(context, state),
                QuizletStudyMode.test => _buildTestMode(context, state),
              },
            );
          }

          return AppAnimatedSwitch(alignment: Alignment.topCenter, child: body);
        },
      ),
    );
  }

  Widget _buildFlashcardsMode(BuildContext context, QuizletStudyActive state) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final card = state.currentCard;
    if (card == null) return const SizedBox.shrink();

    return AdaptiveContentContainer(
      maxWidth: 680,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          QuizletSegmentedProgressBar(
            current: state.currentIndex + 1,
            total: state.deck.length,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _CounterChip(
                label: l10n.studyRepeatAction,
                count: state.learningIds.length,
                color: theme.colorScheme.error,
              ),
              _CounterChip(
                label: l10n.moduleKnowIt,
                count: state.masteredIds.length,
                color: colors.success,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: AnimatedSwitcher(
              duration: AppMotion.resolve(context, AppMotion.pageTransition),
              switchInCurve: AppMotion.curve,
              switchOutCurve: AppMotion.standardCurve,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.08, 0),
                    end: Offset.zero,
                  ).animate(anim),
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.94, end: 1.0).animate(anim),
                    child: child,
                  ),
                ),
              ),
              child: FlashcardFlipWidget(
                key: ValueKey<String>(card.id),
                card: card,
                isFlipped: state.isCardFlipped,
                showTermFirst: state.showTermFirst,
                enabled: !state.isSubmittingSession,
                onTapFlip: () => context
                    .read<QuizletStudyBloc>()
                    .add(const FlashcardFlipped()),
                onSwipeLeft: () => context
                    .read<QuizletStudyBloc>()
                    .add(const FlashcardGraded(knewIt: false)),
                onSwipeRight: () => context
                    .read<QuizletStudyBloc>()
                    .add(const FlashcardGraded(knewIt: true)),
                onToggleFavorite: () => context
                    .read<QuizletStudyBloc>()
                    .add(const StudyCardFavoriteToggled()),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: PressableScale(
                  enabled: !state.isSubmittingSession,
                  enableHaptics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: state.isSubmittingSession
                        ? null
                        : () => context
                            .read<QuizletStudyBloc>()
                            .add(const FlashcardGraded(knewIt: false)),
                    child: Container(
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.colorScheme.error.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.replay_rounded,
                            color: theme.colorScheme.error,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.studyRepeatAction,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PressableScale(
                  enabled: !state.isSubmittingSession,
                  enableHaptics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: state.isSubmittingSession
                        ? null
                        : () => context
                            .read<QuizletStudyBloc>()
                            .add(const FlashcardGraded(knewIt: true)),
                    child: Container(
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.success.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colors.success.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_rounded, color: colors.success),
                          const SizedBox(width: 8),
                          Text(
                            l10n.moduleKnowIt,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.success,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLearnMode(BuildContext context, QuizletStudyActive state) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final hasOptions =
        state.learnOptions.length >= 2 && !state.useTypedLearnInput;
    final card = state.currentCard;

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 680,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            QuizletSegmentedProgressBar(
              current: state.currentIndex + 1,
              total: state.deck.length,
            ),
            const SizedBox(height: 18),
            AppAnimatedSwitch(
              alignment: Alignment.topCenter,
              slideBegin: const Offset(0.03, 0),
              child: Card(
                key: ValueKey<String>(card?.id ?? state.promptText),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      if (card?.imageUrl != null &&
                          card!.imageUrl!.trim().isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 140),
                            child: Image.network(
                              card.imageUrl!,
                              fit: BoxFit.contain,
                              errorBuilder: (ctx, err, stack) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      Text(
                        state.promptText,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (state.learnOptions.length >= 2 && !state.isLearnAnswerChecked)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    _typedAnswerCtrl.clear();
                    context
                        .read<QuizletStudyBloc>()
                        .add(const LearnInputModeToggled());
                  },
                  icon: Icon(
                    state.useTypedLearnInput
                        ? Icons.list_alt_rounded
                        : Icons.keyboard_rounded,
                    size: 18,
                  ),
                  label: Text(
                    state.useTypedLearnInput
                        ? l10n.studySwitchToOptions
                        : l10n.studySwitchToTyping,
                  ),
                ),
              )
            else
              const SizedBox(height: 16),
            if (hasOptions)
              ...state.learnOptions.map((opt) {
                final isCorrectOpt =
                    opt.trim().toLowerCase() ==
                    state.answerText.trim().toLowerCase();
                final isSelectedOpt =
                    state.selectedLearnOption?.trim().toLowerCase() ==
                    opt.trim().toLowerCase();
                final checked = state.isLearnAnswerChecked;
                final isDimmed = checked && !isCorrectOpt && !isSelectedOpt;
                Color border = Colors.transparent;
                Color bg = colors.surfaceMuted;
                Color textColor = theme.colorScheme.onSurface;
                IconData icon = Icons.radio_button_unchecked;
                Color iconColor =
                    theme.colorScheme.onSurface.withValues(alpha: 0.45);

                if (checked && isCorrectOpt) {
                  border = colors.success;
                  bg = colors.success.withValues(alpha: 0.12);
                  textColor = colors.success;
                  icon = Icons.check_circle_rounded;
                  iconColor = colors.success;
                } else if (checked && isSelectedOpt && !isCorrectOpt) {
                  border = theme.colorScheme.error;
                  bg = theme.colorScheme.error.withValues(alpha: 0.12);
                  textColor = theme.colorScheme.error;
                  icon = Icons.cancel_rounded;
                  iconColor = theme.colorScheme.error;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AnimatedOpacity(
                    opacity: isDimmed ? 0.52 : 1.0,
                    duration: AppMotion.resolve(context, AppMotion.standard),
                    curve: AppMotion.curve,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: checked
                          ? null
                          : () => context
                              .read<QuizletStudyBloc>()
                              .add(LearnAnswerSubmitted(opt)),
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
                          border: Border.all(
                            color: border,
                            width: border == Colors.transparent ? 1.0 : 1.6,
                          ),
                        ),
                        child: Row(
                          children: [
                            AppAnimatedSwitch(
                              duration: AppMotion.quick,
                              scaleBegin: 0.8,
                              child: Icon(
                                icon,
                                key: ValueKey<IconData>(icon),
                                color: iconColor,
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
                                  fontWeight: (checked &&
                                          (isCorrectOpt || isSelectedOpt))
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: textColor,
                                ),
                                child: Text(opt),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              })
            else ...[
              TextField(
                controller: _typedAnswerCtrl,
                enabled: !state.isLearnAnswerChecked,
                onSubmitted: state.isLearnAnswerChecked
                    ? null
                    : (val) => context
                        .read<QuizletStudyBloc>()
                        .add(LearnAnswerSubmitted(val)),
                decoration:
                    InputDecoration(hintText: l10n.lessonTypeAnswerHint),
              ),
              const SizedBox(height: 12),
              if (!state.isLearnAnswerChecked)
                FilledButton(
                  onPressed: () => context
                      .read<QuizletStudyBloc>()
                      .add(LearnAnswerSubmitted(_typedAnswerCtrl.text)),
                  child: Text(l10n.commonCheck),
                ),
            ],
            AnimatedSize(
              duration: AppMotion.resolve(context, AppMotion.standard),
              curve: AppMotion.curve,
              alignment: Alignment.topCenter,
              child: AppAnimatedSwitch(
                alignment: Alignment.topCenter,
                child: state.isLearnAnswerChecked
                    ? Padding(
                        key: const ValueKey<bool>(true),
                        padding: const EdgeInsets.only(top: 14),
                        child: QuizletFeedbackBanner(
                          isSuccess: state.isLastLearnCorrect == true,
                          message: state.isLastLearnCorrect == true
                              ? l10n.lessonCorrectFeedback
                              : l10n.lessonWrongFeedback(state.answerText),
                          actionLabel: l10n.commonNext,
                          onActionPressed: state.isSubmittingSession
                              ? null
                              : () {
                                  _typedAnswerCtrl.clear();
                                  context
                                      .read<QuizletStudyBloc>()
                                      .add(const LearnNextCardPressed());
                                },
                          secondaryActionLabel:
                              state.isLastLearnCorrect == false && !hasOptions
                                  ? l10n.studyOverrideCorrectAction
                                  : null,
                          onSecondaryActionPressed:
                              state.isLastLearnCorrect == false &&
                                      !hasOptions &&
                                      !state.isSubmittingSession
                                  ? () {
                                      _typedAnswerCtrl.clear();
                                      context.read<QuizletStudyBloc>().add(
                                            const LearnOverrideCorrectPressed(),
                                          );
                                    }
                                  : null,
                        ),
                      )
                    : const SizedBox.shrink(key: ValueKey<bool>(false)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchMode(BuildContext context, QuizletStudyActive state) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return AdaptiveContentContainer(
      maxWidth: 820,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: QuizletSegmentedProgressBar(
                  current: state.matchedPairsCount,
                  total: state.totalPairsCount,
                ),
              ),
              const SizedBox(width: 10),
              Chip(
                avatar: const Icon(Icons.timer_outlined, size: 16),
                label: Text(l10n.studyMatchTimerLabel(_matchElapsedSeconds)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.moduleMatchInstruction,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: SingleChildScrollView(
              child: ShakeWidget(
                trigger: _matchMismatchTrigger,
                child: _QuizletMatchBoard(
                  tiles: state.matchTiles,
                  selectedTileId: state.selectedMatchTileId,
                  mismatchedTileIds: state.mismatchedTileIds,
                  onTileTap: (tileId) => context
                      .read<QuizletStudyBloc>()
                      .add(MatchTileSelected(tileId)),
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: AppMotion.resolve(context, AppMotion.standard),
            curve: AppMotion.curve,
            alignment: Alignment.topCenter,
            child: AppAnimatedSwitch(
              alignment: Alignment.topCenter,
              child: state.mismatchedTileIds.isNotEmpty
                  ? Padding(
                      key: const ValueKey<String>('mismatch'),
                      padding: const EdgeInsets.only(top: 12),
                      child: QuizletFeedbackBanner(
                        isSuccess: false,
                        message: l10n.studyMatchMismatchFeedback,
                      ),
                    )
                  : (state.matchedPairsCount > 0
                      ? Padding(
                          key: const ValueKey<String>('matched'),
                          padding: const EdgeInsets.only(top: 12),
                          child: QuizletFeedbackBanner(
                            isSuccess: true,
                            message: l10n.studyMatchMatchedFeedback,
                          ),
                        )
                      : const SizedBox.shrink(
                          key: ValueKey<String>('idle'),
                        )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestMode(BuildContext context, QuizletStudyActive state) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        AdaptiveContentContainer(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          maxWidth: 760,
          child: QuizletSegmentedProgressBar(
            current: state.answeredTestCount,
            total: state.testQuestions.length,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: AdaptiveContentContainer(
              maxWidth: 760,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...List.generate(state.testQuestions.length, (idx) {
                    final q = state.testQuestions[idx];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.studyTestQuestionOf(
                                  idx + 1,
                                  state.testQuestions.length,
                                ),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                q.prompt,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (q.type == QuizletTestQuestionType.trueFalse)
                                ...[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.studyTestTrueFalsePrompt,
                                          style: theme.textTheme.labelSmall,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          q.candidatePairing ?? '',
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _TestOptionButton(
                                          label: l10n.studyTestTrue,
                                          selected: q.userAnswer == 'true',
                                          onTap: () => context
                                              .read<QuizletStudyBloc>()
                                              .add(
                                                TestAnswerSelected(
                                                  questionIndex: idx,
                                                  answer: 'true',
                                                ),
                                              ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _TestOptionButton(
                                          label: l10n.studyTestFalse,
                                          selected: q.userAnswer == 'false',
                                          onTap: () => context
                                              .read<QuizletStudyBloc>()
                                              .add(
                                                TestAnswerSelected(
                                                  questionIndex: idx,
                                                  answer: 'false',
                                                ),
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ]
                              else if (q.type ==
                                  QuizletTestQuestionType.multipleChoice)
                                ...q.options.map(
                                  (opt) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: _TestOptionButton(
                                      label: opt,
                                      selected: q.userAnswer == opt,
                                      onTap: () => context
                                          .read<QuizletStudyBloc>()
                                          .add(
                                            TestAnswerSelected(
                                              questionIndex: idx,
                                              answer: opt,
                                            ),
                                          ),
                                    ),
                                  ),
                                )
                              else
                                TextField(
                                  onChanged: (v) => context
                                      .read<QuizletStudyBloc>()
                                      .add(
                                        TestAnswerSelected(
                                          questionIndex: idx,
                                          answer: v,
                                        ),
                                      ),
                                  decoration: InputDecoration(
                                    hintText: l10n.lessonTypeAnswerHint,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
                  FilledButton.icon(
                    onPressed: state.canSubmitTest
                        ? () => context
                            .read<QuizletStudyBloc>()
                            .add(const TestSubmitted())
                        : null,
                    icon: const Icon(Icons.fact_check_rounded),
                    label: Text(l10n.studyTestSubmitButton),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Session Summary styled after the v11 «Курс пройден!» mockup.
  Widget _buildFinishedView(BuildContext context, QuizletStudyFinished state) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final res = state.result;
    final missedQuestions =
        state.testQuestions.where((q) => !q.isCorrect).toList();

    return Stack(
      children: [
        SingleChildScrollView(
          child: AdaptiveContentContainer(
            maxWidth: 620,
            child: StaggeredColumn(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: colors.warningAmber.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.verified_rounded,
                      size: 46,
                      color: colors.warningAmber,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.moduleSessionFinished,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.studyAccuracyLabel(state.accuracyPercent),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bolt_rounded,
                              size: 20,
                              color: colors.warningAmber,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.commonXpAwarded(res.xpAwarded),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        if (res.currentStreak > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded,
                                size: 20,
                                color: colors.warningAmber,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                l10n.profileStreakDays(res.currentStreak),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        if (res.leveledUp)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.arrow_upward_rounded,
                                size: 18,
                                color: colors.success,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.lessonLevelUpBadge,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: colors.success,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryStatCard(
                        icon: Icons.check_circle_rounded,
                        iconColor: colors.success,
                        value: '${res.learnedCount}',
                        label: l10n.studyStatLearnedLabel,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryStatCard(
                        icon: Icons.error_outline_rounded,
                        iconColor: res.mistakesCount > 0
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                        value: '${res.mistakesCount}',
                        label: l10n.studyStatMistakesLabel,
                      ),
                    ),
                  ],
                ),
                if (res.queuedOffline) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.studyOfflineQueuedNote,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.warningAmber,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: MasteryProgressBar(
                      mastery: res.mastery,
                      showLegend: true,
                      height: 10,
                    ),
                  ),
                ),
                if (missedQuestions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    l10n.studyTestReviewMistakes,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...missedQuestions.map(
                    (q) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color:
                                theme.colorScheme.error.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              q.term.term,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(q.term.definition),
                          ],
                        ),
                      ),
                    ),
                  ),
                ] else if (res.hardTerms.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    l10n.studyHardTermsTitle(res.hardTerms.length),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0;
                            i < res.hardTerms.take(5).length;
                            i++) ...[
                          if (i > 0) const Divider(height: 1),
                          Builder(
                            builder: (_) {
                              final t = res.hardTerms[i];
                              return ListTile(
                                dense: true,
                                title: Text(
                                  t.term,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(t.definition),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l10n.moduleBackToModule),
                ),
                if (state.canRepeatHardTerms) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => context
                        .read<QuizletStudyBloc>()
                        .add(const QuizletRepeatHardTermsRequested()),
                    icon: const Icon(Icons.replay_rounded),
                    label: Text(l10n.repeatHardTerms),
                  ),
                ],
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => context
                      .read<QuizletStudyBloc>()
                      .add(const QuizletRestartSessionRequested()),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n.studyRestartSession),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        if (res.learnedCount > 0)
          const Positioned.fill(child: ConfettiCelebrationWidget()),
      ],
    );
  }
}

/// 2-column Match board styled after the v11 «Сопоставление пар» mockup,
/// drawing glowing curved bezier lines between matched terms and definitions.
class _QuizletMatchBoard extends StatefulWidget {
  const _QuizletMatchBoard({
    required this.tiles,
    required this.selectedTileId,
    required this.mismatchedTileIds,
    required this.onTileTap,
  });

  final List<MatchBoardTile> tiles;
  final String? selectedTileId;
  final List<String> mismatchedTileIds;
  final ValueChanged<String> onTileTap;

  @override
  State<_QuizletMatchBoard> createState() => _QuizletMatchBoardState();
}

class _QuizletMatchBoardState extends State<_QuizletMatchBoard> {
  final GlobalKey _stackKey = GlobalKey();
  final Map<String, GlobalKey> _tileKeys = {};
  Map<String, Offset> _anchors = const {};

  @override
  void initState() {
    super.initState();
    _syncKeys();
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant _QuizletMatchBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncKeys();
    _scheduleMeasure();
  }

  void _syncKeys() {
    final ids = widget.tiles.map((t) => t.tileId).toSet();
    _tileKeys.removeWhere((k, _) => !ids.contains(k));
    for (final tile in widget.tiles) {
      _tileKeys.putIfAbsent(tile.tileId, GlobalKey.new);
    }
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _measureAnchors();
    });
  }

  void _measureAnchors() {
    final stackBox =
        _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || !stackBox.hasSize) return;

    final next = <String, Offset>{};
    for (final tile in widget.tiles) {
      final box =
          _tileKeys[tile.tileId]?.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final topLeft = stackBox.globalToLocal(box.localToGlobal(Offset.zero));
        final rect = topLeft & box.size;
        next[tile.tileId] = tile.isTermSide
            ? Offset(rect.right, rect.center.dy)
            : Offset(rect.left, rect.center.dy);
      }
    }

    if (!_anchorsEqual(_anchors, next)) {
      setState(() => _anchors = next);
    }
  }

  bool _anchorsEqual(Map<String, Offset> a, Map<String, Offset> b) {
    if (a.length != b.length) return false;
    for (final e in a.entries) {
      final other = b[e.key];
      if (other == null || (e.value - other).distance > 0.75) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final leftTiles = widget.tiles.where((t) => t.isTermSide).toList();
    final rightTiles = widget.tiles.where((t) => !t.isTermSide).toList();

    final matchedPairs = <(Offset, Offset)>[];
    for (final left in leftTiles) {
      if (!left.isMatched) continue;
      final right = rightTiles
          .where((r) => r.termId == left.termId && r.isMatched)
          .firstOrNull;
      if (right == null) continue;
      final start = _anchors[left.tileId];
      final end = _anchors[right.tileId];
      if (start != null && end != null) {
        matchedPairs.add((start, end));
      }
    }

    return Stack(
      key: _stackKey,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 10,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < leftTiles.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _buildTileCard(context, leftTiles[i], isLeft: true),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 34),
            Expanded(
              flex: 13,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < rightTiles.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _buildTileCard(context, rightTiles[i], isLeft: false),
                  ],
                ],
              ),
            ),
          ],
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _MatchedBezierPainter(
                matchedPairs: matchedPairs,
                lineColor: colors.success,
                fallbackColor: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTileCard(
    BuildContext context,
    MatchBoardTile tile, {
    required bool isLeft,
  }) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final isSelected = widget.selectedTileId == tile.tileId;
    final isMismatch = widget.mismatchedTileIds.contains(tile.tileId);

    Color bg = theme.colorScheme.surface;
    Color border = colors.cardBorder;
    double borderWidth = 1.0;

    if (tile.isMatched) {
      bg = colors.success.withValues(alpha: 0.14);
      border = colors.success;
      borderWidth = 1.8;
    } else if (isMismatch) {
      bg = theme.colorScheme.error.withValues(alpha: 0.14);
      border = theme.colorScheme.error;
      borderWidth = 1.8;
    } else if (isSelected) {
      bg = theme.colorScheme.primary.withValues(alpha: 0.16);
      border = theme.colorScheme.primary;
      borderWidth = 2.0;
    }

    return PressableScale(
      enabled: !tile.isMatched,
      enableHaptics: true,
      child: Material(
        key: _tileKeys[tile.tileId],
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: tile.isMatched ? null : () => widget.onTileTap(tile.tileId),
          child: AnimatedContainer(
            duration: AppMotion.resolve(context, AppMotion.standard),
            curve: AppMotion.curve,
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border, width: borderWidth),
            ),
            alignment: Alignment.centerLeft,
            child: Text(
              tile.text,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isLeft ? FontWeight.w700 : FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MatchedBezierPainter extends CustomPainter {
  const _MatchedBezierPainter({
    required this.matchedPairs,
    required this.lineColor,
    required this.fallbackColor,
  });

  final List<(Offset, Offset)> matchedPairs;
  final Color lineColor;
  final Color fallbackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final color = matchedPairs.isEmpty ? fallbackColor : lineColor;
    for (final (start, end) in matchedPairs) {
      final dx = (end.dx - start.dx).abs() * 0.55;
      final offset = math.max(18.0, dx);
      final c1 = Offset(start.dx + offset, start.dy);
      final c2 = Offset(end.dx - offset, end.dy);

      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);

      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.5
        ..strokeCap = StrokeCap.round;

      final strokePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;

      final dotPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, strokePaint);
      canvas.drawCircle(start, 4.5, dotPaint);
      canvas.drawCircle(end, 4.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MatchedBezierPainter oldDelegate) =>
      oldDelegate.matchedPairs != matchedPairs ||
      oldDelegate.lineColor != lineColor;
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: iconColor),
                const SizedBox(width: 6),
                Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterChip extends StatelessWidget {
  const _CounterChip({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: AppAnimatedSwitch(
        duration: AppMotion.quick,
        child: Text(
          '$label: $count',
          key: ValueKey<int>(count),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
        ),
      ),
    );
  }
}

class _TestOptionButton extends StatelessWidget {
  const _TestOptionButton({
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

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.resolve(context, AppMotion.fast),
        curve: AppMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.14)
              : colors.surfaceMuted,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? theme.colorScheme.primary : Colors.transparent,
            width: selected ? 1.6 : 1.0,
          ),
        ),
        child: Row(
          children: [
            AppAnimatedSwitch(
              duration: AppMotion.quick,
              scaleBegin: 0.8,
              child: Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked,
                key: ValueKey<bool>(selected),
                size: 20,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.resolve(context, AppMotion.fast),
                curve: AppMotion.curve,
                style: (theme.textTheme.bodyMedium ?? const TextStyle())
                    .copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                ),
                child: Text(label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
