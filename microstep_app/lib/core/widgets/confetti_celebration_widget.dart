import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Pure Flutter one-shot confetti celebration overlay.
///
/// Runs once via `forward()` (never `.repeat()`) and honours
/// [MediaQuery.disableAnimationsOf] so widget tests calling `pumpAndSettle()`
/// complete cleanly without hanging.
class ConfettiCelebrationWidget extends StatefulWidget {
  const ConfettiCelebrationWidget({
    super.key,
    this.particleCount = 44,
    this.duration = const Duration(milliseconds: 2400),
  });

  final int particleCount;
  final Duration duration;

  @override
  State<ConfettiCelebrationWidget> createState() =>
      _ConfettiCelebrationWidgetState();
}

class _ConfettiCelebrationWidgetState extends State<ConfettiCelebrationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final rng = math.Random(42);
    _particles = List.generate(widget.particleCount, (index) {
      return _ConfettiParticle(
        originXRatio: 0.15 + rng.nextDouble() * 0.70,
        originYRatio: 0.04 + rng.nextDouble() * 0.14,
        velocityX: (rng.nextDouble() - 0.5) * 220,
        velocityY: -120 - rng.nextDouble() * 140,
        gravity: 340 + rng.nextDouble() * 180,
        size: 6 + rng.nextDouble() * 6,
        rotationSpeed: (rng.nextDouble() - 0.5) * 10,
        initialAngle: rng.nextDouble() * math.pi * 2,
        shapeIndex: index % 3,
        colorSlot: index % 4,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) &&
        !_controller.isAnimating &&
        _controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final palette = [
      theme.colorScheme.primary,
      colors.warningAmber,
      colors.success,
      theme.colorScheme.secondary,
    ];

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.isCompleted) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            painter: _ConfettiPainter(
              progress: _controller.value,
              particles: _particles,
              palette: palette,
            ),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.originXRatio,
    required this.originYRatio,
    required this.velocityX,
    required this.velocityY,
    required this.gravity,
    required this.size,
    required this.rotationSpeed,
    required this.initialAngle,
    required this.shapeIndex,
    required this.colorSlot,
  });

  final double originXRatio;
  final double originYRatio;
  final double velocityX;
  final double velocityY;
  final double gravity;
  final double size;
  final double rotationSpeed;
  final double initialAngle;
  final int shapeIndex;
  final int colorSlot;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.progress,
    required this.particles,
    required this.palette,
  });

  final double progress;
  final List<_ConfettiParticle> particles;
  final List<Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1.0) return;
    final t = progress * 2.2;
    final alpha = progress < 0.72
        ? 1.0
        : (1.0 - ((progress - 0.72) / 0.28)).clamp(0.0, 1.0);

    for (final p in particles) {
      final x = size.width * p.originXRatio +
          p.velocityX * t +
          math.sin(t * 4 + p.initialAngle) * 14;
      final y = size.height * p.originYRatio +
          p.velocityY * t +
          0.5 * p.gravity * t * t;
      if (y > size.height + 20) continue;

      final color = palette[p.colorSlot % palette.length].withValues(
        alpha: alpha,
      );
      final paint = Paint()..color = color;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.initialAngle + p.rotationSpeed * t);

      if (p.shapeIndex == 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size * 1.4,
              height: p.size * 0.75,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      } else if (p.shapeIndex == 1) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        final half = p.size * 0.6;
        final diamond = Path()
          ..moveTo(0, -half)
          ..lineTo(half, 0)
          ..lineTo(0, half)
          ..lineTo(-half, 0)
          ..close();
        canvas.drawPath(diamond, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
