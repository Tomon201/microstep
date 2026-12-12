import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Course categories stored server-side as plain strings (the same values are
/// used by the feed filter chips).
abstract final class CourseCategories {
  static const String programming = 'Программирование';
  static const String languages = 'Языки';
  static const String design = 'Дизайн';
  static const String business = 'Бизнес';
  static const String science = 'Наука';
  static const String general = 'General';

  static const List<String> all = [
    programming,
    languages,
    design,
    business,
    science,
    general,
  ];

  /// Localized label; unknown (custom/legacy) categories are shown as is.
  static String label(AppLocalizations l10n, String value) {
    switch (value) {
      case programming:
        return l10n.categoryProgramming;
      case languages:
        return l10n.categoryLanguages;
      case design:
        return l10n.categoryDesign;
      case business:
        return l10n.categoryBusiness;
      case science:
        return l10n.categoryScience;
      case general:
        return l10n.categoryGeneral;
      default:
        return value;
    }
  }

  static IconData icon(String value) => switch (value) {
        programming => Icons.code_rounded,
        languages => Icons.translate_rounded,
        design => Icons.palette_outlined,
        business => Icons.work_outline_rounded,
        science => Icons.science_outlined,
        _ => Icons.category_outlined,
      };
}