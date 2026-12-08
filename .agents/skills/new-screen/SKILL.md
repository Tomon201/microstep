---
name: new-screen
description: Scaffold a new Flutter feature screen with BLoC, adaptive layout, l10n keys, and Loading/Empty/Error states.
---
# Create New Flutter Screen

When invoked with a feature/screen name (e.g., `/new-screen course_reviews`):

1. Create feature folder structure under `microstep_app/lib/features/<name>/`:
   - `presentation/bloc/` (`<name>_bloc.dart`, `<name>_event.dart`, `<name>_state.dart`)
   - `presentation/pages/<name>_page.dart`
   - `presentation/widgets/` (split UI into small widgets under 200 lines)
2. In the BLoC state, include `Loading`, `Empty`, `Error(message)`, and `Loaded(data)`.
3. In `<name>_page.dart`:
   - Use `Theme.of(context)` colors only (no hardcoded hex).
   - Make layout adaptive (mobile + centered max-width layout for Web/Desktop).
   - Render skeleton for `Loading`, friendly CTA for `Empty`, and Retry button for `Error`.
4. List any new `l10n` keys needed instead of hardcoding Russian/English strings.
5. Run `cd microstep_app && flutter analyze --no-pub` on the created files and fix any warnings.