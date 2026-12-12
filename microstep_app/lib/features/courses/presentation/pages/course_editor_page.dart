import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ai_generation/presentation/pages/ai_course_page.dart';
import '../../domain/entities/lesson_entities.dart';
import '../bloc/course_editor/course_editor_bloc.dart';
import '../bloc/course_editor/course_editor_event.dart';
import '../bloc/course_editor/course_editor_state.dart';
import 'lesson_editor_page.dart';

class CourseEditorPage extends StatelessWidget {
  const CourseEditorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CourseEditorBloc>(
      create: (_) => sl<CourseEditorBloc>(),
      child: const _CourseEditorView(),
    );
  }
}

class _CourseEditorView extends StatefulWidget {
  const _CourseEditorView();

  @override
  State<_CourseEditorView> createState() => _CourseEditorViewState();
}

class _CourseEditorViewState extends State<_CourseEditorView> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _coverCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController(text: 'General');
  final _tagsCtrl = TextEditingController();
  final _priceCtrl = TextEditingController(text: '0');

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _coverCtrl.dispose();
    _categoryCtrl.dispose();
    _tagsCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  void _syncMetadata(BuildContext context) {
    final tags = _tagsCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final cover = _coverCtrl.text.trim();
    context.read<CourseEditorBloc>().add(
          CourseEditorMetadataUpdated(
            title: _titleCtrl.text,
            description: _descCtrl.text,
            coverUrl: cover.isEmpty ? null : cover,
            category: _categoryCtrl.text.trim().isEmpty
                ? 'General'
                : _categoryCtrl.text.trim(),
            tags: tags,
            priceCoins: int.tryParse(_priceCtrl.text.trim()) ?? 0,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.courseEditorTitle),
        actions: [
          TextButton.icon(
            onPressed: () async {
              final created = await Navigator.of(context).push<bool>(
                MaterialPageRoute(builder: (_) => const AiCoursePage()),
              );
              if (created == true && context.mounted) {
                Navigator.of(context).pop(true);
              }
            },
            icon: const Icon(Icons.auto_awesome),
            label: Text(l10n.coursesAiBadge),
          ),
        ],
      ),
      body: BlocConsumer<CourseEditorBloc, CourseEditorState>(
        listener: (context, state) {
          if (state.status == CourseEditorStatus.saved) {
            Navigator.of(context).pop(true);
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
        },
        builder: (context, state) {
          final isSubmitting = state.status == CourseEditorStatus.submitting;

          return SingleChildScrollView(
            child: AdaptiveContentContainer(
              maxWidth: 760,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _titleCtrl,
                    enabled: !isSubmitting,
                    onChanged: (_) => _syncMetadata(context),
                    decoration: InputDecoration(labelText: l10n.courseTitleLabel),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descCtrl,
                    enabled: !isSubmitting,
                    maxLines: 3,
                    onChanged: (_) => _syncMetadata(context),
                    decoration: InputDecoration(
                      labelText: l10n.courseDescriptionLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _coverCtrl,
                    enabled: !isSubmitting,
                    onChanged: (_) => _syncMetadata(context),
                    decoration: InputDecoration(
                      labelText: l10n.courseCoverUrlLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _categoryCtrl,
                          enabled: !isSubmitting,
                          onChanged: (_) => _syncMetadata(context),
                          decoration: InputDecoration(
                            labelText: l10n.courseCategoryLabel,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: state.difficulty,
                          decoration: InputDecoration(
                            labelText: l10n.courseDifficultyLabel,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'beginner',
                              child: Text(l10n.difficultyBeginner),
                            ),
                            DropdownMenuItem(
                              value: 'intermediate',
                              child: Text(l10n.difficultyIntermediate),
                            ),
                            DropdownMenuItem(
                              value: 'advanced',
                              child: Text(l10n.difficultyAdvanced),
                            ),
                          ],
                          onChanged: isSubmitting
                              ? null
                              : (v) {
                                  if (v != null) {
                                    context.read<CourseEditorBloc>().add(
                                          CourseEditorMetadataUpdated(
                                            difficulty: v,
                                          ),
                                        );
                                  }
                                },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _tagsCtrl,
                          enabled: !isSubmitting,
                          onChanged: (_) => _syncMetadata(context),
                          decoration: InputDecoration(
                            labelText: l10n.courseTagsLabel,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _priceCtrl,
                          enabled: !isSubmitting,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => _syncMetadata(context),
                          decoration: InputDecoration(
                            labelText: l10n.coursePriceCoinsLabel,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.coursePublicSwitch),
                    value: state.isPublic,
                    onChanged: isSubmitting
                        ? null
                        : (v) => context.read<CourseEditorBloc>().add(
                              CourseEditorMetadataUpdated(isPublic: v),
                            ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        l10n.coursesLessonsSection,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      OutlinedButton.icon(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final draft = await Navigator.of(context)
                                    .push<LessonDraftInput>(
                                  MaterialPageRoute(
                                    builder: (_) => const LessonEditorPage(),
                                  ),
                                );
                                if (draft != null && context.mounted) {
                                  context
                                      .read<CourseEditorBloc>()
                                      .add(CourseEditorLessonAdded(draft));
                                }
                              },
                        icon: const Icon(Icons.add),
                        label: Text(l10n.courseAddLessonButton),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(state.lessons.length, (i) {
                    final lesson = state.lessons[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${i + 1}')),
                        title: Text(lesson.title),
                        subtitle: Text(
                          '${lesson.estimatedMinutes} ${l10n.commonMinutesShort}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: isSubmitting
                                  ? null
                                  : () async {
                                      final updated = await Navigator.of(context)
                                          .push<LessonDraftInput>(
                                        MaterialPageRoute(
                                          builder: (_) => LessonEditorPage(
                                            initialLesson: lesson,
                                          ),
                                        ),
                                      );
                                      if (updated != null && context.mounted) {
                                        context.read<CourseEditorBloc>().add(
                                              CourseEditorLessonUpdated(
                                                index: i,
                                                lesson: updated,
                                              ),
                                            );
                                      }
                                    },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: isSubmitting
                                  ? null
                                  : () => context
                                      .read<CourseEditorBloc>()
                                      .add(CourseEditorLessonRemoved(i)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: state.canSubmit
                        ? () {
                            _syncMetadata(context);
                            context
                                .read<CourseEditorBloc>()
                                .add(const CourseEditorSubmitted());
                          }
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(l10n.coursePublishButton),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
