import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:microstep_app/core/di/injection_container.dart';
import 'package:microstep_app/core/errors/failures.dart';
import 'package:microstep_app/core/media/device_media_picker.dart';
import 'package:microstep_app/core/navigation/navigation_cubit.dart';
import 'package:microstep_app/core/theme/app_theme.dart';
import 'package:microstep_app/features/auth/domain/entities/user_entity.dart';
import 'package:microstep_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:microstep_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:microstep_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:microstep_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:microstep_app/features/settings/domain/entities/app_settings_entity.dart';
import 'package:microstep_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:microstep_app/features/settings/domain/usecases/settings_usecases.dart';
import 'package:microstep_app/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:microstep_app/features/settings/presentation/pages/account_settings_page.dart';
import 'package:microstep_app/features/settings/presentation/pages/settings_page.dart';
import 'package:microstep_app/features/sync_and_media/domain/repositories/sync_media_repository.dart';
import 'package:microstep_app/features/sync_and_media/domain/usecases/sync_media_usecases.dart';
import 'package:microstep_app/features/sync_and_media/presentation/bloc/offline_sync_bloc.dart';
import 'package:microstep_app/features/courses/data/models/course_models.dart';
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
import 'package:microstep_app/features/courses/presentation/widgets/courses_quick_actions.dart';
import 'package:microstep_app/features/courses/presentation/widgets/lesson_step_progress_bar.dart';
import 'package:microstep_app/features/courses/presentation/widgets/lesson_video_card.dart';
import 'package:microstep_app/features/mistakes/domain/entities/mistake_entities.dart';
import 'package:microstep_app/features/mistakes/domain/repositories/mistakes_repository.dart';
import 'package:microstep_app/features/mistakes/domain/usecases/mistakes_usecases.dart';
import 'package:microstep_app/features/mistakes/presentation/bloc/mistakes_workout_bloc.dart';
import 'package:microstep_app/features/mistakes/presentation/bloc/mistakes_workout_event.dart';
import 'package:microstep_app/features/mistakes/presentation/bloc/mistakes_workout_state.dart';
import 'package:microstep_app/features/profile/data/models/profile_models.dart';
import 'package:microstep_app/features/quizlet/domain/entities/quizlet_entities.dart';
import 'package:microstep_app/features/quizlet/domain/repositories/quizlet_repository.dart';
import 'package:microstep_app/features/quizlet/presentation/bloc/quizlet_study/quizlet_study_bloc.dart';
import 'package:microstep_app/features/quizlet/presentation/bloc/quizlet_study/quizlet_study_event.dart';
import 'package:microstep_app/features/quizlet/presentation/bloc/quizlet_study/quizlet_study_state.dart';
import 'package:microstep_app/features/quizlet/presentation/bloc/smart_import/smart_import_bloc.dart';
import 'package:microstep_app/features/quizlet/presentation/bloc/smart_import/smart_import_event.dart';
import 'package:microstep_app/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

class _MockCoursesRepository extends Mock implements CoursesRepository {}

class _MockQuizletRepository extends Mock implements QuizletRepository {}

class _MockMistakesRepository extends Mock implements MistakesRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockSyncMediaRepository extends Mock implements SyncMediaRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const QuizletSessionSubmitParams(
        moduleId: 'm1',
        mode: QuizletStudyMode.flashcards,
        totalCards: 1,
        learnedCount: 1,
        durationSeconds: 10,
      ),
    );
  });

  group('Core NavigationCubit (3 tabs: Courses, Profile, Cards)', () {
    test('3-tab order is Courses(0), Profile(1), Cards(2)', () {
      expect(MainNavTab.courses.index, 0);
      expect(MainNavTab.profile.index, 1);
      expect(MainNavTab.cards.index, 2);

      final cubit = NavigationCubit();
      expect(cubit.state.selectedTab, MainNavTab.courses);
      expect(cubit.state.selectedIndex, 0);

      cubit.selectTab(MainNavTab.profile);
      expect(cubit.state.selectedIndex, 1);

      cubit.selectIndex(2);
      expect(cubit.state.selectedTab, MainNavTab.cards);

      cubit.setShellNavigationVisible(false);
      expect(cubit.state.isShellNavigationVisible, isFalse);
      cubit.close();
    });
  });

  group('Models & Entities v9 Contracts', () {
    test('CoursesFeedModel parses pinned Continue card and pending mistakes', () {
      final feed = CoursesFeedModel.fromJson({
        'continue_item': {
          'item_type': 'course',
          'id': 'c-1',
          'title': 'Flutter BLoC за 5 минут',
          'subtitle': 'Урок 2: BlocBuilder',
          'progress_percent': 40.0,
          'next_lesson_id': 'l-2',
        },
        'pending_mistakes_count': 3,
        'top_courses': const [],
        'items': const [],
        'total': 0,
      });

      expect(feed.continueItem?.title, 'Flutter BLoC за 5 минут');
      expect(feed.continueItem?.progressPercent, 40.0);
      expect(feed.pendingMistakesCount, 3);
    });

    test('ProfileDashboardModel parses XP level_info & GitHub heatmap 0..4', () {
      final profile = ProfileDashboardModel.fromJson({
        'id': 'u-1',
        'username': 'alex',
        'display_name': 'Alex',
        'bio': 'Microlearner',
        'coins_balance': 250,
        'level_info': {
          'xp_total': 125,
          'level': 2,
          'current_level_xp': 25,
          'next_level_xp': 150,
          'level_progress_percent': 16.7,
          'rank_code': 'explorer',
          'rank_title': 'Исследователь',
        },
        'current_streak': 5,
        'longest_streak': 9,
        'preferred_lang': 'ru',
        'reminder_enabled': true,
        'reminder_time': '20:00',
        'stats': {'total_lessons_completed': 12},
        'heatmap': [
          {
            'study_date': '2026-12-08',
            'lessons_completed': 2,
            'cards_reviewed': 10,
            'mistakes_fixed': 3,
            'minutes_spent': 14,
            'xp_earned': 65,
            'coins_earned': 35,
            'activity_units': 5,
            'intensity_level': 3,
          },
        ],
      });

      expect(profile.levelInfo.rankTitle, 'Исследователь');
      expect(profile.heatmap.single.intensityLevel, 3);
      expect(profile.stats.totalLessonsCompleted, 12);
    });

    test('SmartImportPreviewEntity parses [niko] delimiter and skips bad lines', () {
      final preview = SmartImportPreviewEntity.parseLocally(
        rawText: 'State [niko] Состояние\nInvalid line\nEvent [niko] Событие',
      );
      expect(preview.parsedCount, 2);
      expect(preview.skippedLines, ['Invalid line']);
      expect(preview.cards.first.term, 'State');
      expect(preview.cards.first.definition, 'Состояние');
    });

    test('ModuleMasteryBreakdownEntity computes 3-color ratios accurately', () {
      final now = DateTime.utc(2026, 12, 9);
      final breakdown = ModuleMasteryBreakdownEntity.fromTerms([
        FlashcardTermEntity(
          id: '1',
          moduleId: 'm1',
          term: 'A',
          definition: '1',
          orderIndex: 1,
          masteryStatus: TermMasteryStatus.newTerm,
          createdAt: now,
        ),
        FlashcardTermEntity(
          id: '2',
          moduleId: 'm1',
          term: 'B',
          definition: '2',
          orderIndex: 2,
          masteryStatus: TermMasteryStatus.learning,
          createdAt: now,
        ),
        FlashcardTermEntity(
          id: '3',
          moduleId: 'm1',
          term: 'C',
          definition: '3',
          orderIndex: 3,
          masteryStatus: TermMasteryStatus.mastered,
          createdAt: now,
        ),
        FlashcardTermEntity(
          id: '4',
          moduleId: 'm1',
          term: 'D',
          definition: '4',
          orderIndex: 4,
          masteryStatus: TermMasteryStatus.mastered,
          createdAt: now,
        ),
      ]);

      expect(breakdown.newCount, 1);
      expect(breakdown.learningCount, 1);
      expect(breakdown.masteredCount, 2);
      expect(breakdown.masteredPercent, 50.0);
    });
  });

  group('CoursesFeedBloc & LessonPlayerBloc', () {
    late _MockCoursesRepository coursesRepo;

    setUp(() {
      coursesRepo = _MockCoursesRepository();
    });

    blocTest<CoursesFeedBloc, CoursesFeedState>(
      'emits [Loading, Empty] when feed has no courses',
      build: () {
        when(
          () => coursesRepo.getCoursesFeed(
            query: any(named: 'query'),
            category: any(named: 'category'),
            difficulty: any(named: 'difficulty'),
            sort: any(named: 'sort'),
            mineOnly: any(named: 'mineOnly'),
            limit: any(named: 'limit'),
            offset: any(named: 'offset'),
          ),
        ).thenAnswer(
          (_) async => const Success(CoursesFeedEntity(pendingMistakesCount: 2)),
        );
        return CoursesFeedBloc(
          getCoursesFeed: GetCoursesFeedUseCase(coursesRepo),
        );
      },
      act: (bloc) => bloc.add(const CoursesFeedRequested()),
      expect: () => [
        const CoursesFeedLoading(),
        const CoursesFeedEmpty(pendingMistakesCount: 2),
      ],
    );

    blocTest<LessonPlayerBloc, LessonPlayerState>(
      'records wrong quiz answer into mistakes and exports key_terms to Quizlet',
      build: () {
        final lesson = LessonModel.fromJson({
          'id': 'l-1',
          'course_id': 'c-1',
          'order_index': 1,
          'title': 'BLoC Основы',
          'estimated_minutes': 5,
          'theory_markdown': '# BLoC',
          'image_urls': const [],
          'quizzes': [
            {
              'question': 'Что принимает BLoC на вход?',
              'question_type': 'single_choice',
              'options': ['Events', 'Widgets'],
              'correct_option_index': 0,
              'explanation': 'Events -> BLoC -> States',
            },
          ],
          'key_terms': [
            {'term': 'Event', 'definition': 'Входное событие BLoC'},
          ],
          'reward_coins': 10,
          'created_at': '2026-12-09T10:00:00Z',
        });

        when(
          () => coursesRepo.getLesson(courseId: 'c-1', lessonId: 'l-1'),
        ).thenAnswer((_) async => Success(lesson));

        when(
          () => coursesRepo.completeLesson(
            courseId: 'c-1',
            lessonId: 'l-1',
            score: 0,
            maxScore: 1,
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
              leveledUp: true,
              rankCode: 'explorer',
              rankTitle: 'Исследователь',
              coinsAwarded: 10,
              streakBonusAwarded: 5,
              newCoinsBalance: 115,
              currentStreak: 3,
              courseProgressPercent: 20.0,
              courseCompleted: false,
              mistakesRecorded: 1,
              availableKeyTermsCount: 1,
            ),
          ),
        );

        when(
          () => coursesRepo.saveLessonTermsToModule(
            courseId: 'c-1',
            lessonId: 'l-1',
            targetModuleId: any(named: 'targetModuleId'),
            newModuleTitle: any(named: 'newModuleTitle'),
            folderId: any(named: 'folderId'),
            isPublic: any(named: 'isPublic'),
            customTerms: any(named: 'customTerms'),
          ),
        ).thenAnswer(
          (_) async => const Success(
            ExportedTermsModuleEntity(
              id: 'mod-99',
              title: 'Термины: BLoC Основы',
              termsCount: 1,
              isPublic: false,
            ),
          ),
        );

        return LessonPlayerBloc(repository: coursesRepo);
      },
      act: (bloc) async {
        bloc.add(const LessonPlayerStarted(courseId: 'c-1', lessonId: 'l-1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LessonProceedToQuizPressed());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LessonQuizAnswerSubmitted(selectedOptionIndex: 1));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LessonNextQuestionPressed());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LessonSaveTermsToCardsRequested());
      },
      verify: (bloc) {
        final finalState = bloc.state;
        expect(finalState, isA<LessonPlayerCompleted>());
        final completed = finalState as LessonPlayerCompleted;
        expect(completed.result.mistakesRecorded, 1);
        expect(completed.exportedModule?.id, 'mod-99');
      },
    );
  });

  group('Quizlet SmartImportBloc, QuizletStudyBloc & MistakesWorkoutBloc', () {
    late _MockQuizletRepository quizletRepo;
    late _MockMistakesRepository mistakesRepo;

    setUp(() {
      quizletRepo = _MockQuizletRepository();
      mistakesRepo = _MockMistakesRepository();
    });

    test('SmartImportBloc updates live preview immediately on text paste', () async {
      final bloc = SmartImportBloc(repository: quizletRepo);
      bloc.add(
        const SmartImportInputChanged(
          rawText: 'Cubit [niko] Упрощённый BLoC без событий',
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.preview.parsedCount, 1);
      expect(bloc.state.canCommit, isTrue);
      await bloc.close();
    });

    blocTest<QuizletStudyBloc, QuizletStudyState>(
      'Flashcards study mode grades cards and submits session',
      build: () {
        final now = DateTime.utc(2026, 12, 9);
        final card = FlashcardTermEntity(
          id: 't-1',
          moduleId: 'm-1',
          term: 'Stream',
          definition: 'Поток асинхронных событий',
          orderIndex: 1,
          createdAt: now,
        );
        when(() => quizletRepo.submitStudySession(any())).thenAnswer(
          (_) async => Success(
            QuizletSessionResultEntity(
              sessionId: 's-1',
              learnedCount: 0,
              mistakesCount: 1,
              hardTerms: [card],
              mastery: const ModuleMasteryBreakdownEntity(learningCount: 1),
              xpAwarded: 15,
              newXpTotal: 140,
              level: 2,
              leveledUp: false,
              streakBonusAwarded: 0,
              currentStreak: 3,
              coinsBalance: 115,
            ),
          ),
        );
        return QuizletStudyBloc(repository: quizletRepo);
      },
      act: (bloc) async {
        final now = DateTime.utc(2026, 12, 9);
        bloc.add(
          QuizletStudyStarted(
            moduleId: 'm-1',
            mode: QuizletStudyMode.flashcards,
            preloadedTerms: [
              FlashcardTermEntity(
                id: 't-1',
                moduleId: 'm-1',
                term: 'Stream',
                definition: 'Поток асинхронных событий',
                orderIndex: 1,
                createdAt: now,
              ),
            ],
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const FlashcardFlipped());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const FlashcardGraded(knewIt: false));
      },
      verify: (bloc) {
        expect(bloc.state, isA<QuizletStudyFinished>());
        final finished = bloc.state as QuizletStudyFinished;
        expect(finished.canRepeatHardTerms, isTrue);
        expect(finished.result.mistakesCount, 1);
      },
    );

    blocTest<MistakesWorkoutBloc, MistakesWorkoutState>(
      'MistakesWorkoutBloc emits Empty state when queue has 0 unresolved mistakes',
      build: () {
        when(() => mistakesRepo.getMistakesQueue(limit: 15)).thenAnswer(
          (_) async => const Success(
            MistakesWorkoutQueueEntity(totalUnresolved: 0, items: []),
          ),
        );
        return MistakesWorkoutBloc(
          getMistakesQueue: GetMistakesQueueUseCase(mistakesRepo),
          completeSession: CompleteMistakesSessionUseCase(mistakesRepo),
        );
      },
      act: (bloc) => bloc.add(const MistakesWorkoutRequested()),
      expect: () => [
        const MistakesWorkoutLoading(),
        const MistakesWorkoutEmpty(),
      ],
    );

    blocTest<QuizletStudyBloc, QuizletStudyState>(
      'LearnOverrideCorrectPressed converts wrong written answer to mastered without penalty',
      build: () {
        when(() => quizletRepo.submitStudySession(any())).thenAnswer(
          (_) async => const Success(
            QuizletSessionResultEntity(
              sessionId: 's-override',
              learnedCount: 1,
              mistakesCount: 0,
              hardTerms: [],
              mastery: ModuleMasteryBreakdownEntity(masteredCount: 1),
              xpAwarded: 15,
              newXpTotal: 140,
              level: 2,
              leveledUp: false,
              streakBonusAwarded: 0,
              currentStreak: 3,
              coinsBalance: 115,
            ),
          ),
        );
        return QuizletStudyBloc(repository: quizletRepo);
      },
      act: (bloc) async {
        final now = DateTime.utc(2026, 12, 9);
        bloc.add(
          QuizletStudyStarted(
            moduleId: 'm-1',
            mode: QuizletStudyMode.learn,
            preloadedTerms: [
              FlashcardTermEntity(
                id: 't-1',
                moduleId: 'm-1',
                term: 'Синергия',
                definition: 'Взаимодействие между персонажами',
                orderIndex: 1,
                createdAt: now,
              ),
            ],
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LearnAnswerSubmitted('when they perfect works together'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LearnOverrideCorrectPressed());
      },
      verify: (bloc) {
        verify(
          () => quizletRepo.submitStudySession(
            any(
              that: isA<QuizletSessionSubmitParams>()
                  .having((p) => p.learnedCount, 'learnedCount', 1)
                  .having((p) => p.mistakesCount, 'mistakesCount', 0)
                  .having((p) => p.hardTermIds, 'hardTermIds', isEmpty),
            ),
          ),
        ).called(1);
        expect(bloc.state, isA<QuizletStudyFinished>());
      },
    );
  });

  group('CoursesQuickActionsGrid Redesign', () {
    testWidgets(
      'shows 3 compact actions (Create AI, Create Course, Mistakes) and omits Import Words',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ru'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: CoursesQuickActionsGrid(
                onCreateAiTap: () {},
                onCreateCourseTap: () {},
                onMistakesTap: () {},
                pendingMistakesCount: 2,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Создать с ИИ'), findsOneWidget);
        expect(find.text('Создать курс'), findsOneWidget);
        expect(find.text('Работа над ошибками'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        expect(find.text('Импорт слов'), findsNothing);
      },
    );
  });

  group('SettingsPage Guest Mode', () {
    testWidgets(
      'shows Google-style guest card and hides Logout button in guest mode',
      (tester) async {
        final authRepo = _MockAuthRepository();
        final settingsRepo = _MockSettingsRepository();
        final syncRepo = _MockSyncMediaRepository();

        when(() => authRepo.onSessionExpired)
            .thenAnswer((_) => const Stream<void>.empty());
        when(() => settingsRepo.readLocalSettings()).thenReturn(
          const AppSettingsEntity(
            themeMode: ThemeMode.light,
            localeCode: 'ru',
            reminderEnabled: true,
            reminderTime: '20:00',
            onboardingCompleted: true,
            offlineDownloadsEnabled: true,
          ),
        );
        when(() => syncRepo.pendingSyncCount).thenReturn(0);
        when(() => syncRepo.hasPendingSyncItems).thenReturn(false);
        when(() => syncRepo.cachedCoursesCount).thenReturn(0);
        when(() => syncRepo.cachedModulesCount).thenReturn(0);

        final guestUser = UserEntity(
          id: 'g-1',
          username: 'guest_test',
          displayName: 'Гость',
          isGuest: true,
          coinsBalance: 100,
          currentStreak: 0,
          longestStreak: 0,
          preferredLang: 'ru',
          reminderEnabled: true,
          reminderTime: '20:00',
          createdAt: DateTime.utc(2026, 12, 22),
        );

        final authBloc = AuthBloc(
          repository: authRepo,
          loginUseCase: LoginUseCase(authRepo),
          registerUseCase: RegisterUseCase(authRepo),
          guestLoginUseCase: GuestLoginUseCase(authRepo),
          getCurrentUserUseCase: GetCurrentUserUseCase(authRepo),
          bindEmailUseCase: BindEmailUseCase(authRepo),
          forgotPasswordUseCase: ForgotPasswordUseCase(authRepo),
          resetPasswordUseCase: ResetPasswordUseCase(authRepo),
          logoutUseCase: LogoutUseCase(authRepo),
        )..add(AuthUserSnapshotUpdated(user: guestUser));

        final settingsBloc = SettingsBloc(
          repository: settingsRepo,
          updateThemeMode: UpdateThemeModeUseCase(settingsRepo),
          updateLocale: UpdateLocaleUseCase(settingsRepo),
          updateReminderSettings: UpdateReminderSettingsUseCase(settingsRepo),
        );

        final syncBloc = OfflineSyncBloc(
          repository: syncRepo,
          syncOfflineProgress: SyncOfflineProgressUseCase(syncRepo),
          uploadImageMedia: UploadImageMediaUseCase(syncRepo),
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<SettingsBloc>.value(value: settingsBloc),
              BlocProvider<OfflineSyncBloc>.value(value: syncBloc),
            ],
            child: MaterialApp(
              locale: const Locale('ru'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.lightTheme,
              home: const SettingsPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(find.text('Гостевой режим'), findsOneWidget);
        expect(find.text('Войти'), findsOneWidget);
        expect(find.text('Регистрация'), findsOneWidget);
        expect(find.text('Выйти из аккаунта'), findsNothing);
        expect(find.text('Доступно после входа'), findsOneWidget);
      },
    );
  });

  group('SettingsPage Registered Account Flow', () {
    testWidgets(
      'hides bind email row and opens AccountSettingsPage with profile and password fields',
      (tester) async {
        if (!sl.isRegistered<DeviceMediaPicker>()) {
          sl.registerLazySingleton<DeviceMediaPicker>(DeviceMediaPicker.new);
        }
        final authRepo = _MockAuthRepository();
        final settingsRepo = _MockSettingsRepository();
        final syncRepo = _MockSyncMediaRepository();

        when(() => authRepo.onSessionExpired)
            .thenAnswer((_) => const Stream<void>.empty());
        when(() => settingsRepo.readLocalSettings()).thenReturn(
          const AppSettingsEntity(
            themeMode: ThemeMode.dark,
            localeCode: 'ru',
            reminderEnabled: true,
            reminderTime: '20:00',
            onboardingCompleted: true,
            offlineDownloadsEnabled: true,
          ),
        );
        when(() => syncRepo.pendingSyncCount).thenReturn(0);
        when(() => syncRepo.hasPendingSyncItems).thenReturn(false);
        when(() => syncRepo.cachedCoursesCount).thenReturn(0);
        when(() => syncRepo.cachedModulesCount).thenReturn(1);

        final user = UserEntity(
          id: 'u-201',
          username: 'tomon201',
          displayName: 'tomon201',
          bio: 'Bio text',
          coinsBalance: 150,
          currentStreak: 3,
          longestStreak: 5,
          preferredLang: 'ru',
          reminderEnabled: true,
          reminderTime: '20:00',
          createdAt: DateTime.utc(2026, 12, 22),
        );

        final authBloc = AuthBloc(
          repository: authRepo,
          loginUseCase: LoginUseCase(authRepo),
          registerUseCase: RegisterUseCase(authRepo),
          guestLoginUseCase: GuestLoginUseCase(authRepo),
          getCurrentUserUseCase: GetCurrentUserUseCase(authRepo),
          bindEmailUseCase: BindEmailUseCase(authRepo),
          forgotPasswordUseCase: ForgotPasswordUseCase(authRepo),
          resetPasswordUseCase: ResetPasswordUseCase(authRepo),
          logoutUseCase: LogoutUseCase(authRepo),
        )..add(AuthUserSnapshotUpdated(user: user));

        final settingsBloc = SettingsBloc(
          repository: settingsRepo,
          updateThemeMode: UpdateThemeModeUseCase(settingsRepo),
          updateLocale: UpdateLocaleUseCase(settingsRepo),
          updateReminderSettings: UpdateReminderSettingsUseCase(settingsRepo),
        );

        final syncBloc = OfflineSyncBloc(
          repository: syncRepo,
          syncOfflineProgress: SyncOfflineProgressUseCase(syncRepo),
          uploadImageMedia: UploadImageMediaUseCase(syncRepo),
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<SettingsBloc>.value(value: settingsBloc),
              BlocProvider<OfflineSyncBloc>.value(value: syncBloc),
            ],
            child: MaterialApp(
              locale: const Locale('ru'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.darkTheme,
              home: const SettingsPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(find.text('tomon201'), findsOneWidget);
        expect(find.text('@tomon201'), findsOneWidget);
        expect(find.text('Привязать почту'), findsNothing);

        await tester.tap(find.text('@tomon201'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(find.byType(AccountSettingsPage), findsOneWidget);
        expect(find.text('Данные аккаунта'), findsOneWidget);
        expect(find.text('Отображаемое имя'), findsOneWidget);
        expect(find.text('Логин'), findsOneWidget);
        expect(find.text('Электронная почта (необязательно)'), findsOneWidget);
        expect(find.text('О себе'), findsOneWidget);
        expect(find.text('Сохранить данные'), findsOneWidget);
        expect(find.text('Текущий пароль'), findsOneWidget);
        expect(find.text('Новый пароль'), findsOneWidget);
        expect(find.text('Повторите пароль'), findsOneWidget);
        expect(find.text('Изменить пароль'), findsOneWidget);
      },
    );
  });

  group('Lesson Video Link Support', () {
    test('extractYouTubeId and isValidVideoUrl handle supported formats', () {
      expect(
        LessonVideoCard.extractYouTubeId(
          'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        ),
        'dQw4w9WgXcQ',
      );
      expect(
        LessonVideoCard.extractYouTubeId('https://youtu.be/dQw4w9WgXcQ'),
        'dQw4w9WgXcQ',
      );
      expect(
        LessonVideoCard.extractYouTubeId(
          'https://www.youtube.com/shorts/dQw4w9WgXcQ',
        ),
        'dQw4w9WgXcQ',
      );
      expect(
        LessonVideoCard.extractYouTubeId(
          'https://www.youtube.com/embed/dQw4w9WgXcQ',
        ),
        'dQw4w9WgXcQ',
      );
      expect(
        LessonVideoCard.extractYouTubeId('https://vimeo.com/123456'),
        isNull,
      );

      expect(LessonVideoCard.isValidVideoUrl('https://vimeo.com/123456'), true);
      expect(LessonVideoCard.isValidVideoUrl('http://example.com/v'), true);
      expect(LessonVideoCard.isValidVideoUrl('ftp://example.com/v.mp4'), false);
      expect(LessonVideoCard.isValidVideoUrl('not-a-url'), false);
      expect(LessonVideoCard.isValidVideoUrl(''), false);
    });

    test('LessonModel and LessonSummaryModel parse and serialize video_url / has_video', () {
      final summary = LessonSummaryModel.fromJson({
        'id': 'l-1',
        'order_index': 1,
        'title': 'Intro',
        'estimated_minutes': 5,
        'reward_coins': 10,
        'quizzes_count': 0,
        'has_video': true,
      });
      expect(summary.hasVideo, true);
      expect(summary.toJson()['has_video'], true);

      final lesson = LessonModel.fromJson({
        'id': 'l-1',
        'course_id': 'c-1',
        'order_index': 1,
        'title': 'Video Only',
        'estimated_minutes': 5,
        'theory_markdown': '',
        'video_url': 'https://vimeo.com/123456',
      });
      expect(lesson.hasVideo, true);
      expect(lesson.hasTheoryContent, true);
      expect(lesson.toJson()['video_url'], 'https://vimeo.com/123456');

      final clearedDraft = LessonDraftInput.fromLesson(lesson).copyWith(
        clearVideoUrl: true,
      );
      expect(clearedDraft.videoUrl, isNull);
      expect(LessonModel.draftToJson(clearedDraft)['video_url'], '');
    });

    testWidgets('LessonTheoryStepView renders LessonVideoCard when videoUrl is set', (tester) async {
      final lesson = LessonEntity(
        id: 'l-v1',
        courseId: 'c-1',
        orderIndex: 1,
        title: 'Видео-урок',
        estimatedMinutes: 5,
        theoryMarkdown: '',
        videoUrl: 'https://vimeo.com/123456',
        createdAt: DateTime.utc(2026, 12, 23),
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: LessonTheoryStepView(
                lesson: lesson,
                hasQuizzes: false,
                onContinue: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(LessonVideoCard), findsOneWidget);
      expect(find.text('Смотреть видео'), findsOneWidget);
      expect(find.text('vimeo.com'), findsWidgets);
    });
  });
}
