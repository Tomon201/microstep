import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../domain/entities/mistake_entities.dart';
import '../bloc/mistakes_workout_bloc.dart';
import '../bloc/mistakes_workout_event.dart';
import '../bloc/mistakes_workout_state.dart';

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

  @override
  void dispose() {
    _answerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.mistakesWorkoutTitle)),
      body: BlocConsumer<MistakesWorkoutBloc, MistakesWorkoutState>(
        listener: (context, state) {
          if (state is MistakesWorkoutCompleted) {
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
            final res = state.result;
            return SingleChildScrollView(
              child: AdaptiveContentContainer(
                maxWidth: 640,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.task_alt_rounded,
                          size: 64,
                          color: colors.success,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.mistakesCompletedTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12,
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
                              avatar: Icon(
                                Icons.bolt,
                                color: colors.warningAmber,
                              ),
                              label: Text(l10n.commonXpAwarded(res.xpAwarded)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: Text(l10n.commonDone),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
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
                      const Spacer(),
                      Text(
                        l10n.mistakesEstimatedTime(
                          state.queue.estimatedMinutes,
                          total - state.currentIndex,
                        ),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : current / total,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        item.prompt,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (item.hasMultipleChoiceOptions)
                    ...item.options.map(
                      (opt) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(opt),
                          onTap: state.isAnswerChecked
                              ? null
                              : () => context
                                  .read<MistakesWorkoutBloc>()
                                  .add(MistakeAnswerSubmitted(opt)),
                        ),
                      ),
                    )
                  else ...[
                    TextField(
                      controller: _answerCtrl,
                      enabled: !state.isAnswerChecked,
                      decoration: InputDecoration(
                        hintText: l10n.lessonTypeAnswerHint,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!state.isAnswerChecked)
                      FilledButton(
                        onPressed: () => context
                            .read<MistakesWorkoutBloc>()
                            .add(MistakeAnswerSubmitted(_answerCtrl.text)),
                        child: Text(l10n.commonCheck),
                      ),
                  ],
                  if (state.isAnswerChecked) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: (state.isLastCorrect == true
                                ? colors.success
                                : theme.colorScheme.error)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: state.isLastCorrect == true
                              ? colors.success
                              : theme.colorScheme.error,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.isLastCorrect == true
                                ? l10n.lessonCorrectFeedback
                                : l10n.lessonWrongFeedback(item.correctAnswer),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: state.isLastCorrect == true
                                  ? colors.success
                                  : theme.colorScheme.error,
                            ),
                          ),
                          if (item.explanation.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(item.explanation),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: state.isSubmitting
                          ? null
                          : () {
                              _answerCtrl.clear();
                              context
                                  .read<MistakesWorkoutBloc>()
                                  .add(const MistakeNextItemPressed());
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          state.isLastItem ? l10n.commonFinish : l10n.commonNext,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
