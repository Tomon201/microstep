import 'package:flutter/material.dart';

/// Shared responsive layout helpers for Mobile, Web, and Desktop (Plan v9).
class AdaptiveContentContainer extends StatelessWidget {
  const AdaptiveContentContainer({
    super.key,
    required this.child,
    this.maxWidth = 1040,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Breakpoint utilities matching Plan v9 adaptive rules:
/// - `< 800`: Mobile (`BottomNavigationBar`)
/// - `>= 800`: Web / Desktop (`NavigationRail` + multi-column grid)
abstract final class AdaptiveBreakpoints {
  static const double desktop = 800;

  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktop;

  static int gridColumnsForWidth(double width) {
    if (width >= 1100) return 3;
    if (width >= 700) return 2;
    return 1;
  }
}
