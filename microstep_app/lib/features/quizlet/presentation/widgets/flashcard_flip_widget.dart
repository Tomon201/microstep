import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/quizlet_entities.dart';

/// Interactive 3D flip + horizontal swipe flashcard for Quizlet study mode.
///
/// Honours [MediaQuery.disableAnimationsOf] so widget tests and reduced-motion
/// accessibility settings render instantaneously.
class FlashcardFlipWidget extends StatefulWidget {
  const FlashcardFlipWidget({
    super.key,
    required this.card,
    required this.isFlipped,
    required this.showTermFirst,
    required this.onTapFlip,
    required this.onSwipeLeft,
    required this.onSwipeRight,
    this.onToggleFavorite,
    this.enabled = true,
  });

  final FlashcardTermEntity card;
  final bool isFlipped;
  final bool showTermFirst;
  final VoidCallback onTapFlip;
  final VoidCallback onSwipeLeft;
  final VoidCallback onSwipeRight;
  final VoidCallback? onToggleFavorite;
  final bool enabled;

  @override
  State<FlashcardFlipWidget> createState() => _FlashcardFlipWidgetState();
}

class _FlashcardFlipWidgetState extends State<FlashcardFlipWidget>
    with SingleTickerProviderStateMixin {
  static const double _swipeThreshold = 90;
  double _dragDx = 0;
  late final AnimationController _flipController;
  late final Animation<double> _flipAngle;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: AppMotion.flip,
      value: widget.isFlipped ? 1.0 : 0.0,
    );
    _flipAngle = Tween<double>(begin: 0.0, end: math.pi).animate(
      CurvedAnimation(parent: _flipController, curve: AppMotion.curve),
    );
  }

  @override
  void didUpdateWidget(covariant FlashcardFlipWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.card.id != widget.card.id) {
      _dragDx = 0;
      _flipController.value = widget.isFlipped ? 1.0 : 0.0;
    } else if (oldWidget.isFlipped != widget.isFlipped) {
      if (AppMotion.reduceMotion(context)) {
        _flipController.value = widget.isFlipped ? 1.0 : 0.0;
      } else if (widget.isFlipped) {
        _flipController.forward();
      } else {
        _flipController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);

    final dragRatio = (_dragDx / _swipeThreshold).clamp(-1.0, 1.0);
    final isSwipingRight = _dragDx > 16;
    final isSwipingLeft = _dragDx < -16;

    Color borderColor = colors.cardBorder;
    if (isSwipingRight) {
      borderColor = colors.success.withValues(alpha: 0.85);
    } else if (isSwipingLeft) {
      borderColor = theme.colorScheme.error.withValues(alpha: 0.85);
    }

    return GestureDetector(
      onHorizontalDragUpdate: widget.enabled
          ? (details) {
              setState(() => _dragDx += details.delta.dx);
            }
          : null,
      onHorizontalDragEnd: widget.enabled
          ? (_) {
              if (_dragDx >= _swipeThreshold) {
                HapticFeedback.selectionClick();
                setState(() => _dragDx = 0);
                widget.onSwipeRight();
              } else if (_dragDx <= -_swipeThreshold) {
                HapticFeedback.selectionClick();
                setState(() => _dragDx = 0);
                widget.onSwipeLeft();
              } else {
                setState(() => _dragDx = 0);
              }
            }
          : null,
      onHorizontalDragCancel: () => setState(() => _dragDx = 0),
      child: Transform.translate(
        offset: Offset(_dragDx * 0.65, 0),
        child: Transform.rotate(
          angle: dragRatio * 0.05,
          child: AnimatedBuilder(
            animation: _flipAngle,
            builder: (context, _) {
              final angle = _flipAngle.value;
              final showBack = angle > math.pi / 2;
              final displayAngle = showBack ? angle - math.pi : angle;
              final isTermSide = showBack
                  ? !widget.showTermFirst
                  : widget.showTermFirst;
              final sideLabel =
                  isTermSide ? l10n.moduleFrontSide : l10n.moduleBackSide;
              final text =
                  isTermSide ? widget.card.term : widget.card.definition;

              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(displayAngle),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(
                      color: borderColor,
                      width: (isSwipingRight || isSwipingLeft) ? 2 : 1,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: widget.enabled
                        ? () {
                            HapticFeedback.selectionClick();
                            widget.onTapFlip();
                          }
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  sideLabel,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              if (isSwipingRight)
                                _SwipeOverlayPill(
                                  label: l10n.moduleKnowIt,
                                  color: colors.success,
                                  icon: Icons.check_rounded,
                                )
                              else if (isSwipingLeft)
                                _SwipeOverlayPill(
                                  label: l10n.studyRepeatAction,
                                  color: theme.colorScheme.error,
                                  icon: Icons.replay_rounded,
                                ),
                              if (widget.onToggleFavorite != null)
                                IconButton(
                                  onPressed: widget.onToggleFavorite,
                                  icon: Icon(
                                    widget.card.isFavorite
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: widget.card.isFavorite
                                        ? colors.warningAmber
                                        : theme.colorScheme.onSurface
                                            .withValues(alpha: 0.55),
                                  ),
                                ),
                            ],
                          ),
                          Expanded(
                            child: Center(
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (widget.card.imageUrl != null &&
                                        widget.card.imageUrl!
                                            .trim()
                                            .isNotEmpty) ...[
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxHeight: 150,
                                          ),
                                          child: Image.network(
                                            widget.card.imageUrl!,
                                            fit: BoxFit.contain,
                                            errorBuilder: (ctx, err, stack) =>
                                                const SizedBox.shrink(),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                    ],
                                    Text(
                                      text,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${l10n.moduleTapToFlip}\n${l10n.studySwipeHint}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SwipeOverlayPill extends StatelessWidget {
  const _SwipeOverlayPill({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}
