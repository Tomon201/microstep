import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../domain/entities/lesson_entities.dart';
import '../bloc/lesson_player/lesson_player_bloc.dart';
import '../bloc/lesson_player/lesson_player_event.dart';
import '../bloc/lesson_player/lesson_player_state.dart';

/// Lesson Player styled after Photos 3, 8 & 11:
/// - Theory phase with readable card, key terms preview, and full-width teal CTA.
/// - Quiz phase with radio-circle option cards, green/red highlight on check,
///   and tinted explanation banner.
/// - Completion phase with trophy emblem, score ring card, warm amber reward
///   banner, and «Сохранить термины из урока в карточки» button.
class LessonPlayerPage extends StatelessWidget {
  const LessonPlayerPage({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  final String courseId;
  final String lessonId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LessonPlayerBloc>(
      create: (_) => sl<LessonPlayerBloc>()
        ..add(LessonPlayerStarted(courseId: courseId, lessonId: lessonId)),
      child: _LessonPlayerView(courseId: courseId, lessonId: lessonId),
    );
  }
}

class _LessonPlayerView extends StatefulWidget {
  const _LessonPlayerView({
    required this.courseId,
    required this.lessonId,
  });

  final String courseId;
  final String lessonId;

  @override
  State<_LessonPlayerView> createState() => _LessonPlayerViewState();
}

class _LessonPlayerViewState extends State<_LessonPlayerView> {
  int? _selectedSingleIndex;
  final Set<int> _selectedMultiIndices = {};
  final _textAnswerController = TextEditingController();

  @override
  void dispose() {
    _textAnswerController.dispose();
    super.dispose();
  }

  void _resetQuestionInputs() {
    _selectedSingleIndex = null;
    _selectedMultiIndices.clear();
    _textAnswerController.clear();
  }

  Future<void> _showExportTermsDialog(
    BuildContext context,
    LessonEntity lesson,
  ) async {
    final l10n = AppLocalizations.of(context);
    final titleCtrl = TextEditingController(text: lesson.title);

    await showDialogWithControllers<void>(
      context: context,
      controllers: [titleCtrl],
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.saveLessonTermsToCards),
        content: TextField(
          controller: titleCtrl,
          decoration: InputDecoration(labelText: l10n.lessonModuleTitleHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              context.read<LessonPlayerBloc>().add(
                    LessonSaveTermsToCardsRequested(
                      newModuleTitle: title.isEmpty ? lesson.title : title,
                    ),
                  );
              Navigator.of(dialogCtx).pop();
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.lessonTheoryTitle)),
      body: BlocConsumer<LessonPlayerBloc, LessonPlayerState>(
        listener: (context, state) {
          if (state is LessonPlayerCompleted) {
            context.read<AuthBloc>().add(
                  AuthUserSnapshotUpdated(
                    xpTotal: state.result.newXpTotal,
                    coinsBalance: state.result.newCoinsBalance,
                    currentStreak: state.result.currentStreak,
                  ),
                );
          }
        },
        builder: (context, state) {
          if (state is LessonPlayerLoading) {
            return const AdaptiveContentContainer(
              maxWidth: 760,
              child: SkeletonListView(itemCount: 3),
            );
          }
          if (state is LessonPlayerError) {
            return ErrorStateView(
              message: state.message,
              onRetry: () => context.read<LessonPlayerBloc>().add(
                    LessonPlayerStarted(
                      courseId: widget.courseId,
                      lessonId: widget.lessonId,
                    ),
                  ),
            );
          }
          if (state is LessonPlayerInProgress) {
            if (state.phase == LessonStudyPhase.theory) {
              return _buildTheoryPhase(context, state);
            }
            return _buildQuizPhase(context, state);
          }
          if (state is LessonPlayerCompleted) {
            return _buildCompletedPhase(context, state);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildTheoryPhase(
    BuildContext context,
    LessonPlayerInProgress state,
  ) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final lesson = state.lesson;

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 760,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                TintedIconBadge(
                  icon: Icons.menu_book_rounded,
                  size: 42,
                  iconSize: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${lesson.estimatedMinutes} ${l10n.commonMinutesShort}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SelectableText(
                  lesson.theoryMarkdown,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                ),
              ),
            ),
            if (lesson.keyTerms.isNotEmpty) ...[
              const SizedBox(height: 20),
              SectionHeaderRow(title: l10n.lessonKeyTermsTitle),
              const SizedBox(height: 10),
              ...lesson.keyTerms.map(
                (kt) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      title: Text(
                        kt.term,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(kt.definition),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                _resetQuestionInputs();
                context.read<LessonPlayerBloc>().add(
                      const LessonProceedToQuizPressed(),
                    );
              },
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(
                state.hasQuizzes
                    ? l10n.lessonStartQuiz
                    : l10n.lessonCompleteWithoutQuiz,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizPhase(BuildContext context, LessonPlayerInProgress state) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final question = state.currentQuestion;
    if (question == null) return const SizedBox.shrink();

    final total = state.lesson.quizzes.length;
    final current = state.currentQuizIndex + 1;

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 720,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : current / total,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$current / $total',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Text(
                  question.question,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (question.questionType == QuizQuestionType.textInput)
              TextField(
                controller: _textAnswerController,
                enabled: !state.isCurrentQuestionChecked,
                decoration: InputDecoration(
                  hintText: l10n.lessonTypeAnswerHint,
                ),
              )
            else if (question.questionType == QuizQuestionType.multipleChoice)
              ...List.generate(question.options.length, (i) {
                final checked = _selectedMultiIndices.contains(i);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: CheckboxListTile(
                      value: checked,
                      title: Text(
                        question.options[i],
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onChanged: state.isCurrentQuestionChecked
                          ? null
                          : (v) {
                              setState(() {
                                if (v == true) {
                                  _selectedMultiIndices.add(i);
                                } else {
                                  _selectedMultiIndices.remove(i);
                                }
                              });
                            },
                    ),
                  ),
                );
              })
            else
              ...List.generate(question.options.length, (i) {
                final selected = _selectedSingleIndex == i;
                final isChecked = state.isCurrentQuestionChecked;
                final isCorrectOption = question.correctOptionIndex == i;

                Color? bg;
                Color border = colors.cardBorder;
                Widget? trailing;
                if (isChecked && isCorrectOption) {
                  bg = colors.success.withValues(alpha: 0.12);
                  border = colors.success;
                  trailing = Icon(Icons.check_circle, color: colors.success);
                } else if (isChecked && selected && !isCorrectOption) {
                  bg = theme.colorScheme.error.withValues(alpha: 0.12);
                  border = theme.colorScheme.error;
                  trailing = Icon(Icons.cancel, color: theme.colorScheme.error);
                } else if (selected) {
                  bg = theme.colorScheme.primary.withValues(alpha: 0.10);
                  border = theme.colorScheme.primary;
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: isChecked
                        ? null
                        : () => setState(() => _selectedSingleIndex = i),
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
                          width: selected || (isChecked && isCorrectOption)
                              ? 1.6
                              : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: selected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.45),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              question.options[i],
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ?trailing,
                        ],
                      ),
                    ),
                  ),
                );
              }),
            if (state.isCurrentQuestionChecked) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: (state.isLastAnswerCorrect == true
                          ? colors.success
                          : theme.colorScheme.error)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          state.isLastAnswerCorrect == true
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: state.isLastAnswerCorrect == true
                              ? colors.success
                              : theme.colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.isLastAnswerCorrect == true
                                ? l10n.lessonCorrectFeedback
                                : l10n.lessonWrongFeedback(
                                    question.readableCorrectAnswer(),
                                  ),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: state.isLastAnswerCorrect == true
                                  ? colors.success
                                  : theme.colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (question.explanation.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(question.explanation),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            if (!state.isCurrentQuestionChecked)
              FilledButton(
                onPressed: state.phase == LessonStudyPhase.submitting
                    ? null
                    : () {
                        context.read<LessonPlayerBloc>().add(
                              LessonQuizAnswerSubmitted(
                                selectedOptionIndex: _selectedSingleIndex,
                                selectedOptionIndices:
                                    _selectedMultiIndices.toList(),
                                typedText: _textAnswerController.text,
                              ),
                            );
                      },
                child: Text(l10n.commonCheck),
              )
            else
              FilledButton.icon(
                onPressed: state.phase == LessonStudyPhase.submitting
                    ? null
                    : () {
                        _resetQuestionInputs();
                        context.read<LessonPlayerBloc>().add(
                              const LessonNextQuestionPressed(),
                            );
                      },
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(
                  state.isLastQuestion ? l10n.commonFinish : l10n.commonNext,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Completion screen styled after Photo 11 (Trophy, circular score ring card,
  /// warm amber reward banner, 3 stat chips, Stepik x Quizlet export CTA).
  Widget _buildCompletedPhase(
    BuildContext context,
    LessonPlayerCompleted state,
  ) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final result = state.result;
    final percent = state.maxScore == 0
        ? 100
        : ((state.score / state.maxScore) * 100).round().clamp(0, 100);

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 620,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Center(
              child: TintedIconBadge(
                icon: Icons.emoji_events_rounded,
                color: colors.warningAmber,
                size: 84,
                iconSize: 48,
                borderRadius: 42,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.lessonCompletedTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              state.lesson.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 20),
            // Score ring summary card (Photo 11)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 82,
                    height: 82,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 82,
                          height: 82,
                          child: CircularProgressIndicator(
                            value: percent / 100.0,
                            strokeWidth: 8,
                            backgroundColor: theme.colorScheme.onSurface
                                .withValues(alpha: 0.1),
                          ),
                        ),
                        Text(
                          '$percent%',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.lessonScoreLabel(
                                state.score,
                                state.maxScore,
                              ),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 18,
                              color: colors.warningAmber,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.profileStreakDays(result.currentStreak),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Warm Amber Reward Banner (Photo 11)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.warningAmber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.monetization_on_rounded,
                        color: colors.warningAmber,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '+${result.coinsAwarded} ${l10n.commonCoinsShort}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.bolt_rounded, color: colors.warningAmber),
                      const SizedBox(width: 4),
                      Text(
                        l10n.commonXpAwarded(result.xpAwarded),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${l10n.commonLevelShort(result.level)} · ${result.rankTitle}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (result.mistakesRecorded > 0) ...[
              const SizedBox(height: 12),
              Text(
                l10n.lessonMistakesRecorded(result.mistakesRecorded),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (state.canExportTermsToQuizlet) ...[
              const SizedBox(height: 16),
              if (state.exportedModule != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.success.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    l10n.lessonTermsExportedSuccess(
                      state.exportedModule!.title,
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                OutlinedButton.icon(
                  onPressed: state.isExportingTerms
                      ? null
                      : () => _showExportTermsDialog(context, state.lesson),
                  icon: const Icon(Icons.style_outlined),
                  label: Text(l10n.saveLessonTermsToCards),
                ),
              if (state.exportError != null) ...[
                const SizedBox(height: 8),
                Text(
                  state.exportError!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(true),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(l10n.lessonBackToCourse),
            ),
          ],
        ),
      ),
    );
  }
}
