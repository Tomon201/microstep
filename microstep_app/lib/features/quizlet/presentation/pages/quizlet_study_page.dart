import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/confetti_celebration_widget.dart';
import '../../../../core/widgets/design_components.dart';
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

/// Quizlet Study Modes v11:
/// - Flashcards (3D flip animation + horizontal swipe + Know/Repeat buttons)
/// - Learn (Multiple choice or typed input + red/green option feedback)
/// - Match (Pair matching grid with live timer & pair counter)
/// - Test (Multiple choice, True/False, Written answers + mistake review)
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
          if (state is QuizletStudyLoading) {
            return const AdaptiveContentContainer(
              maxWidth: 700,
              child: SkeletonListView(itemCount: 2, itemHeight: 160),
            );
          }
          if (state is QuizletStudyEmpty) {
            return EmptyStateView(
              icon: Icons.style_outlined,
              title: state.onlyFavorites
                  ? l10n.favoritesEmptyTitle
                  : l10n.moduleNoTermsYet,
            );
          }
          if (state is QuizletStudyError) {
            return ErrorStateView(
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
          }
          if (state is QuizletStudyFinished) {
            return _buildFinishedView(context, state);
          }
          if (state is! QuizletStudyActive) return const SizedBox.shrink();

          switch (state.mode) {
            case QuizletStudyMode.flashcards:
              return _buildFlashcardsMode(context, state);
            case QuizletStudyMode.learn:
              return _buildLearnMode(context, state);
            case QuizletStudyMode.match:
              return _buildMatchMode(context, state);
            case QuizletStudyMode.test:
              return _buildTestMode(context, state);
          }
        },
      ),
    );
  }

  /// Flashcards mode: progress + counters, 3D flip + swipe card, Repeat / Know buttons.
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
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: state.progressRatio,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${state.currentIndex + 1} / ${state.deck.length}',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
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
            child: FlashcardFlipWidget(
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
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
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
              const SizedBox(width: 12),
              Expanded(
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
            ],
          ),
        ],
      ),
    );
  }

  /// Learn mode: choice cards or typed input + red/green option feedback.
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
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: state.progressRatio,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${state.currentIndex + 1} / ${state.deck.length}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Card(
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
                Color border = colors.cardBorder;
                Color? bg;
                IconData icon = Icons.radio_button_unchecked;
                Color iconColor =
                    theme.colorScheme.onSurface.withValues(alpha: 0.45);

                if (checked && isCorrectOpt) {
                  border = colors.success;
                  bg = colors.success.withValues(alpha: 0.12);
                  icon = Icons.check_circle_rounded;
                  iconColor = colors.success;
                } else if (checked && isSelectedOpt && !isCorrectOpt) {
                  border = theme.colorScheme.error;
                  bg = theme.colorScheme.error.withValues(alpha: 0.12);
                  icon = Icons.cancel_rounded;
                  iconColor = theme.colorScheme.error;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: checked
                        ? null
                        : () => context
                            .read<QuizletStudyBloc>()
                            .add(LearnAnswerSubmitted(opt)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: bg ?? theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: border,
                          width: (checked && (isCorrectOpt || isSelectedOpt))
                              ? 1.6
                              : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(icon, color: iconColor),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              opt,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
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
            if (state.isLearnAnswerChecked) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: (state.isLastLearnCorrect == true
                          ? colors.success
                          : theme.colorScheme.error)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      state.isLastLearnCorrect == true
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: state.isLastLearnCorrect == true
                          ? colors.success
                          : theme.colorScheme.error,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.isLastLearnCorrect == true
                            ? l10n.lessonCorrectFeedback
                            : l10n.lessonWrongFeedback(state.answerText),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: state.isLastLearnCorrect == true
                              ? colors.success
                              : theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: state.isSubmittingSession
                    ? null
                    : () {
                        _typedAnswerCtrl.clear();
                        context
                            .read<QuizletStudyBloc>()
                            .add(const LearnNextCardPressed());
                      },
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(l10n.commonNext),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Match mode: pair progress bar + live timer + responsive grid.
  Widget _buildMatchMode(BuildContext context, QuizletStudyActive state) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);

    return AdaptiveContentContainer(
      maxWidth: 800,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: state.progressRatio,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Chip(
                avatar: const Icon(Icons.timer_outlined, size: 16),
                label: Text(l10n.studyMatchTimerLabel(_matchElapsedSeconds)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.studyMatchPairsProgress(
              state.matchedPairsCount,
              state.totalPairsCount,
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 600 ? 4 : 2;
                return GridView.builder(
                  itemCount: state.matchTiles.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.5,
                  ),
                  itemBuilder: (context, index) {
                    final tile = state.matchTiles[index];
                    final isSelected = state.selectedMatchTileId == tile.tileId;
                    final isMismatch =
                        state.mismatchedTileIds.contains(tile.tileId);

                    Color? bgColor;
                    Color borderColor = colors.cardBorder;
                    if (tile.isMatched) {
                      bgColor = colors.success.withValues(alpha: 0.14);
                      borderColor = colors.success;
                    } else if (isMismatch) {
                      bgColor = theme.colorScheme.error.withValues(alpha: 0.14);
                      borderColor = theme.colorScheme.error;
                    } else if (isSelected) {
                      bgColor =
                          theme.colorScheme.primary.withValues(alpha: 0.16);
                      borderColor = theme.colorScheme.primary;
                    }

                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: tile.isMatched
                          ? null
                          : () => context
                              .read<QuizletStudyBloc>()
                              .add(MatchTileSelected(tile.tileId)),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: bgColor ?? theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: borderColor,
                            width: isSelected || tile.isMatched ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          tile.text,
                          textAlign: TextAlign.center,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Test mode: mixed Multiple Choice, True/False, and Written questions.
  Widget _buildTestMode(BuildContext context, QuizletStudyActive state) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        AdaptiveContentContainer(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: state.progressRatio,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l10n.studyTestAnsweredProgress(
                      state.answeredTestCount,
                      state.testQuestions.length,
                    ),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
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
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.warningAmber,
                      foregroundColor: theme.colorScheme.onSecondary,
                    ),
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
            maxWidth: 640,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: TintedIconBadge(
                        icon: Icons.check_circle_rounded,
                        color: colors.success,
                        size: 72,
                        iconSize: 40,
                        borderRadius: 36,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.moduleSessionFinished,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.studyAccuracyLabel(state.accuracyPercent),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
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
                          label: Text(l10n.moduleLearnedCount(res.learnedCount)),
                        ),
                        Chip(
                          label: Text(
                            l10n.moduleMistakesCount(res.mistakesCount),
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
                        if (res.leveledUp)
                          Chip(
                            avatar: Icon(
                              Icons.arrow_upward_rounded,
                              color: colors.success,
                            ),
                            label: Text(l10n.lessonLevelUpBadge),
                          ),
                      ],
                    ),
                    if (res.queuedOffline) ...[
                      const SizedBox(height: 12),
                      Text(
                        l10n.studyOfflineQueuedNote,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.warningAmber,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    MasteryProgressBar(
                      mastery: res.mastery,
                      showLegend: true,
                      height: 10,
                    ),
                    if (missedQuestions.isNotEmpty) ...[
                      const SizedBox(height: 20),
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
                              color: theme.colorScheme.error
                                  .withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: theme.colorScheme.error
                                    .withValues(alpha: 0.35),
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
                      const SizedBox(height: 20),
                      Text(
                        l10n.studyHardTermsTitle(res.hardTerms.length),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...res.hardTerms.take(5).map(
                            (t) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: ListTile(
                                dense: true,
                                tileColor: theme.colorScheme.error
                                    .withValues(alpha: 0.07),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                title: Text(
                                  t.term,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(t.definition),
                              ),
                            ),
                          ),
                    ],
                    const SizedBox(height: 22),
                    if (state.canRepeatHardTerms) ...[
                      OutlinedButton.icon(
                        onPressed: () => context
                            .read<QuizletStudyBloc>()
                            .add(const QuizletRepeatHardTermsRequested()),
                        icon: const Icon(Icons.replay_rounded),
                        label: Text(l10n.repeatHardTerms),
                      ),
                      const SizedBox(height: 10),
                    ],
                    OutlinedButton.icon(
                      onPressed: () => context
                          .read<QuizletStudyBloc>()
                          .add(const QuizletRestartSessionRequested()),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.studyRestartSession),
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(l10n.moduleBackToModule),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (res.learnedCount > 0)
          const Positioned.fill(child: ConfettiCelebrationWidget()),
      ],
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
      child: Text(
        '$label: $count',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.14)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? theme.colorScheme.primary : colors.cardBorder,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked,
              size: 20,
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.45),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
