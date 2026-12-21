import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';

class QuizletPillTabOption<T> {
  const QuizletPillTabOption({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

/// Sleek rounded pill segmented tab bar matching v11 mockups
/// (e.g. «Модули (3) | Термины (248)», «Мои папки | Публичные»).
class QuizletPillTabBar<T> extends StatelessWidget {
  const QuizletPillTabBar({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
  });

  final List<QuizletPillTabOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final duration = AppMotion.resolve(context, AppMotion.standard);
    final count = options.length;
    final selectedIndex = options.indexWhere((o) => o.value == selectedValue);
    final safeIndex = selectedIndex < 0 ? 0 : selectedIndex;
    final alignX = count <= 1 ? 0.0 : -1.0 + (2.0 * safeIndex / (count - 1));

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.cardBorder.withValues(alpha: 0.5)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: Alignment(alignX, 0),
              duration: duration,
              curve: AppMotion.curve,
              child: FractionallySizedBox(
                widthFactor: count <= 1 ? 1.0 : 1.0 / count,
                heightFactor: 1.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: options.map((opt) {
              final isSelected = opt.value == selectedValue;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onChanged(opt.value),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: duration,
                        curve: AppMotion.curve,
                        style: (theme.textTheme.labelLarge ?? const TextStyle())
                            .copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.72),
                        ),
                        child: Text(
                          opt.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// Segmented pill progress bar with trailing `current / total` counter
/// matching the v11 «Сопоставление пар» mockup header.
class QuizletSegmentedProgressBar extends StatelessWidget {
  const QuizletSegmentedProgressBar({
    super.key,
    required this.current,
    required this.total,
    this.trailingLabel,
  });

  final int current;
  final int total;
  final String? trailingLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final segmentCount = total.clamp(1, 10);
    final ratio = total <= 0 ? 0.0 : (current / total).clamp(0.0, 1.0);

    return Row(
      children: [
        Expanded(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: ratio),
            duration: AppMotion.resolve(context, AppMotion.standard),
            curve: AppMotion.curve,
            builder: (context, animatedRatio, _) {
              return Row(
                children: List.generate(segmentCount, (index) {
                  final fillFactor =
                      ((animatedRatio * segmentCount) - index).clamp(0.0, 1.0);
                  return Expanded(
                    child: Container(
                      height: 6,
                      margin: EdgeInsets.only(
                        right: index == segmentCount - 1 ? 0 : 4,
                      ),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: colors.cardBorder,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: fillFactor,
                        child: ColoredBox(color: theme.colorScheme.primary),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        AnimatedSwitcher(
          duration: AppMotion.resolve(context, AppMotion.fast),
          child: Text(
            trailingLabel ?? '$current / $total',
            key: ValueKey<String>(trailingLabel ?? '$current / $total'),
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.78),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

/// Full-width soft-teal tinted button matching `+ Создать модуль` in v11 mockups.
class QuizletTintedActionButton extends StatelessWidget {
  const QuizletTintedActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final disabled = onPressed == null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onPressed,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: primary.withValues(alpha: disabled ? 0.06 : 0.15),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: primary.withValues(alpha: disabled ? 0.15 : 0.30),
            ),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: disabled ? primary.withValues(alpha: 0.4) : primary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: disabled ? primary.withValues(alpha: 0.4) : primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular soft-teal `+` AppBar button matching the `Папки` v11 mockup.
class QuizletIconAddButton extends StatelessWidget {
  const QuizletIconAddButton({
    super.key,
    required this.onPressed,
    this.tooltip,
  });

  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add_rounded, size: 22, color: primary),
            ),
          ),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Sleek rounded bottom feedback banner matching `Сопоставление пар` v11 mockup.
class QuizletFeedbackBanner extends StatelessWidget {
  const QuizletFeedbackBanner({
    super.key,
    required this.isSuccess,
    required this.message,
    this.actionLabel,
    this.onActionPressed,
    this.secondaryActionLabel,
    this.onSecondaryActionPressed,
  });

  final bool isSuccess;
  final String message;
  final String? actionLabel;
  final VoidCallback? onActionPressed;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryActionPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final accent = isSuccess ? colors.success : theme.colorScheme.error;
    final hasSecondary =
        secondaryActionLabel != null && onSecondaryActionPressed != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.20),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSuccess ? Icons.check_rounded : Icons.close_rounded,
                  size: 18,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (!hasSecondary &&
                  actionLabel != null &&
                  onActionPressed != null) ...[
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: onActionPressed,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(actionLabel!),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (hasSecondary) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onSecondaryActionPressed,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    side: BorderSide(color: colors.success.withValues(alpha: 0.6)),
                    foregroundColor: colors.success,
                  ),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: Text(secondaryActionLabel!),
                ),
                if (actionLabel != null && onActionPressed != null)
                  FilledButton.icon(
                    onPressed: onActionPressed,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(actionLabel!),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
