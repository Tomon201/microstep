import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/matching_pairs_widget.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../mistakes/presentation/pages/mistakes_workout_page.dart';
import '../../domain/entities/lesson_entities.dart';
import '../bloc/lesson_player/lesson_player_bloc.dart';
import '../bloc/lesson_player/lesson_player_event.dart';
import '../bloc/lesson_player/lesson_player_state.dart';
import '../widgets/lesson_completion_view.dart';
import '../widgets/lesson_quiz_task_widgets.dart';
import '../widgets/lesson_step_progress_bar.dart';

/// Lesson Player (Stage 3B):
/// - Segmented step progress bar + smooth `AnimatedSwitcher` transitions.
/// - Theory phase (markdown, code blocks, `examples`, `keyTerms`).
/// - 3 Task Types: Quiz (choice/text), Matching Pairs (`MatchingPairsWidget`),
///   and Free-Response Self-Check («Я ответил верно» / «Была ошибка»).
/// - Automatic mistake recording for «Работа над ошибками».
/// - Completion screen with confetti, `₸` coins, streak 🔥, accuracy & next lesson.
class LessonPlayerPage extends StatelessWidget {
  const LessonPlayerPage({
    super.key,
    required this.courseId,
    required this.lessonId,
    this.courseTitle,
    this.courseLessons,
  });

  final String courseId;
  final String lessonId;
  final String? courseTitle;
  final List<LessonSummaryEntity>? courseLessons;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LessonPlayerBloc>(
      create: (_) => sl<LessonPlayerBloc>()
        ..add(
          LessonPlayerStarted(
            courseId: courseId,
            lessonId: lessonId,
            courseTitle: courseTitle,
            courseLessons: courseLessons,
            fetchCourseContextIfMissing: courseLessons == null,
          ),
        ),
      child: _LessonPlayerView(
        courseId: courseId,
        lessonId: lessonId,
        courseTitle: courseTitle,
        courseLessons: courseLessons,
      ),
    );
  }
}

class _LessonPlayerView extends StatefulWidget {
  const _LessonPlayerView({
    required this.courseId,
    required this.lessonId,
    this.courseTitle,
    this.courseLessons,
  });

  final String courseId;
  final String lessonId;
  final String? courseTitle;
  final List<LessonSummaryEntity>? courseLessons;

  @override
  State<_LessonPlayerView> createState() => _LessonPlayerViewState();
}

class _LessonPlayerViewState extends State<_LessonPlayerView> {
  int? _selectedSingleIndex;
  final Set<int> _selectedMultiIndices = {};
  final _textAnswerController = TextEditingController();
  Map<int, int> _matchedPairIndices = {};
  bool _hasCompletedAnyLesson = false;
  int _wrongShakeTrigger = 0;
  bool _wasChecked = false;

  @override
  void dispose() {
    _textAnswerController.dispose();
    super.dispose();
  }

  void _resetQuestionInputs() {
    _selectedSingleIndex = null;
    _selectedMultiIndices.clear();
    _textAnswerController.clear();
    _matchedPairIndices = {};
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

  String _resolveAppBarTitle(AppLocalizations l10n, LessonPlayerState state) {
    if (state is LessonPlayerInProgress) {
      final pos = state.lessonPositionInCourse;
      final total = state.totalCourseLessons;
      if (pos != null && total != null && total > 0) {
        return l10n.lessonStepProgress(pos, total);
      }
      return state.lesson.title.trim().isNotEmpty
          ? state.lesson.title
          : l10n.lessonTheoryTitle;
    }
    if (state is LessonPlayerCompleted) {
      return state.result.courseCompleted
          ? l10n.courseCompletedTitle
          : l10n.lessonCompletedTitle;
    }
    return l10n.lessonTheoryTitle;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<LessonPlayerBloc, LessonPlayerState>(
      listener: (context, state) {
        if (state is LessonPlayerInProgress) {
          final isNewlyWrong = state.isCurrentQuestionChecked &&
              !_wasChecked &&
              state.isLastAnswerCorrect == false;
          _wasChecked = state.isCurrentQuestionChecked;
          if (isNewlyWrong) {
            setState(() => _wrongShakeTrigger++);
          }
        } else {
          _wasChecked = false;
        }
        if (state is LessonPlayerCompleted) {
          _hasCompletedAnyLesson = true;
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
        return PopScope(
          canPop: !_hasCompletedAnyLesson,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && mounted) {
              Navigator.of(context).pop(true);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: l10n.commonCancel,
                icon: const Icon(Icons.close_rounded),
                onPressed: () =>
                    Navigator.of(context).pop(_hasCompletedAnyLesson),
              ),
              title: Text(_resolveAppBarTitle(l10n, state)),
            ),
            body: _buildBody(context, state),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, LessonPlayerState state) {
    final l10n = AppLocalizations.of(context);

    final Widget body;
    if (state is LessonPlayerLoading) {
      body = const AdaptiveContentContainer(
        key: ValueKey<String>('lesson_loading'),
        maxWidth: 760,
        child: SkeletonListView(itemCount: 3),
      );
    } else if (state is LessonPlayerError) {
      body = ErrorStateView(
        key: const ValueKey<String>('lesson_error'),
        message: state.message,
        onRetry: () => context.read<LessonPlayerBloc>().add(
              LessonPlayerStarted(
                courseId: widget.courseId,
                lessonId: widget.lessonId,
                courseTitle: widget.courseTitle,
                courseLessons: widget.courseLessons,
                fetchCourseContextIfMissing: widget.courseLessons == null,
              ),
            ),
      );
    } else if (state is LessonPlayerEmpty) {
      body = EmptyStateView(
        key: const ValueKey<String>('lesson_empty'),
        icon: Icons.menu_book_outlined,
        title: l10n.lessonEmptyContentTitle,
        ctaLabel: state.nextLesson != null
            ? l10n.lessonNextLessonButton
            : l10n.lessonToCourseButton,
        onCtaPressed: () {
          final next = state.nextLesson;
          if (next != null) {
            _resetQuestionInputs();
            context.read<LessonPlayerBloc>().add(
                  LessonPlayerStarted(
                    courseId: widget.courseId,
                    lessonId: next.id,
                  ),
                );
          } else {
            Navigator.of(context).pop(_hasCompletedAnyLesson);
          }
        },
      );
    } else if (state is LessonPlayerInProgress) {
      body = KeyedSubtree(
        key: const ValueKey<String>('lesson_in_progress'),
        child: _buildInProgressPhase(context, state),
      );
    } else if (state is LessonPlayerCompleted) {
      body = LessonCompletionView(
        key: const ValueKey<String>('lesson_completed'),
        state: state,
        onExportTerms: () => _showExportTermsDialog(context, state.lesson),
        onOpenMistakesWorkout: () {
          Navigator.of(context).push(
            AppPageRoute(builder: (_) => const MistakesWorkoutPage()),
          );
        },
        onNextLesson: (nextLesson) {
          _resetQuestionInputs();
          context.read<LessonPlayerBloc>().add(
                LessonPlayerStarted(
                  courseId: state.lesson.courseId,
                  lessonId: nextLesson.id,
                  courseTitle: state.courseTitle,
                  courseLessons: state.courseLessons,
                ),
              );
        },
        onBackToCourse: () => Navigator.of(context).pop(true),
      );
    } else {
      body = const SizedBox.shrink(key: ValueKey<String>('lesson_idle'));
    }

    return AppAnimatedSwitch(alignment: Alignment.topCenter, child: body);
  }

  Widget _buildInProgressPhase(
    BuildContext context,
    LessonPlayerInProgress state,
  ) {
    final stepKey = state.phase == LessonStudyPhase.theory
        ? ValueKey('theory_${state.lesson.id}')
        : ValueKey('quiz_${state.lesson.id}_${state.currentQuizIndex}');

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 740,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LessonStepProgressBar(
              currentStep: state.currentStep,
              totalSteps: state.totalSteps,
            ),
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
                key: stepKey,
                child: state.phase == LessonStudyPhase.theory
                    ? LessonTheoryStepView(
                        lesson: state.lesson,
                        hasQuizzes: state.hasQuizzes,
                        onContinue: () {
                          _resetQuestionInputs();
                          context
                              .read<LessonPlayerBloc>()
                              .add(const LessonProceedToQuizPressed());
                        },
                      )
                    : ShakeWidget(
                        trigger: _wrongShakeTrigger,
                        child: _buildQuizTask(context, state),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizTask(BuildContext context, LessonPlayerInProgress state) {
    final question = state.currentQuestion;
    if (question == null) return const SizedBox.shrink();

    final isSubmitting = state.phase == LessonStudyPhase.submitting;

    if (question.questionType == QuizQuestionType.matching) {
      return _buildMatchingTask(context, state, question, isSubmitting);
    }

    if (question.questionType == QuizQuestionType.selfCheck) {
      return LessonSelfCheckTaskView(
        question: question,
        answerController: _textAnswerController,
        isReferenceRevealed: state.isReferenceAnswerRevealed,
        isChecked: state.isCurrentQuestionChecked,
        isLastAnswerCorrect: state.isLastAnswerCorrect,
        isLastQuestion: state.isLastQuestion,
        isSubmitting: isSubmitting,
        onRevealReference: () => context.read<LessonPlayerBloc>().add(
              LessonSelfCheckAnswerRevealed(
                typedText: _textAnswerController.text,
              ),
            ),
        onSelfGrade: (passed) => context.read<LessonPlayerBloc>().add(
              LessonQuizAnswerSubmitted(
                typedText: _textAnswerController.text,
                selfCheckPassed: passed,
              ),
            ),
        onNextPressed: () {
          _resetQuestionInputs();
          context
              .read<LessonPlayerBloc>()
              .add(const LessonNextQuestionPressed());
        },
      );
    }

    return LessonChoiceTaskView(
      question: question,
      selectedSingleIndex: _selectedSingleIndex,
      selectedMultiIndices: _selectedMultiIndices,
      textController: _textAnswerController,
      isChecked: state.isCurrentQuestionChecked,
      isLastAnswerCorrect: state.isLastAnswerCorrect,
      isLastQuestion: state.isLastQuestion,
      isSubmitting: isSubmitting,
      onSingleSelected: (i) => setState(() => _selectedSingleIndex = i),
      onMultiToggled: (i, selected) => setState(() {
        if (selected) {
          _selectedMultiIndices.add(i);
        } else {
          _selectedMultiIndices.remove(i);
        }
      }),
      onCheckPressed: () {
        context.read<LessonPlayerBloc>().add(
              LessonQuizAnswerSubmitted(
                selectedOptionIndex: _selectedSingleIndex,
                selectedOptionIndices: _selectedMultiIndices.toList(),
                typedText: _textAnswerController.text,
              ),
            );
      },
      onNextPressed: () {
        _resetQuestionInputs();
        context.read<LessonPlayerBloc>().add(const LessonNextQuestionPressed());
      },
      onOverrideCorrectPressed: () {
        _resetQuestionInputs();
        context
            .read<LessonPlayerBloc>()
            .add(const LessonOverrideAnswerCorrectPressed());
      },
    );
  }

  Widget _buildMatchingTask(
    BuildContext context,
    LessonPlayerInProgress state,
    QuizQuestionEntity question,
    bool isSubmitting,
  ) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final activeConnections = state.isCurrentQuestionChecked
        ? state.lastMatchedPairIndices
        : _matchedPairIndices;

    final pairItems = [
      for (var i = 0; i < question.pairs.length; i++)
        MatchingPairData(
          id: '$i',
          left: question.pairs[i].left,
          right: question.pairs[i].right,
        ),
    ];

    final allPaired = question.pairs.isNotEmpty &&
        _matchedPairIndices.length == question.pairs.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          question.question.trim().isNotEmpty
              ? question.question
              : l10n.lessonMatchingTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        MatchingPairsWidget(
          pairs: pairItems,
          connections: activeConnections,
          isChecked: state.isCurrentQuestionChecked,
          shuffleSeed: state.lesson.id.hashCode ^ state.currentQuizIndex,
          instructionText: l10n.lessonMatchingInstruction,
          onConnectionsChanged: (next) {
            setState(() => _matchedPairIndices = next);
          },
        ),
        const SizedBox(height: 18),
        if (!state.isCurrentQuestionChecked)
          FilledButton(
            onPressed: (isSubmitting || !allPaired)
                ? null
                : () {
                    context.read<LessonPlayerBloc>().add(
                          LessonQuizAnswerSubmitted(
                            matchedPairIndices: Map<int, int>.from(
                              _matchedPairIndices,
                            ),
                          ),
                        );
                  },
            child: Text(l10n.commonCheck),
          )
        else
          LessonFeedbackBanner(
            isCorrect: state.isLastAnswerCorrect == true,
            feedbackTitle: state.isLastAnswerCorrect == true
                ? l10n.lessonCorrectFeedback
                : l10n.lessonMatchingWrongFeedback,
            explanation: question.explanation,
            isLastQuestion: state.isLastQuestion,
            isSubmitting: isSubmitting,
            onNextPressed: () {
              _resetQuestionInputs();
              context
                  .read<LessonPlayerBloc>()
                  .add(const LessonNextQuestionPressed());
            },
          ),
      ],
    );
  }
}
