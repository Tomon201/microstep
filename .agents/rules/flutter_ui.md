---
trigger: always_on
---

---
trigger: glob
globs: "microstep_app/lib/**/*.dart"
description: "Flutter UI, BLoC, adaptive layout, theme, and screen states conventions."
---
# Flutter Rules
- State management: `flutter_bloc` only.
- Architecture: feature-first (`lib/features/<feature>/data|domain|presentation`).
- Adaptive UI: `BottomNavigationBar` (3 tabs, Profile in center) on mobile; `NavigationRail` + max-width grid on Web/Desktop.
- Themes: Always use `Theme.of(context)` (Light bg `#FAF9F6`, Dark bg `#121212`/`#1C1917`, Primary `#0D9488`, Accent `#F59E0B`). Never hardcode colors in widgets.
- Localization: All user-facing strings must use `l10n` (`AppLocalizations`), never hardcode UI text.
- States: Every data screen must handle Loading (skeleton), Empty (clear CTA), and Error (friendly text + Retry).
- Storage: JWT in `flutter_secure_storage`, settings in `SharedPreferences`, offline courses/modules/favorites in `Hive`.
