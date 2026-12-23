import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/settings/presentation/bloc/settings_event.dart';
import '../../features/settings/presentation/bloc/settings_state.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'app_motion.dart';

/// Unified header icon action button used across all AppBars & top bars
/// (Notifications bell, Settings gear, Create, etc.) so sizing,
/// touch target (>=44x44), tonal surface, and contrast match everywhere.
class HeaderIconActionButton extends StatelessWidget {
  const HeaderIconActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.showBadgeDot = false,
    this.badgeColor,
    this.iconColor,
    this.backgroundColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool showBadgeDot;
  final Color? badgeColor;
  final Color? iconColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final resolvedIconColor = iconColor ?? theme.colorScheme.onSurface;
    final resolvedBadge = badgeColor ?? theme.colorScheme.primary;

    return PressableScale(
      pressedScale: 0.92,
      enableHaptics: true,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Tooltip(
          message: tooltip,
          child: Material(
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
                      color: backgroundColor ?? colors.surfaceMuted,
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: AppMotion.resolve(context, AppMotion.fast),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: ScaleTransition(scale: anim, child: child),
                          ),
                          child: Icon(
                            icon,
                            key: ValueKey<IconData>(icon),
                            size: 20,
                            color: resolvedIconColor,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 9,
                          child: AnimatedScale(
                            scale: showBadgeDot ? 1.0 : 0.0,
                            duration:
                                AppMotion.resolve(context, AppMotion.fast),
                            curve: AppMotion.curve,
                            child: AnimatedOpacity(
                              opacity: showBadgeDot ? 1.0 : 0.0,
                              duration:
                                  AppMotion.resolve(context, AppMotion.fast),
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: resolvedBadge,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the shared study reminders bottom sheet with quick toggle,
/// multi-reminder chips (add/edit/remove), and link to Settings.
Future<void> showRemindersBottomSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);

  TimeOfDay parseTime(String hhMm) {
    final parts = hhMm.split(':');
    final h = int.tryParse(parts.isNotEmpty ? parts[0] : '20') ?? 20;
    final m = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  String formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetCtx) {
      return BlocBuilder<SettingsBloc, SettingsState>(
        builder: (ctx, settingsState) {
          final settings = settingsState.settings;
          final times = settings.effectiveReminderTimes;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.notifications_active_outlined,
                        color: theme.colorScheme.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.homeNotificationsTooltip,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.reminderEnabled,
                    title: Text(l10n.settingsRemindersToggle),
                    subtitle: AnimatedSwitcher(
                      duration: AppMotion.resolve(ctx, AppMotion.fast),
                      child: Align(
                        key: ValueKey(
                          '${settings.reminderEnabled}_${times.join(",")}',
                        ),
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          settings.reminderEnabled
                              ? '${l10n.settingsReminderTimeLabel}: ${times.join(', ')}'
                              : l10n.homeRemindersDisabledNote,
                        ),
                      ),
                    ),
                    onChanged: (enabled) => ctx.read<SettingsBloc>().add(
                          SettingsReminderUpdated(
                            enabled: enabled,
                            reminderTime: times.first,
                            reminderTimes: times,
                          ),
                        ),
                  ),
                  AnimatedSize(
                    duration: AppMotion.resolve(ctx, AppMotion.standard),
                    curve: AppMotion.curve,
                    alignment: Alignment.topCenter,
                    child: settings.reminderEnabled
                        ? Padding(
                            padding: const EdgeInsets.only(top: 6, bottom: 8),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (var i = 0; i < times.length; i++)
                                  InputChip(
                                    avatar: Icon(
                                      Icons.access_time_rounded,
                                      size: 16,
                                      color: theme.colorScheme.primary,
                                    ),
                                    label: Text(
                                      times[i],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    onPressed: () async {
                                      final picked = await showTimePicker(
                                        context: ctx,
                                        initialTime: parseTime(times[i]),
                                      );
                                      if (picked == null || !ctx.mounted) {
                                        return;
                                      }
                                      final formatted = formatTime(picked);
                                      if (times.contains(formatted) &&
                                          times[i] != formatted) {
                                        ScaffoldMessenger.of(ctx).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              l10n.settingsReminderDuplicate,
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      final next = List<String>.of(times)
                                        ..[i] = formatted
                                        ..sort();
                                      ctx.read<SettingsBloc>().add(
                                            SettingsReminderUpdated(
                                              enabled: true,
                                              reminderTime: next.first,
                                              reminderTimes: next,
                                            ),
                                          );
                                    },
                                    onDeleted: times.length > 1
                                        ? () {
                                            final next = times
                                                .where((t) => t != times[i])
                                                .toList();
                                            ctx.read<SettingsBloc>().add(
                                                  SettingsReminderUpdated(
                                                    enabled: true,
                                                    reminderTime: next.first,
                                                    reminderTimes: next,
                                                  ),
                                                );
                                          }
                                        : null,
                                  ),
                                ActionChip(
                                  avatar: Icon(
                                    Icons.add_alarm_rounded,
                                    size: 16,
                                    color: theme.colorScheme.primary,
                                  ),
                                  label: Text(l10n.settingsAddReminder),
                                  onPressed: () async {
                                    const defaults = [
                                      '09:00',
                                      '13:00',
                                      '18:00',
                                      '20:00',
                                      '21:30',
                                    ];
                                    final suggested = defaults.firstWhere(
                                      (t) => !times.contains(t),
                                      orElse: () => '12:00',
                                    );
                                    final picked = await showTimePicker(
                                      context: ctx,
                                      initialTime: parseTime(suggested),
                                    );
                                    if (picked == null || !ctx.mounted) return;
                                    final formatted = formatTime(picked);
                                    if (times.contains(formatted)) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            l10n.settingsReminderDuplicate,
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                    final next = [...times, formatted]..sort();
                                    ctx.read<SettingsBloc>().add(
                                          SettingsReminderUpdated(
                                            enabled: true,
                                            reminderTime: next.first,
                                            reminderTimes: next,
                                          ),
                                        );
                                  },
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetCtx).pop();
                      Navigator.of(context).push(
                        AppPageRoute(builder: (_) => const SettingsPage()),
                      );
                    },
                    icon: const Icon(Icons.settings_outlined),
                    label: Text(l10n.homeOpenSettingsAction),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// Unified notification bell AppBar action with live reminder status dot and
/// consistent reminders sheet behavior across all screens.
class NotificationsBellButton extends StatelessWidget {
  const NotificationsBellButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SettingsBloc, SettingsState>(
      buildWhen: (p, c) =>
          p.settings.reminderEnabled != c.settings.reminderEnabled,
      builder: (context, settingsState) {
        final enabled = settingsState.settings.reminderEnabled;
        return HeaderIconActionButton(
          icon: enabled
              ? Icons.notifications_none_rounded
              : Icons.notifications_off_outlined,
          tooltip: l10n.homeNotificationsTooltip,
          showBadgeDot: enabled,
          onPressed: () => showRemindersBottomSheet(context),
        );
      },
    );
  }
}

/// Unified settings gear AppBar action navigating to [SettingsPage].
class SettingsHeaderButton extends StatelessWidget {
  const SettingsHeaderButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HeaderIconActionButton(
      icon: Icons.settings_outlined,
      tooltip: l10n.settingsTitle,
      onPressed: () => Navigator.of(context).push(
        AppPageRoute(builder: (_) => const SettingsPage()),
      ),
    );
  }
}

/// Compact streak pill badge (`[flame] 7`) for top bars.
class StreakBadgePill extends StatelessWidget {
  const StreakBadgePill({
    super.key,
    required this.streakDays,
    required this.onTap,
  });

  final int streakDays;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);

    return PressableScale(
      pressedScale: 0.92,
      enableHaptics: true,
      child: Tooltip(
        message: l10n.profileStreakDays(streakDays),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: colors.warningAmber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: colors.warningAmber.withValues(alpha: 0.32),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 16,
                    color: colors.warningAmber,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$streakDays',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact coin balance pill (`[coin] ₸ 320`) for top bars.
class CoinsBadgePill extends StatelessWidget {
  const CoinsBadgePill({
    super.key,
    required this.balance,
    required this.onTap,
    this.showPlus = false,
  });

  final int balance;
  final VoidCallback onTap;
  final bool showPlus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);

    return PressableScale(
      pressedScale: 0.92,
      enableHaptics: true,
      child: Tooltip(
        message: l10n.walletTopUpBannerTitle,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: Container(
              height: 36,
              padding: EdgeInsets.symmetric(horizontal: showPlus ? 8 : 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.cardBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.monetization_on_rounded,
                    size: 16,
                    color: colors.warningAmber,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$balance ₸',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (showPlus) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 14,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Top-right coin balance pill shown on Home & Profile (`[coin] 320 [+]`).
class CoinsBalancePill extends StatelessWidget {
  const CoinsBalancePill({
    super.key,
    required this.balance,
    required this.onTap,
  });

  final int balance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);

    return Tooltip(
      message: l10n.walletTopUpBannerTitle,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Center(
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.monetization_on_rounded,
                      size: 18,
                      color: colors.warningAmber,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$balance',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add,
                        size: 14,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft-tinted icon badge container kept for legacy callers where circular
/// emphasis is needed.
class TintedIconBadge extends StatelessWidget {
  const TintedIconBadge({
    super.key,
    required this.icon,
    this.color,
    this.size = 40,
    this.iconSize = 20,
    this.borderRadius = 20,
  });

  final IconData icon;
  final Color? color;
  final double size;
  final double iconSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: resolved.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(icon, size: iconSize, color: resolved),
    );
  }
}

/// Compact section header with optional trailing action link (`Смотреть все >`).
class SectionHeaderRow extends StatelessWidget {
  const SectionHeaderRow({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 17,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (actionLabel != null && onActionTap != null)
          TextButton(
            onPressed: onActionTap,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(actionLabel!),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right_rounded, size: 18),
              ],
            ),
          ),
      ],
    );
  }
}

class MicrostepSegmentOption<T> {
  const MicrostepSegmentOption({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

/// Borderless tonal pill segmented control for Light & Dark themes.
class MicrostepSegmentedBar<T> extends StatelessWidget {
  const MicrostepSegmentedBar({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
  });

  final List<MicrostepSegmentOption<T>> options;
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
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.cardBorder),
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
                    borderRadius: BorderRadius.circular(999),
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
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => onChanged(opt.value),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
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
