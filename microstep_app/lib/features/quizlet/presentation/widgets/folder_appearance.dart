import 'package:flutter/material.dart';

/// Curated palette & icon mappings for Quizlet folders (`color_hex` & `icon_name`).
abstract final class FolderAppearance {
  static const List<String> colorHexPalette = [
    '#0D9488', // Deep Teal
    '#F59E0B', // Amber
    '#2563EB', // Cobalt Blue
    '#16A34A', // Emerald
    '#9333EA', // Violet
    '#DC2626', // Crimson
  ];

  static const List<String> iconNames = [
    'folder',
    'book',
    'language',
    'code',
    'science',
    'school',
    'star',
    'psychology',
  ];

  static Color resolveColor(BuildContext context, String? hex) {
    if (hex == null || hex.trim().isEmpty) {
      return Theme.of(context).colorScheme.primary;
    }
    var cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      cleaned = 'FF$cleaned';
    }
    final parsed = int.tryParse(cleaned, radix: 16);
    if (parsed == null) {
      return Theme.of(context).colorScheme.primary;
    }
    return Color(parsed);
  }

  static IconData resolveIcon(String? iconName) {
    return switch (iconName) {
      'book' => Icons.menu_book_rounded,
      'language' => Icons.translate_rounded,
      'code' => Icons.code_rounded,
      'science' => Icons.science_rounded,
      'school' => Icons.school_rounded,
      'star' => Icons.star_rounded,
      'psychology' => Icons.psychology_rounded,
      _ => Icons.folder_rounded,
    };
  }
}
