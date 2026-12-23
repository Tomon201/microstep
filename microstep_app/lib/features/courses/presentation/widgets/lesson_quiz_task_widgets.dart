import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/lesson_entities.dart';
import 'lesson_step_progress_bar.dart';

/// Shared bottom feedback banner shown after checking any task in LessonPlayer.
class LessonFeedbackBanner extends StatelessWidget {
  const LessonFeedbackBanner({
    super.key,
    required this.isCorrect,
    required this.feedbackTitle,
    this.explanation = '',
    required this.isLastQuestion,
    required this.isSubmitting,
    required this.onNextPressed,
    this.overrideActionLabel,
    this.onOverridePressed,
  });

  final bool isCorrect;
  final String feedbackTitle;
  final String explanation;
  final bool isLastQuestion;
  final bool isSubmitting;
  final VoidCallback onNextPressed;
  final String? overrideActionLabel;
  final VoidCallback? onOverridePressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final accent = isCorrect ? colors.success : theme.colorScheme.error;

    return StaggeredEntrance(
      index: 0,
      total: 1,
      duration: AppMotion.standard,
      slideOffset: 0.04,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    feedbackTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
            if (explanation.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                explanation,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
              ),
            ],
            const SizedBox(height: 14),
            if (!isCorrect &&
                overrideActionLabel != null &&
                onOverridePressed != null) ...[
              OutlinedButton.icon(
                onPressed: isSubmitting ? null : onOverridePressed,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: colors.success.withValues(alpha: 0.65),
                  ),
                  foregroundColor: colors.success,
                ),
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(overrideActionLabel!),
              ),
              const SizedBox(height: 10),
            ],
            FilledButton.icon(
              onPressed: isSubmitting ? null : onNextPressed,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(
                isLastQuestion ? l10n.commonFinish : l10n.commonNext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders Task Type 1: Quiz (`single_choice`, `multiple_choice`, `true_false`, `text_input`).
class LessonChoiceTaskView extends StatelessWidget {
  const LessonChoiceTaskView({
    super.key,
    required this.question,
    required this.selectedSingleIndex,
    required this.selectedMultiIndices,
    required this.textController,
    required this.isChecked,
    required this.isLastAnswerCorrect,
    required this.isLastQuestion,
    required this.isSubmitting,
    required this.onSingleSelected,
    required this.onMultiToggled,
    required this.onCheckPressed,
    required this.onNextPressed,
    this.onOverrideCorrectPressed,
  });

  final QuizQuestionEntity question;
  final int? selectedSingleIndex;
  final Set<int> selectedMultiIndices;
  final TextEditingController textController;
  final bool isChecked;
  final bool? isLastAnswerCorrect;
  final bool isLastQuestion;
  final bool isSubmitting;
  final ValueChanged<int> onSingleSelected;
  final void Function(int index, bool selected) onMultiToggled;
  final VoidCallback onCheckPressed;
  final VoidCallback onNextPressed;
  final VoidCallback? onOverrideCorrectPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _QuestionPromptCard(question: question),
        const SizedBox(height: 18),
        if (question.questionType == QuizQuestionType.textInput)
          TextField(
            controller: textController,
            enabled: !isChecked,
            decoration: InputDecoration(
              hintText: l10n.lessonTypeAnswerHint,
            ),
          )
        else if (question.questionType == QuizQuestionType.multipleChoice)
          ...List.generate(question.options.length, (i) {
            final checked = selectedMultiIndices.contains(i);
            final isCorrectOpt = question.correctOptionIndices.contains(i);
            final isDimmed = isChecked && !isCorrectOpt && !checked;
            Color bg = colors.surfaceMuted;
            Color? border;
            Color textColor = theme.colorScheme.onSurface;
            if (isChecked && isCorrectOpt) {
              bg = colors.success.withValues(alpha: 0.12);
              border = colors.success;
              textColor = colors.success;
            } else if (isChecked && checked && !isCorrectOpt) {
              bg = theme.colorScheme.error.withValues(alpha: 0.12);
              border = theme.colorScheme.error;
              textColor = theme.colorScheme.error;
            } else if (checked) {
              bg = theme.colorScheme.primary.withValues(alpha: 0.10);
              border = theme.colorScheme.primary;
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AnimatedOpacity(
                opacity: isDimmed ? 0.55 : 1.0,
                duration: AppMotion.resolve(context, AppMotion.standard),
                curve: AppMotion.curve,
                child: AnimatedContainer(
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  curve: AppMotion.curve,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(16),
                    border: border != null
                        ? Border.all(color: border, width: 1.6)
                        : null,
                  ),
                  child: CheckboxListTile(
                    value: checked,
                    title: AnimatedDefaultTextStyle(
                      duration: AppMotion.resolve(context, AppMotion.fast),
                      curve: AppMotion.curve,
                      style:
                          (theme.textTheme.bodyLarge ?? const TextStyle())
                              .copyWith(
                        fontWeight: (checked || (isChecked && isCorrectOpt))
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: textColor,
                      ),
                      child: Text(question.options[i]),
                    ),
                    onChanged: isChecked
                        ? null
                        : (v) => onMultiToggled(i, v ?? false),
                  ),
                ),
              ),
            );
          })
        else
          ...List.generate(question.options.length, (i) {
            final selected = selectedSingleIndex == i;
            final isCorrectOption = question.correctOptionIndex == i;
            final isDimmed = isChecked && !isCorrectOption && !selected;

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
                key: const ValueKey<String>('opt_correct'),
                color: colors.success,
              );
            } else if (isChecked && selected && !isCorrectOption) {
              bg = theme.colorScheme.error.withValues(alpha: 0.12);
              border = theme.colorScheme.error;
              textColor = theme.colorScheme.error;
              trailing = Icon(
                Icons.cancel,
                key: const ValueKey<String>('opt_wrong'),
                color: theme.colorScheme.error,
              );
            } else if (selected) {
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
                    onTap: isChecked ? null : () => onSingleSelected(i),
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
                              selected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              key: ValueKey<bool>(selected),
                              color: selected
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
                                fontWeight:
                                    (selected || (isChecked && isCorrectOption))
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                              ),
                              child: Text(question.options[i]),
                            ),
                          ),
                          AppAnimatedSwitch(
                            duration: AppMotion.quick,
                            scaleBegin: 0.8,
                            child: trailing ??
                                const SizedBox.shrink(
                                  key: ValueKey<String>('opt_none'),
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
        const SizedBox(height: 16),
        AnimatedSize(
          duration: AppMotion.resolve(context, AppMotion.standard),
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: AppAnimatedSwitch(
            alignment: Alignment.topCenter,
            child: !isChecked
                ? FilledButton(
                    key: const ValueKey<bool>(false),
                    onPressed: isSubmitting ? null : onCheckPressed,
                    child: Text(l10n.commonCheck),
                  )
                : LessonFeedbackBanner(
                    key: const ValueKey<bool>(true),
                    isCorrect: isLastAnswerCorrect == true,
                    feedbackTitle: isLastAnswerCorrect == true
                        ? l10n.lessonCorrectFeedback
                        : l10n.lessonWrongFeedback(
                            question.readableCorrectAnswer(),
                          ),
                    explanation: question.explanation,
                    isLastQuestion: isLastQuestion,
                    isSubmitting: isSubmitting,
                    onNextPressed: onNextPressed,
                    overrideActionLabel:
                        question.questionType == QuizQuestionType.textInput &&
                                isLastAnswerCorrect == false
                            ? l10n.studyOverrideCorrectAction
                            : null,
                    onOverridePressed:
                        question.questionType == QuizQuestionType.textInput &&
                                isLastAnswerCorrect == false
                            ? onOverrideCorrectPressed
                            : null,
                  ),
          ),
        ),
      ],
    );
  }
}

/// Renders Task Type 3: Free-form response with Self-Check
/// («Показать эталонный ответ» -> «Я ответил верно» / «Была ошибка»).
class LessonSelfCheckTaskView extends StatelessWidget {
  const LessonSelfCheckTaskView({
    super.key,
    required this.question,
    required this.answerController,
    required this.isReferenceRevealed,
    required this.isChecked,
    required this.isLastAnswerCorrect,
    required this.isLastQuestion,
    required this.isSubmitting,
    required this.onRevealReference,
    required this.onSelfGrade,
    required this.onNextPressed,
  });

  final QuizQuestionEntity question;
  final TextEditingController answerController;
  final bool isReferenceRevealed;
  final bool isChecked;
  final bool? isLastAnswerCorrect;
  final bool isLastQuestion;
  final bool isSubmitting;
  final VoidCallback onRevealReference;
  final ValueChanged<bool> onSelfGrade;
  final VoidCallback onNextPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _QuestionPromptCard(question: question),
        const SizedBox(height: 16),
        TextField(
          controller: answerController,
          enabled: !isReferenceRevealed && !isChecked,
          minLines: 3,
          maxLines: 6,
          decoration: InputDecoration(
            labelText: l10n.lessonYourAnswerLabel,
            hintText: l10n.lessonSelfCheckHint,
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSize(
          duration: AppMotion.resolve(context, AppMotion.standard),
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: AppAnimatedSwitch(
            alignment: Alignment.topCenter,
            child: (!isReferenceRevealed && !isChecked)
                ? FilledButton.icon(
                    key: ValueKey<String>('${isReferenceRevealed}_$isChecked'),
                    onPressed: isSubmitting ? null : onRevealReference,
                    icon: const Icon(Icons.visibility_outlined),
                    label: Text(l10n.lessonShowReferenceAnswer),
                  )
                : Column(
                    key: ValueKey<String>('${isReferenceRevealed}_$isChecked'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.lightbulb_outline_rounded,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.lessonReferenceAnswerLabel,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SelectableText(
                              question.effectiveReferenceAnswer,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                height: 1.45,
                              ),
                            ),
                            if (question.explanation.trim().isNotEmpty &&
                                !isChecked) ...[
                              const SizedBox(height: 8),
                              Text(
                                question.explanation,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.72),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (!isChecked) ...[
                        Text(
                          l10n.lessonSelfCheckPrompt,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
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
                                onPressed: isSubmitting
                                    ? null
                                    : () => onSelfGrade(false),
                                icon: const Icon(Icons.close_rounded),
                                label: Text(l10n.lessonSelfCheckWrongBtn),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: colors.success,
                                  foregroundColor: theme.colorScheme.onPrimary,
                                ),
                                onPressed: isSubmitting
                                    ? null
                                    : () => onSelfGrade(true),
                                icon: const Icon(Icons.check_rounded),
                                label: Text(l10n.lessonSelfCheckCorrectBtn),
                              ),
                            ),
                          ],
                        ),
                      ] else
                        LessonFeedbackBanner(
                          isCorrect: isLastAnswerCorrect == true,
                          feedbackTitle: isLastAnswerCorrect == true
                              ? l10n.lessonCorrectFeedback
                              : l10n.lessonWrongFeedback(
                                  question.effectiveReferenceAnswer,
                                ),
                          explanation: question.explanation,
                          isLastQuestion: isLastQuestion,
                          isSubmitting: isSubmitting,
                          onNextPressed: onNextPressed,
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _QuestionPromptCard extends StatelessWidget {
  const _QuestionPromptCard({required this.question});

  final QuizQuestionEntity question;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              question.question,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (question.codeSnippet != null &&
                question.codeSnippet!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              LessonCodeBlockCard(code: question.codeSnippet!),
            ],
            if (question.imageUrl != null &&
                question.imageUrl!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  question.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
