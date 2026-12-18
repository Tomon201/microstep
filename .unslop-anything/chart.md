# Chart

Stack: Flutter (Dart ^3.10.7), flutter_bloc ^9.1.2, Clean Architecture, get_it (`injection_container.dart`), Hive (`hive_ce`), flutter_localizations (RU/KK/EN), REST contract in `docs/api_contract.md`
Platforms: Android, iOS, Web, Desktop (4-tab shell explicitly requested by user: `Home`, `Courses`, `Cards`, `Profile`; native Material 3 `NavigationBar` on mobile `< 800px` and `NavigationRail` + max-width container on Web/Desktop `>= 800px`)
Visits: on

## Top tasks
1. Open `HomeDashboardPage` to resume the last studied course/lesson/module («Продолжить последний», hidden if no history), review daily study statistics chart (tap opens `ActivityCalendarPage(initialTab: 1)`), or view the read-only courses preview (no course creation or quick actions on Home).
2. Browse, filter (`All / Mine / Saved`), and search courses on `CoursesFeedPage`, then study in `CourseDetailPage` -> `LessonPlayerPage` (with written-answer self-grading override).
3. Study Quizlet flashcard decks (`Flashcards / Learn / Match / Test`, with written-answer self-grading override) on `FoldersPage` (Cards tab) -> `ModuleDetailPage` -> `QuizletStudyPage`.
4. Track streak, chart-first statistics, activity heatmap, achievements, course progress, and settings on `ProfilePage`.

## Users and context
Learners taking 5-minute micro-lessons and reviewing flashcards daily on mobile (one-handed, portrait) as well as Web/Desktop, in both Light and Dark modes across Russian, Kazakh, and English locales.

## Brand
- Color: Deep Teal `#0D9488` (light) / Bright Teal `#14B8A6` (dark), Secondary Amber `#F59E0B`, Light bg `#FAF9F6`, Light surface `#FFFFFF`, Light surfaceMuted `#F2F0EB`, Dark bg `#0E1314`, Dark surface `#171E20`, Dark surfaceMuted `#1D2629`. Always accessed via `Theme.of(context)`, `ColorScheme`, and `context.microstepColors` (`AppColors`). Never hardcode colors in widgets.
- Type: Platform/Material 3 scale via `Theme.of(context).textTheme` with `FontFeature.tabularFigures()` for counters and metrics.
- Copy: 100% localized via `AppLocalizations` (`app_ru.arb`, `app_kk.arb`, `app_en.arb`). Zero hardcoded user-facing strings; avoid em-dashes in ARB copy.
- Keep: Deep Teal brand accent, 4-tab navigation (`Home`, `Courses`, `Cards`, `Profile`), unified `NotificationsBellButton` + `SettingsHeaderButton` across tabs, minimalist `HomeDashboardPage` without course creation or quick actions, self-grading overrides in `QuizletStudyPage` and `LessonPlayerPage`, chart-first statistics, v11 Light & Dark palette tokens tested by `stage2_foundation_test.dart`.
- Style: none

## Accepted
- `stage2_foundation_test.dart` Dark theme assertions (`0xFF0E1314`, `0xFF171E20`, `0xFF14B8A6`): verified brand tokens, 2026-12-14.
- `sparkle-icon` (`Icons.auto_awesome_rounded`): semantically denotes AI-generated courses, 2026-12-14.
- `status-dot`: `NotificationsBellButton` badge dot (paired with bell vs bell-off icon) and `MasteryProgressBar` legend (paired with text labels), 2026-12-14.
- `welcome-back`: `homeGreeting` ("Hi, {name}!") scoped to `HomeDashboardPage` only, 2026-12-14.
- `unvirtualized-list`: bounded form/detail scroll containers (`SingleChildScrollView` / short `ListView`); primary catalog lists use `ListView.separated` / `GridView.builder`, 2026-12-14.

## Off limits
- Business logic, BLoC/repository contracts, API contract (`docs/api_contract.md`).
- Onboarding test copy strings (`onboardingSlide1Title..3`, `commonNext`, `onboardingStartButton`).
