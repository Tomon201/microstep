# Chart

Stack: Flutter (Dart ^3.10.7), flutter_bloc ^9.1.2, Clean Architecture, get_it, Hive (hive_ce), flutter_localizations (RU/KK/EN), REST contract in docs/api_contract.md
Platforms: Android, iOS, Web, Desktop (adaptive BottomNavigationBar with centered Profile tab on mobile; NavigationRail + max-width container on Web/Desktop)
Visits: on

## Top tasks
1. Continue a 5-minute micro-lesson or create a course (manual or AI) starting on CoursesFeedPage.
2. Study Quizlet flashcard decks (Flashcards / Learn / Match / Test) starting on FoldersPage -> ModuleDetailPage -> QuizletStudyPage.
3. Track daily streak, chart-first learning statistics, coins, and profile settings on ProfilePage.

## Users and context
Learners taking 5-minute micro-lessons and reviewing flashcards daily on mobile (one-handed, portrait) as well as Web/Desktop, in both Light and Dark modes across Russian, Kazakh, and English locales.

## Brand
- Color: Deep Teal `#0D9488` (light) / Bright Teal `#14B8A6` (dark), Secondary Amber `#F59E0B`, Light bg `#FAF9F6`, Light surface `#FFFFFF`, Dark bg `#0E1314`, Dark surface `#171E20`. Always accessed via `Theme.of(context)`, `ColorScheme`, and `context.microstepColors` (`AppColors`). Never hardcode colors in widgets.
- Type: Platform/Material 3 scale via `Theme.of(context).textTheme` with tabular figures for counters and metrics.
- Copy: 100% localized via `AppLocalizations` (`app_ru.arb`, `app_kk.arb`, `app_en.arb`). Zero hardcoded user-facing strings.
- Keep: Deep Teal brand accent, 3-tab shell with centered Profile tab, v11 Light & Dark palette tokens tested by `stage2_foundation_test.dart`.
- Style: none

## Accepted
- `stage2_foundation_test.dart` Dark theme assertions (`0xFF0E1314`, `0xFF171E20`, `0xFF14B8A6`): verified brand tokens, 2026-12-14.

## Off limits
- Business logic, BLoC/repository contracts, API contract (`docs/api_contract.md`).
- Onboarding test copy strings (`onboardingTitle1..3`, `commonNext`, `onboardingStartButton`).
