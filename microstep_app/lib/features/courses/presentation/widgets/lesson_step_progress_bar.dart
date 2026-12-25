import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/markdown_lite_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/lesson_entities.dart';
import 'lesson_video_card.dart';

/// Top segmented step progress bar (Mockup 1 right phone + Mockup 2 lesson screen).
class LessonStepProgressBar extends StatelessWidget {
  const LessonStepProgressBar({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final safeTotal = totalSteps <= 0 ? 1 : totalSteps;
    final safeCurrent = currentStep.clamp(0, safeTotal);

    return Row(
      children: [
        Expanded(
          child: safeTotal <= 12
              ? TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: 0.0,
                    end: safeCurrent / safeTotal,
                  ),
                  duration: AppMotion.resolve(context, AppMotion.standard),
                  curve: AppMotion.curve,
                  builder: (context, animatedRatio, _) {
                    return Row(
                      children: [
                        for (var i = 0; i < safeTotal; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: SizedBox(
                                height: 7,
                                child: ColoredBox(
                                  color: colors.cardBorder,
                                  child: FractionallySizedBox(
                                    alignment: AlignmentDirectional.centerStart,
                                    widthFactor: ((animatedRatio * safeTotal) -
                                            i)
                                        .clamp(0.0, 1.0),
                                    child: ColoredBox(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                )
              : AnimatedProgressBar(
                  value: safeCurrent / safeTotal,
                  height: 7,
                  backgroundColor: colors.cardBorder,
                ),
        ),
        const SizedBox(width: 12),
        AppAnimatedSwitch(
          duration: AppMotion.fast,
          child: Text(
            '$safeCurrent / $safeTotal',
            key: ValueKey<int>(safeCurrent),
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

/// Syntax-friendly monospace code block card with copy button (Mockup 2).
class LessonCodeBlockCard extends StatelessWidget {
  const LessonCodeBlockCard({
    super.key,
    required this.code,
    this.language = '',
  });

  final String code;
  final String language;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (language.trim().isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    language.trim(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.lessonCopyCodeTooltip,
                icon: const Icon(Icons.copy_rounded, size: 18),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.lessonCodeCopied)),
                  );
                },
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SelectableText(
              code,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Theory step view rendering markdown paragraphs, fenced code blocks,
/// `lesson.examples` cards, optional images, and `lesson.keyTerms`.
class LessonTheoryStepView extends StatelessWidget {
  const LessonTheoryStepView({
    super.key,
    required this.lesson,
    required this.hasQuizzes,
    required this.onContinue,
  });

  final LessonEntity lesson;
  final bool hasQuizzes;
  final VoidCallback onContinue;

  String _lessonTypeLabel(AppLocalizations l10n, String raw) {
    switch (raw) {
      case 'practice':
        return l10n.lessonTypePractice;
      case 'quiz':
        return l10n.lessonTypeQuiz;
      default:
        return l10n.lessonTypeTheory;
    }
  }

  List<_TheorySegment> _parseTheory(String markdown) {
    final segments = <_TheorySegment>[];
    final regex = RegExp(r'```([a-zA-Z0-9_+-]*)\r?\n([\s\S]*?)```');
    var cursor = 0;

    for (final match in regex.allMatches(markdown)) {
      if (match.start > cursor) {
        final textPart = markdown.substring(cursor, match.start).trim();
        if (textPart.isNotEmpty) {
          segments.add(_TheorySegment.text(textPart));
        }
      }
      segments.add(
        _TheorySegment.code(
          language: match.group(1) ?? '',
          code: (match.group(2) ?? '').trimRight(),
        ),
      );
      cursor = match.end;
    }

    if (cursor < markdown.length) {
      final tail = markdown.substring(cursor).trim();
      if (tail.isNotEmpty) {
        segments.add(_TheorySegment.text(tail));
      }
    }
    return segments;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final segments = _parseTheory(lesson.theoryMarkdown);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.menu_book_rounded,
              size: 24,
              color: theme.colorScheme.primary,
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
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        _lessonTypeLabel(l10n, lesson.lessonType),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '· ${lesson.estimatedMinutes} ${l10n.commonMinutesShort}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.65),
                        ),
                      ),
                      if (lesson.rewardCoins > 0)
                        Text(
                          '· +${lesson.rewardCoins} ₸',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.warningAmber,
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
        if (lesson.hasVideo) ...[
          const SizedBox(height: 16),
          LessonVideoCard(videoUrl: lesson.videoUrl!),
        ],
        if (segments.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < segments.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    if (segments[i].isCode)
                      LessonCodeBlockCard(
                        code: segments[i].content,
                        language: segments[i].language,
                      )
                    else
                      MarkdownLiteText(segments[i].content),
                  ],
                ],
              ),
            ),
          ),
        ],
        if (lesson.imageUrls.isNotEmpty) ...[
          const SizedBox(height: 14),
          for (final url in lesson.imageUrls)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
        ],
        if (lesson.examples.isNotEmpty) ...[
          const SizedBox(height: 18),
          SectionHeaderRow(title: l10n.lessonExamplesTitle),
          const SizedBox(height: 8),
          ...lesson.examples.map(
            (ex) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.play_arrow_rounded,
                            color: colors.warningAmber,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              ex.title.trim().isNotEmpty
                                  ? ex.title
                                  : l10n.lessonExampleDefaultTitle,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (ex.code.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        LessonCodeBlockCard(
                          code: ex.code,
                          language: ex.language,
                        ),
                      ],
                      if (ex.explanation.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          ex.explanation,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.45,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        if (lesson.effectiveKeyTerms.isNotEmpty) ...[
          const SizedBox(height: 18),
          SectionHeaderRow(title: l10n.lessonKeyTermsTitle),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < lesson.effectiveKeyTerms.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    title: Text(
                      lesson.effectiveKeyTerms[i].term,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(lesson.effectiveKeyTerms[i].definition),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onContinue,
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(
            hasQuizzes ? l10n.lessonStartQuiz : l10n.lessonCompleteWithoutQuiz,
          ),
        ),
      ],
    );
  }
}

class _TheorySegment {
  const _TheorySegment.text(this.content)
      : isCode = false,
        language = '';

  const _TheorySegment.code({
    required this.language,
    required String code,
  })  : content = code,
        isCode = true;

  final String content;
  final String language;
  final bool isCode;
}
