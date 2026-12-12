import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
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

/// Quizlet Study Modes styled after Photos 3, 4 (right) & 6 (right), with no animations.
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

  @override
  void dispose() {
    _typedAnswerCtrl.dispose();
    super.dispose();
  }

  String _modeTitle(AppLocalizations l10n) {
    switch (widget.mode) {
      case QuizletStudyMode.flashcards:
        return l10n.modeFlashcards;
      case QuizletStudyMode.learn:
        return l10n.modeLearn;
      case QuizletStudyMode.match:
        return l10n.modeMatch;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_modeTitle(l10n))),
      body: BlocConsumer<QuizletStudyBloc, QuizletStudyState>(
        listener: (context, state) {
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
          }
        },
      ),
    );
  }

  /// Flashcards mode styled after Photo 4 (right): clean elevated card + soft
  /// red «Ещё учу» and soft green «Знаю» bottom action buttons.
  Widget _buildFlashcardsMode(BuildContext context, QuizletStudyActive state) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final text = state.isCardFlipped ? state.answerText : state.promptText;
    final sideLabel = state.isCardFlipped
        ? (state.showTermFirst ? l10n.moduleBackSide : l10n.moduleFrontSide)
        : (state.showTermFirst ? l10n.moduleFrontSide : l10n.moduleBackSide);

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
          const SizedBox(height: 24),
          Expanded(
            child: Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => context
                    .read<QuizletStudyBloc>()
                    .add(const FlashcardFlipped()),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          sideLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        text,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.moduleTapToFlip,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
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
                        Icon(Icons.close_rounded,
                            color: theme.colorScheme.error),
                        const SizedBox(width: 8),
                        Text(
                          l10n.moduleStillLearning,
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

  /// Learn mode styled after Photo 3.
  Widget _buildLearnMode(BuildContext context, QuizletStudyActive state) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final hasOptions = state.learnOptions.length >= 2;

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
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.promptText,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (hasOptions)
              ...state.learnOptions.map((opt) {
                final isCorrectOpt =
                    opt.trim().toLowerCase() ==
                    state.answerText.trim().toLowerCase();
                final checked = state.isLearnAnswerChecked;
                Color border = colors.cardBorder;
                Color? bg;
                if (checked && isCorrectOpt) {
                  border = colors.success;
                  bg = colors.success.withValues(alpha: 0.12);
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
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            checked && isCorrectOpt
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked,
                            color: checked && isCorrectOpt
                                ? colors.success
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.45),
                          ),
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

  Widget _buildMatchMode(BuildContext context, QuizletStudyActive state) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);

    return AdaptiveContentContainer(
      maxWidth: 800,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.moduleMatchInstruction,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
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

  Widget _buildFinishedView(BuildContext context, QuizletStudyFinished state) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final res = state.result;

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 620,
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
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text(l10n.moduleLearnedCount(res.learnedCount))),
                    Chip(
                      label: Text(l10n.moduleMistakesCount(res.mistakesCount)),
                    ),
                    Chip(
                      avatar: Icon(Icons.bolt, color: colors.warningAmber),
                      label: Text(l10n.commonXpAwarded(res.xpAwarded)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                MasteryProgressBar(
                  mastery: res.mastery,
                  showLegend: true,
                  height: 10,
                ),
                const SizedBox(height: 24),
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
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l10n.moduleBackToModule),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
