import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../courses/domain/entities/lesson_entities.dart';
import '../../../courses/presentation/pages/lesson_editor_page.dart';
import '../bloc/ai_course_bloc.dart';
import '../bloc/ai_course_event.dart';
import '../bloc/ai_course_state.dart';

/// AI Course Generator styled after Photos 8, 9 & 16:
/// - Hero header with sparkle icon badge.
/// - Topic field + 3-card Difficulty selector (`С нуля` / `Базовый` / `Продвинутый`).
/// - Duration/format info bar + coin cost notice + full-width teal CTA.
/// - Stepwise generating progress card with checklist.
class AiCoursePage extends StatelessWidget {
  const AiCoursePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AiCourseBloc>(
      create: (_) => sl<AiCourseBloc>()..add(const AiCourseConfigRequested()),
      child: const _AiCourseView(),
    );
  }
}

class _AiCourseView extends StatefulWidget {
  const _AiCourseView();

  @override
  State<_AiCourseView> createState() => _AiCourseViewState();
}

class _AiCourseViewState extends State<_AiCourseView> {
  final _topicCtrl = TextEditingController();
  final _extraPromptCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _previewTitleCtrl = TextEditingController();
  final _previewDescCtrl = TextEditingController();

  String _difficulty = 'beginner';
  String _language = 'ru';
  int _lessonsCount = 5;

  @override
  void dispose() {
    _topicCtrl.dispose();
    _extraPromptCtrl.dispose();
    _notesCtrl.dispose();
    _previewTitleCtrl.dispose();
    _previewDescCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aiCourseTitle)),
      body: BlocConsumer<AiCourseBloc, AiCourseState>(
        listener: (context, state) {
          if (state.status == AiCourseStatus.previewReady &&
              state.draft != null) {
            if (_previewTitleCtrl.text != state.draft!.title) {
              _previewTitleCtrl.text = state.draft!.title;
            }
            if (_previewDescCtrl.text != state.draft!.description) {
              _previewDescCtrl.text = state.draft!.description;
            }
            if (state.remainingCoinsBalance != null) {
              context.read<AuthBloc>().add(
                    AuthUserSnapshotUpdated(
                      coinsBalance: state.remainingCoinsBalance,
                    ),
                  );
            }
          } else if (state.status == AiCourseStatus.published) {
            Navigator.of(context).pop(true);
          }
        },
        builder: (context, state) {
          if (state.status == AiCourseStatus.generating) {
            return _buildGeneratingSteps(context, state);
          }
          if (state.status == AiCourseStatus.previewReady ||
              state.status == AiCourseStatus.publishing) {
            return _buildPreviewAndEdit(context, state);
          }

          return SingleChildScrollView(
            child: AdaptiveContentContainer(
              maxWidth: 720,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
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
                              l10n.aiCostNotice(state.config.costCoins),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.warningAmber,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TintedIconBadge(
                        icon: Icons.auto_awesome_rounded,
                        size: 56,
                        iconSize: 28,
                        borderRadius: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (state.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: theme.colorScheme.error),
                      ),
                      child: Text(
                        state.errorMessage!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    l10n.aiTopicLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _topicCtrl,
                    decoration: InputDecoration(hintText: l10n.aiTopicHint),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.courseDifficultyLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // 3-Card Difficulty Selector (Photos 8 & 16)
                  Row(
                    children: [
                      Expanded(
                        child: _DifficultyCard(
                          icon: Icons.eco_outlined,
                          label: l10n.difficultyBeginner,
                          selected: _difficulty == 'beginner',
                          onTap: () => setState(() => _difficulty = 'beginner'),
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
                          onTap: () => setState(() => _difficulty = 'advanced'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: _lessonsCount,
                          decoration: InputDecoration(
                            labelText: l10n.aiLessonsCountLabel,
                          ),
                          items: const [
                            DropdownMenuItem(value: 3, child: Text('3 (~15 мин)')),
                            DropdownMenuItem(value: 5, child: Text('5 (~25 мин)')),
                            DropdownMenuItem(value: 7, child: Text('7 (~35 мин)')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _lessonsCount = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _language,
                          decoration: InputDecoration(
                            labelText: l10n.aiLanguageLabel,
                          ),
                          items: const [
                            DropdownMenuItem(value: 'ru', child: Text('Русский')),
                            DropdownMenuItem(value: 'en', child: Text('English')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _language = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _extraPromptCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.aiExtraPromptLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: l10n.aiNotesLabel,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () {
                      final topic = _topicCtrl.text.trim();
                      if (topic.isEmpty) return;
                      context.read<AiCourseBloc>().add(
                            AiCourseGenerationRequested(
                              topic: topic,
                              difficulty: _difficulty,
                              language: _language,
                              lessonsCount: _lessonsCount,
                              extraPrompt: _extraPromptCtrl.text.trim(),
                              sourceNotes: _notesCtrl.text.trim(),
                            ),
                          );
                    },
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: Text(l10n.aiGenerateButton),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGeneratingSteps(BuildContext context, AiCourseState state) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final steps = [
      l10n.aiStepPlanning,
      l10n.aiStepWritingLessons,
      l10n.aiStepDone,
    ];
    final progress = ((state.currentStepIndex + 1) / steps.length).clamp(0.1, 1.0);

    return Center(
      child: AdaptiveContentContainer(
        maxWidth: 480,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const TintedIconBadge(
                      icon: Icons.auto_awesome_rounded,
                      size: 46,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.aiCourseTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 16),
                ...List.generate(steps.length, (i) {
                  final active = i == state.currentStepIndex;
                  final done = i < state.currentStepIndex;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      done
                          ? Icons.check_circle_rounded
                          : active
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                      color: (done || active)
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface.withValues(alpha: 0.35),
                    ),
                    title: Text(
                      steps[i],
                      style: TextStyle(
                        fontWeight:
                            active ? FontWeight.w700 : FontWeight.normal,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewAndEdit(BuildContext context, AiCourseState state) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final draft = state.draft;
    if (draft == null) return const SizedBox.shrink();
    final isPublishing = state.status == AiCourseStatus.publishing;

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 760,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.aiPreviewTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.aiPreviewHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _previewTitleCtrl,
              enabled: !isPublishing,
              onChanged: (v) => context
                  .read<AiCourseBloc>()
                  .add(AiCourseDraftEdited(title: v)),
              decoration: InputDecoration(labelText: l10n.courseTitleLabel),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _previewDescCtrl,
              enabled: !isPublishing,
              maxLines: 3,
              onChanged: (v) => context
                  .read<AiCourseBloc>()
                  .add(AiCourseDraftEdited(description: v)),
              decoration: InputDecoration(
                labelText: l10n.courseDescriptionLabel,
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.coursePublicSwitch),
              value: state.isPublic,
              onChanged: isPublishing
                  ? null
                  : (v) => context
                      .read<AiCourseBloc>()
                      .add(AiCourseDraftEdited(isPublic: v)),
            ),
            const SizedBox(height: 12),
            ...List.generate(draft.lessons.length, (i) {
              final lesson = draft.lessons[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: TintedIconBadge(
                      icon: Icons.menu_book_outlined,
                      size: 40,
                      iconSize: 20,
                    ),
                    title: Text(
                      '${i + 1}. ${lesson.title}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${lesson.estimatedMinutes} ${l10n.commonMinutesShort} · ${l10n.commonTermsCount(lesson.keyTerms.length)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: isPublishing
                          ? null
                          : () async {
                              final updated = await Navigator.of(context)
                                  .push<LessonDraftInput>(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      LessonEditorPage(initialLesson: lesson),
                                ),
                              );
                              if (updated != null && context.mounted) {
                                context.read<AiCourseBloc>().add(
                                      AiCourseDraftEdited(
                                        lessonIndex: i,
                                        updatedLesson: updated,
                                      ),
                                    );
                              }
                            },
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: isPublishing
                  ? null
                  : () => context
                      .read<AiCourseBloc>()
                      .add(const AiCourseDraftPublishRequested()),
              child: Text(l10n.aiSaveCourseButton),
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

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.12)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? theme.colorScheme.primary : colors.cardBorder,
            width: selected ? 1.8 : 1,
          ),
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
    );
  }
}
