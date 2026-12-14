import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:microstep_app/core/errors/failures.dart';
import 'package:microstep_app/core/theme/app_theme.dart';
import 'package:microstep_app/core/widgets/matching_pairs_widget.dart';
import 'package:microstep_app/features/courses/data/models/lesson_models.dart';
import 'package:microstep_app/features/courses/domain/entities/course_entities.dart';
import 'package:microstep_app/features/courses/domain/entities/lesson_entities.dart';
import 'package:microstep_app/features/courses/domain/repositories/courses_repository.dart';
import 'package:microstep_app/features/courses/domain/usecases/courses_usecases.dart';
import 'package:microstep_app/features/courses/presentation/bloc/courses_feed/courses_feed_bloc.dart';
import 'package:microstep_app/features/courses/presentation/bloc/courses_feed/courses_feed_event.dart';
import 'package:microstep_app/features/courses/presentation/bloc/courses_feed/courses_feed_state.dart';
import 'package:microstep_app/features/courses/presentation/bloc/lesson_player/lesson_player_bloc.dart';
import 'package:microstep_app/features/courses/presentation/bloc/lesson_player/lesson_player_event.dart';
import 'package:microstep_app/features/courses/presentation/bloc/lesson_player/lesson_player_state.dart';
import 'package:microstep_app/features/mistakes/domain/entities/mistake_entities.dart';
import 'package:microstep_app/features/mistakes/domain/repositories/mistakes_repository.dart';
import 'package:microstep_app/features/mistakes/domain/usecases/mistakes_usecases.dart';
import 'package:microstep_app/features/mistakes/presentation/bloc/mistakes_workout_bloc.dart';
import 'package:microstep_app/features/mistakes/presentation/bloc/mistakes_workout_event.dart';
import 'package:microstep_app/features/mistakes/presentation/bloc/mistakes_workout_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockCoursesRepository extends Mock implements CoursesRepository {}

class _MockMistakesRepository extends Mock implements MistakesRepository {}

void main() {
  group('Stage 3B: LessonPlayerBloc (3 task types, mistakes & nextLesson)', () {
    late _MockCoursesRepository coursesRepo;

    setUp(() {
      coursesRepo = _MockCoursesRepository();
    });

    blocTest<LessonPlayerBloc, LessonPlayerState>(
      'handles single_choice, matching, self_check, records mistakes and resolves nextLesson',
      build: () {
        final lesson = LessonModel.fromJson({
          'id': 'l-1',
          'course_id': 'c-1',
          'order_index': 1,
          'title': 'Алгоритмы и структуры',
          'lesson_type': 'practice',
          'estimated_minutes': 5,
          'theory_markdown': 'Краткая теория.\n```dart\nprint("ok");\n```',
          'examples': [
            {
              'title': 'Пример кода',
              'code': 'final x = 1;',
              'language': 'dart',
              'explanation': 'Объявление переменной',
            },
          ],
          'quizzes': [
            {
              'question': 'Что такое O(1)?',
              'question_type': 'single_choice',
              'options': ['Константное время', 'Линейное время'],
              'correct_option_index': 0,
              'explanation': 'Время не зависит от N.',
            },
            {
              'question': 'Соотнеси термины',
              'question_type': 'matching',
              'pairs': [
                {'left': 'Алгоритм', 'right': 'Последовательность шагов'},
                {'left': 'Переменная', 'right': 'Область памяти'},
              ],
              'explanation': 'Базовые определения.',
            },
            {
              'question': 'Объясните своими словами принцип FIFO.',
              'question_type': 'self_check',
              'reference_answer': 'Первый вошёл — первый вышел (очередь).',
              'explanation': 'FIFO используется в очередях.',
            },
          ],
          'key_terms': [
            {'term': 'Алгоритм', 'definition': 'Последовательность шагов'},
          ],
          'reward_coins': 15,
          'created_at': '2026-12-12T10:00:00Z',
        });

        when(
          () => coursesRepo.getLesson(courseId: 'c-1', lessonId: 'l-1'),
        ).thenAnswer((_) async => Success(lesson));

        when(
          () => coursesRepo.completeLesson(
            courseId: 'c-1',
            lessonId: 'l-1',
            score: 2,
            maxScore: 3,
            timeSpentSeconds: any(named: 'timeSpentSeconds'),
            mistakes: any(named: 'mistakes'),
          ),
        ).thenAnswer(
          (_) async => const Success(
            LessonCompletionResultEntity(
              lessonId: 'l-1',
              courseId: 'c-1',
              firstTimeCompleted: true,
              xpAwarded: 25,
              newXpTotal: 125,
              level: 2,
              leveledUp: false,
              rankCode: 'explorer',
              rankTitle: 'Исследователь',
              coinsAwarded: 15,
              streakBonusAwarded: 5,
              newCoinsBalance: 120,
              currentStreak: 4,
              courseProgressPercent: 50.0,
              courseCompleted: false,
              accuracyPercent: 66.7,
              streakUpdatedToday: true,
              unlockedAchievementTitles: ['Первый шаг'],
              mistakesRecorded: 1,
              availableKeyTermsCount: 1,
            ),
          ),
        );

        return LessonPlayerBloc(repository: coursesRepo);
      },
      act: (bloc) async {
        const courseLessons = [
          LessonSummaryEntity(
            id: 'l-1',
            orderIndex: 1,
            title: 'Алгоритмы и структуры',
            estimatedMinutes: 5,
            rewardCoins: 15,
            quizzesCount: 3,
          ),
          LessonSummaryEntity(
            id: 'l-2',
            orderIndex: 2,
            title: 'Стек и очередь',
            estimatedMinutes: 5,
            rewardCoins: 15,
            quizzesCount: 2,
          ),
        ];

        bloc.add(
          const LessonPlayerStarted(
            courseId: 'c-1',
            lessonId: 'l-1',
            courseTitle: 'Основы CS',
            courseLessons: courseLessons,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LessonProceedToQuizPressed());
        await Future<void>.delayed(Duration.zero);

        // Task 1 (single_choice) — correct
        bloc.add(const LessonQuizAnswerSubmitted(selectedOptionIndex: 0));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LessonNextQuestionPressed());
        await Future<void>.delayed(Duration.zero);

        // Task 2 (matching) — correct
        bloc.add(
          const LessonQuizAnswerSubmitted(
            matchedPairIndices: {0: 0, 1: 1},
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LessonNextQuestionPressed());
        await Future<void>.delayed(Duration.zero);

        // Task 3 (self_check) — reveal then self-grade wrong -> recorded mistake
        bloc.add(const LessonSelfCheckAnswerRevealed(typedText: 'Не уверен'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const LessonQuizAnswerSubmitted(
            typedText: 'Не уверен',
            selfCheckPassed: false,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LessonNextQuestionPressed());
      },
      verify: (bloc) {
        expect(bloc.state, isA<LessonPlayerCompleted>());
        final completed = bloc.state as LessonPlayerCompleted;
        expect(completed.score, 2);
        expect(completed.maxScore, 3);
        expect(completed.mistakesCount, 1);
        expect(completed.result.coinsAwarded, 15);
        expect(completed.result.currentStreak, 4);
        expect(completed.result.accuracyPercent, 66.7);
        expect(completed.nextLesson?.id, 'l-2');
      },
    );
  });

  group('Stage 3B: MatchingPairsWidget', () {
    testWidgets('connects left & right cards on tap and draws CustomPaint lines',
        (tester) async {
      Map<int, int> connections = {};
      const pairs = [
        MatchingPairData(id: '1', left: 'Алгоритм', right: 'Шаги решения'),
        MatchingPairData(id: '2', left: 'Переменная', right: 'Область памяти'),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => MatchingPairsWidget(
                pairs: pairs,
                connections: connections,
                shuffleSeed: 7,
                onConnectionsChanged: (next) {
                  setState(() => connections = next);
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Алгоритм'), findsOneWidget);
      expect(find.text('Шаги решения'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);

      await tester.tap(find.text('Алгоритм'));
      await tester.pump();
      await tester.tap(find.text('Шаги решения'));
      await tester.pumpAndSettle();

      expect(connections[0], 0);
    });
  });

  group('Stage 3B: MistakesWorkoutBloc & Home pendingMistakesCount sync', () {
    late _MockMistakesRepository mistakesRepo;
    late _MockCoursesRepository coursesRepo;
    late StreamController<int> pendingStreamCtrl;

    setUp(() {
      mistakesRepo = _MockMistakesRepository();
      coursesRepo = _MockCoursesRepository();
      pendingStreamCtrl = StreamController<int>.broadcast();
      when(() => mistakesRepo.pendingMistakesCountStream)
          .thenAnswer((_) => pendingStreamCtrl.stream);
    });

    tearDown(() async {
      await pendingStreamCtrl.close();
    });

    blocTest<MistakesWorkoutBloc, MistakesWorkoutState>(
      'supports self-evaluation on free-form mistakes and completes session',
      build: () {
        final mistake = MistakeItemEntity(
          id: 'm-1',
          sourceType: MistakeSourceType.lessonQuiz,
          prompt: 'Что такое FIFO?',
          correctAnswer: 'Первый вошёл — первый вышел',
          userAnswer: 'Не знаю',
          createdAt: DateTime.utc(2026, 12, 12),
        );
        when(() => mistakesRepo.getMistakesQueue(limit: 15)).thenAnswer(
          (_) async => Success(
            MistakesWorkoutQueueEntity(
              totalUnresolved: 1,
              items: [mistake],
            ),
          ),
        );
        when(
          () => mistakesRepo.completeMistakesSession(
            resolvedMistakeIds: ['m-1'],
            stillWrongMistakeIds: const [],
            durationSeconds: any(named: 'durationSeconds'),
          ),
        ).thenAnswer(
          (_) async => const Success(
            MistakesSessionCompleteResultEntity(
              resolvedCount: 1,
              remainingUnresolved: 0,
              xpAwarded: 20,
              newXpTotal: 145,
              level: 2,
              leveledUp: false,
              rankCode: 'explorer',
              rankTitle: 'Исследователь',
              streakBonusAwarded: 0,
              currentStreak: 4,
              coinsBalance: 120,
            ),
          ),
        );

        return MistakesWorkoutBloc(
          getMistakesQueue: GetMistakesQueueUseCase(mistakesRepo),
          completeSession: CompleteMistakesSessionUseCase(mistakesRepo),
        );
      },
      act: (bloc) async {
        bloc.add(const MistakesWorkoutRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const MistakeSelfEvaluated(isCorrect: true));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const MistakeNextItemPressed());
      },
      verify: (bloc) {
        expect(bloc.state, isA<MistakesWorkoutCompleted>());
        final done = bloc.state as MistakesWorkoutCompleted;
        expect(done.result.resolvedCount, 1);
        expect(done.result.remainingUnresolved, 0);
      },
    );

    blocTest<CoursesFeedBloc, CoursesFeedState>(
      'updates pendingMistakesCount when MistakesRepository stream emits',
      build: () {
        when(
          () => coursesRepo.getCoursesFeed(
            query: any(named: 'query'),
            category: any(named: 'category'),
            difficulty: any(named: 'difficulty'),
            sort: any(named: 'sort'),
            mineOnly: any(named: 'mineOnly'),
            bookmarked: any(named: 'bookmarked'),
            limit: any(named: 'limit'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer(
          (_) async => const Success(
            CoursesFeedEntity(pendingMistakesCount: 3),
          ),
        );

        return CoursesFeedBloc(
          getCoursesFeed: GetCoursesFeedUseCase(coursesRepo),
          mistakesRepository: mistakesRepo,
        );
      },
      act: (bloc) async {
        bloc.add(const CoursesFeedRequested());
        await Future<void>.delayed(Duration.zero);
        pendingStreamCtrl.add(0);
      },
      expect: () => [
        const CoursesFeedLoading(),
        const CoursesFeedEmpty(pendingMistakesCount: 3),
        const CoursesFeedEmpty(pendingMistakesCount: 0),
      ],
    );

    blocTest<LessonPlayerBloc, LessonPlayerState>(
      'LessonOverrideAnswerCorrectPressed clears mistake and awards score for written answer',
      build: () {
        final lesson = LessonModel.fromJson({
          'id': 'l-override',
          'course_id': 'c-1',
          'order_index': 1,
          'title': 'Синергия',
          'lesson_type': 'practice',
          'estimated_minutes': 5,
          'theory_markdown': '',
          'quizzes': [
            {
              'question': 'Что такое синергия в контексте команды?',
              'question_type': 'text_input',
              'correct_answer': 'Взаимодействие между персонажами',
              'explanation': 'Синергия - это взаимодействие для общей цели.',
            },
          ],
          'key_terms': const [],
          'reward_coins': 10,
          'created_at': '2026-12-12T10:00:00Z',
        });

        when(
          () => coursesRepo.getLesson(
            courseId: 'c-1',
            lessonId: 'l-override',
          ),
        ).thenAnswer((_) async => Success(lesson));

        when(
          () => coursesRepo.completeLesson(
            courseId: 'c-1',
            lessonId: 'l-override',
            score: 1,
            maxScore: 1,
            timeSpentSeconds: any(named: 'timeSpentSeconds'),
            mistakes: any(named: 'mistakes'),
          ),
        ).thenAnswer(
          (_) async => const Success(
            LessonCompletionResultEntity(
              lessonId: 'l-override',
              courseId: 'c-1',
              firstTimeCompleted: true,
              xpAwarded: 20,
              newXpTotal: 145,
              level: 2,
              leveledUp: false,
              rankCode: 'explorer',
              rankTitle: 'Исследователь',
              coinsAwarded: 10,
              streakBonusAwarded: 0,
              newCoinsBalance: 130,
              currentStreak: 4,
              courseProgressPercent: 100.0,
              courseCompleted: true,
              accuracyPercent: 100.0,
              streakUpdatedToday: true,
              unlockedAchievementTitles: [],
              mistakesRecorded: 0,
              availableKeyTermsCount: 0,
            ),
          ),
        );

        return LessonPlayerBloc(repository: coursesRepo);
      },
      act: (bloc) async {
        bloc.add(
          const LessonPlayerStarted(
            courseId: 'c-1',
            lessonId: 'l-override',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const LessonQuizAnswerSubmitted(
            typedText: 'when they perfect works together',
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LessonOverrideAnswerCorrectPressed());
      },
      verify: (bloc) {
        expect(bloc.state, isA<LessonPlayerCompleted>());
        final completed = bloc.state as LessonPlayerCompleted;
        expect(completed.score, 1);
        expect(completed.mistakesCount, 0);
        verify(
          () => coursesRepo.completeLesson(
            courseId: 'c-1',
            lessonId: 'l-override',
            score: 1,
            maxScore: 1,
            timeSpentSeconds: any(named: 'timeSpentSeconds'),
            mistakes: const [],
          ),
        ).called(1);
      },
    );
  });
}
