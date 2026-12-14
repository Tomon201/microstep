import 'package:flutter/material.dart';

/// Brand palette tokens from Plan v9 section 6.
/// Widgets MUST access colors via `Theme.of(context)` / `context.microstepColors`
/// and never hardcode hex values directly in presentation widgets.
abstract final class AppColors {
  // Light Theme Tokens
  static const Color primaryLight = Color(0xFF0D9488); // Deep Teal
  static const Color secondaryAmber = Color(0xFFF59E0B); // Amber
  static const Color backgroundLight = Color(0xFFFAF9F6); // Warm Cream White
  static const Color surfaceLight = Color(0xFFFFFFFF); // Pure White cards
  static const Color surfaceMutedLight = Color(0xFFF2F0EB); // Subtle warm tonal well
  static const Color borderLight = Color(0xFFE7E5E4); // Subtle warm border
  static const Color textPrimaryLight = Color(0xFF1C1917); // Soft dark graphite
  static const Color textSecondaryLight = Color(0xFF57534E);

  // Dark Theme Tokens (v11 UI Mockups)
  static const Color primaryDark = Color(0xFF14B8A6); // Bright Teal on dark
  static const Color backgroundDark = Color(0xFF0E1314); // Deep graphite-teal canvas
  static const Color backgroundElevatedDark = Color(0xFF131A1C);
  static const Color surfaceDark = Color(0xFF171E20); // Dark card surface
  static const Color surfaceMutedDark = Color(0xFF1D2629); // Elevated subtle tonal well
  static const Color borderDark = Color(0xFF243033);
  static const Color textPrimaryDark = Color(0xFFFAF9F6);
  static const Color textSecondaryDark = Color(0xFF9CA8AA);

  // Semantic Tokens (Quizzes, Flashcards & 3-Color Mastery)
  static const Color successGreen = Color(0xFF16A34A); // Correct / Mastered
  static const Color errorRed = Color(0xFFDC2626); // Mistake / Wrong answer
  static const Color masteryNewLight = Color(0xFFD6D3D1); // Gray — Новые
  static const Color masteryNewDark = Color(0xFF57534E);

  // GitHub-style Activity Heatmap intensity levels (0..4) in Deep Teal
  static const List<Color> heatmapLevelsLight = [
    Color(0xFFE7E5E4), // 0: no activity
    Color(0xFF99F6E4), // 1: 1 unit
    Color(0xFF2DD4BF), // 2: 2-3 units
    Color(0xFF0D9488), // 3: 4-5 units
    Color(0xFF115E59), // 4: 6+ units
  ];

  static const List<Color> heatmapLevelsDark = [
    Color(0xFF1F292B), // 0: no activity
    Color(0xFF134E4A), // 1
    Color(0xFF0F766E), // 2
    Color(0xFF0D9488), // 3
    Color(0xFF14B8A6), // 4
  ];
}

/// Custom `ThemeExtension` exposing domain-specific semantic colors (GitHub
/// heatmap levels `0..4` and Quizlet 3-color mastery bar) via `Theme.of(context)`.
@immutable
class MicrostepColorsExtension
    extends ThemeExtension<MicrostepColorsExtension> {
  const MicrostepColorsExtension({
    required this.success,
    required this.warningAmber,
    required this.masteryNew,
    required this.masteryLearning,
    required this.masteryMastered,
    required this.cardBorder,
    required this.surfaceMuted,
    required this.heatmapLevels,
  });

  final Color success;
  final Color warningAmber;
  final Color masteryNew;
  final Color masteryLearning;
  final Color masteryMastered;
  final Color cardBorder;
  final Color surfaceMuted;
  final List<Color> heatmapLevels;

  Color heatmapColorForIntensity(int level) {
    final clamped = level.clamp(0, heatmapLevels.length - 1);
    return heatmapLevels[clamped];
  }

  static const light = MicrostepColorsExtension(
    success: AppColors.successGreen,
    warningAmber: AppColors.secondaryAmber,
    masteryNew: AppColors.masteryNewLight,
    masteryLearning: AppColors.secondaryAmber,
    masteryMastered: AppColors.successGreen,
    cardBorder: AppColors.borderLight,
    surfaceMuted: AppColors.surfaceMutedLight,
    heatmapLevels: AppColors.heatmapLevelsLight,
  );

  static const dark = MicrostepColorsExtension(
    success: AppColors.successGreen,
    warningAmber: AppColors.secondaryAmber,
    masteryNew: AppColors.masteryNewDark,
    masteryLearning: AppColors.secondaryAmber,
    masteryMastered: AppColors.successGreen,
    cardBorder: AppColors.borderDark,
    surfaceMuted: AppColors.surfaceMutedDark,
    heatmapLevels: AppColors.heatmapLevelsDark,
  );

  @override
  MicrostepColorsExtension copyWith({
    Color? success,
    Color? warningAmber,
    Color? masteryNew,
    Color? masteryLearning,
    Color? masteryMastered,
    Color? cardBorder,
    Color? surfaceMuted,
    List<Color>? heatmapLevels,
  }) {
    return MicrostepColorsExtension(
      success: success ?? this.success,
      warningAmber: warningAmber ?? this.warningAmber,
      masteryNew: masteryNew ?? this.masteryNew,
      masteryLearning: masteryLearning ?? this.masteryLearning,
      masteryMastered: masteryMastered ?? this.masteryMastered,
      cardBorder: cardBorder ?? this.cardBorder,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      heatmapLevels: heatmapLevels ?? this.heatmapLevels,
    );
  }

  @override
  MicrostepColorsExtension lerp(
    covariant ThemeExtension<MicrostepColorsExtension>? other,
    double t,
  ) {
    if (other is! MicrostepColorsExtension) return this;
    return MicrostepColorsExtension(
      success: Color.lerp(success, other.success, t)!,
      warningAmber: Color.lerp(warningAmber, other.warningAmber, t)!,
      masteryNew: Color.lerp(masteryNew, other.masteryNew, t)!,
      masteryLearning: Color.lerp(masteryLearning, other.masteryLearning, t)!,
      masteryMastered: Color.lerp(masteryMastered, other.masteryMastered, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      heatmapLevels: List<Color>.generate(
        heatmapLevels.length,
        (i) => Color.lerp(heatmapLevels[i], other.heatmapLevels[i], t)!,
      ),
    );
  }
}

extension MicrostepThemeContextX on BuildContext {
  MicrostepColorsExtension get microstepColors =>
      Theme.of(this).extension<MicrostepColorsExtension>() ??
      MicrostepColorsExtension.light;
}
