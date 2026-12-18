import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// Shared motion tokens and accessibility helpers for Microstep.
///
/// Timings stay crisp and native (140-220 ms for interactions, 240 ms for route
/// transitions, 280-420 ms for staggered entrances) with natural deceleration
/// curves and zero bouncy/cartoonish easing.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration standard = Duration(milliseconds: 260);
  static const Duration pageTransition = Duration(milliseconds: 300);
  static const Duration pageReverse = Duration(milliseconds: 240);
  static const Duration staggerTotal = Duration(milliseconds: 580);
  static const Duration progress = Duration(milliseconds: 620);
  static const Duration flip = Duration(milliseconds: 400);
  static const Duration shake = Duration(milliseconds: 360);

  static const Curve curve = Curves.easeOutCubic;
  static const Curve standardCurve = Curves.fastOutSlowIn;
  static const Curve inOutCurve = Curves.easeInOutCubic;

  /// Returns true when the OS or platform requests reduced motion.
  static bool reduceMotion(BuildContext context) {
    return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  /// Resolves [duration] to [Duration.zero] when reduced motion is enabled.
  static Duration resolve(BuildContext context, Duration duration) {
    return reduceMotion(context) ? Duration.zero : duration;
  }
}

/// Subtle tactile press feedback using [Listener] + [AnimatedScale].
///
/// Because [Listener] observes raw pointer events without entering the gesture
/// arena, it never intercepts taps on inner [InkWell]/[ElevatedButton] widgets
/// and never interferes with scrolling inside [ListView]/[SingleChildScrollView].
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.pressedScale = 0.95,
    this.pressedOpacity = 0.92,
    this.duration = AppMotion.fast,
    this.enabled = true,
    this.enableHaptics = false,
    this.onTap,
  });

  final Widget child;
  final double pressedScale;
  final double pressedOpacity;
  final Duration duration;
  final bool enabled;
  final bool enableHaptics;
  final VoidCallback? onTap;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  static const double _dragCancelDistanceSq = 100.0; // 10 logical px

  bool _pressed = false;
  Offset? _downPosition;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (!widget.enabled) return;
    _downPosition = event.position;
    _setPressed(true);
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (!_pressed || _downPosition == null) return;
    final delta = event.position - _downPosition!;
    if (delta.distanceSquared > _dragCancelDistanceSq) {
      _downPosition = null;
      _setPressed(false);
    }
  }

  void _handlePointerEnd() {
    _downPosition = null;
    if (_pressed) {
      if (widget.enableHaptics) {
        HapticFeedback.selectionClick();
      }
      _setPressed(false);
    }
  }

  void _handlePointerCancel() {
    _downPosition = null;
    _setPressed(false);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveDuration = AppMotion.resolve(context, widget.duration);
    final isActive = _pressed && widget.enabled;
    final scaled = AnimatedScale(
      scale: isActive ? widget.pressedScale : 1.0,
      duration: effectiveDuration,
      curve: AppMotion.curve,
      child: AnimatedOpacity(
        opacity: isActive ? widget.pressedOpacity : 1.0,
        duration: effectiveDuration,
        curve: AppMotion.curve,
        child: widget.child,
      ),
    );

    final withTap = widget.onTap != null
        ? GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.enabled ? widget.onTap : null,
            child: scaled,
          )
        : scaled;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerUp: (_) => _handlePointerEnd(),
      onPointerCancel: (_) => _handlePointerCancel(),
      child: withTap,
    );
  }
}

/// One-shot staggered fade + subtle upward slide entrance for a single block.
///
/// Uses a single [AnimationController] running [AnimationController.forward]
/// once on mount (never repeating), so it is fully compatible with
/// `flutter test`'s `pumpAndSettle()`.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.total = 4,
    this.duration = AppMotion.staggerTotal,
    this.slideOffset = 0.06,
  });

  final Widget child;
  final int index;
  final int total;
  final Duration duration;
  final double slideOffset;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _configureAnimations();
  }

  void _configureAnimations() {
    final safeTotal = math.max(1, widget.total);
    final safeIndex = widget.index.clamp(0, safeTotal - 1);
    final begin = (safeIndex / (safeTotal + 1.5)).clamp(0.0, 0.55);
    final end = (begin + 0.55).clamp(0.45, 1.0);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: AppMotion.curve),
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.slideOffset),
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (AppMotion.reduceMotion(context)) {
        _controller.value = 1.0;
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Renders a [Column] whose children enter in a single coordinated staggered
/// sequence driven by one [AnimationController] with [Interval] curves.
class StaggeredColumn extends StatefulWidget {
  const StaggeredColumn({
    super.key,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.max,
    this.duration = AppMotion.staggerTotal,
    this.slideOffset = 0.06,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final Duration duration;
  final double slideOffset;

  @override
  State<StaggeredColumn> createState() => _StaggeredColumnState();
}

class _StaggeredColumnState extends State<StaggeredColumn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (AppMotion.reduceMotion(context)) {
        _controller.value = 1.0;
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.children.length;
    if (count == 0) {
      return Column(
        crossAxisAlignment: widget.crossAxisAlignment,
        mainAxisAlignment: widget.mainAxisAlignment,
        mainAxisSize: widget.mainAxisSize,
        children: const [],
      );
    }

    return Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      mainAxisAlignment: widget.mainAxisAlignment,
      mainAxisSize: widget.mainAxisSize,
      children: [
        for (var i = 0; i < count; i++)
          _StaggeredSlice(
            controller: _controller,
            index: i,
            total: count,
            slideOffset: widget.slideOffset,
            child: widget.children[i],
          ),
      ],
    );
  }
}

class _StaggeredSlice extends StatelessWidget {
  const _StaggeredSlice({
    required this.controller,
    required this.index,
    required this.total,
    required this.slideOffset,
    required this.child,
  });

  final Animation<double> controller;
  final int index;
  final int total;
  final double slideOffset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final safeTotal = math.max(1, total);
    final step = safeTotal <= 1 ? 0.0 : (0.50 / (safeTotal - 1));
    final begin = (index * step).clamp(0.0, 0.55);
    final end = (begin + 0.50).clamp(0.45, 1.0);
    final curve = Interval(begin, end, curve: AppMotion.curve);

    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, staticChild) {
        final t = curve.transform(controller.value);
        final scale = 0.96 + (0.04 * t);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1.0 - t) * (slideOffset * 340)),
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.topCenter,
              child: staticChild,
            ),
          ),
        );
      },
    );
  }
}

/// Smoothly animated linear progress bar using [TweenAnimationBuilder].
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.height = 6,
    this.borderRadius,
    this.color,
    this.backgroundColor,
    this.duration = AppMotion.progress,
  });

  final double value;
  final double height;
  final BorderRadius? borderRadius;
  final Color? color;
  final Color? backgroundColor;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final clamped = value.clamp(0.0, 1.0);
    final radius = borderRadius ?? BorderRadius.circular(height / 2);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped),
      duration: AppMotion.resolve(context, duration),
      curve: AppMotion.curve,
      builder: (context, animatedValue, _) {
        return ClipRRect(
          borderRadius: radius,
          child: LinearProgressIndicator(
            value: animatedValue,
            minHeight: height,
            backgroundColor: backgroundColor ?? colors.surfaceMuted,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? theme.colorScheme.primary,
            ),
          ),
        );
      },
    );
  }
}

/// Smoothly interpolates numeric stats (XP, streaks, percentages) with
/// tabular figures so digits never jitter horizontally while counting.
class AnimatedStatValue extends StatelessWidget {
  const AnimatedStatValue({
    super.key,
    required this.value,
    required this.builder,
    this.duration = AppMotion.progress,
  });

  final double value;
  final Widget Function(BuildContext context, double animatedValue) builder;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: AppMotion.resolve(context, duration),
      curve: AppMotion.curve,
      builder: (context, animatedValue, _) => builder(context, animatedValue),
    );
  }
}

/// Short, crisp horizontal shake feedback for wrong answers or invalid inputs.
///
/// Increment [trigger] each time a shake should play. Runs once and stops cleanly.
class ShakeWidget extends StatefulWidget {
  const ShakeWidget({
    super.key,
    required this.trigger,
    required this.child,
    this.amplitude = 7.0,
    this.duration = AppMotion.shake,
    this.enableHaptics = true,
  });

  final int trigger;
  final Widget child;
  final double amplitude;
  final Duration duration;
  final bool enableHaptics;

  @override
  State<ShakeWidget> createState() => _ShakeWidgetState();
}

class _ShakeWidgetState extends State<ShakeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didUpdateWidget(covariant ShakeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger && widget.trigger > 0) {
      if (widget.enableHaptics) {
        HapticFeedback.lightImpact();
      }
      if (!AppMotion.reduceMotion(context)) {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, staticChild) {
        final t = _controller.value;
        // Damped 3-cycle horizontal oscillation that settles cleanly at 0.
        final dx = math.sin(t * math.pi * 5) * (1.0 - t) * widget.amplitude;
        return Transform.translate(offset: Offset(dx, 0), child: staticChild);
      },
    );
  }
}

/// Clean native-feeling page route: subtle fade + gentle slide (240 ms).
///
/// Collapses to an instant transition when reduced motion is enabled.
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({
    required WidgetBuilder builder,
    super.settings,
    super.fullscreenDialog,
  }) : super(
          transitionDuration: AppMotion.pageTransition,
          reverseTransitionDuration: AppMotion.pageReverse,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (AppMotion.reduceMotion(context)) {
              return child;
            }
            final curved = CurvedAnimation(
              parent: animation,
              curve: AppMotion.curve,
              reverseCurve: AppMotion.standardCurve,
            );
            final slide = Tween<Offset>(
              begin: const Offset(0, 0.045),
              end: Offset.zero,
            ).animate(curved);
            final scale = Tween<double>(
              begin: 0.97,
              end: 1.0,
            ).animate(curved);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: slide,
                child: ScaleTransition(scale: scale, child: child),
              ),
            );
          },
        );
}
