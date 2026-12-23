import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/navigation/navigation_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../domain/entities/profile_entities.dart';

/// Formats total minutes as `11 ч 20 мин` or `45 мин` using `l10n`.
String formatStudyDuration(int totalMinutes, AppLocalizations l10n) {
  final safe = totalMinutes < 0 ? 0 : totalMinutes;
  final hours = safe ~/ 60;
  final mins = safe % 60;
  if (hours == 0) {
    return l10n.profileDurationMinutesOnly(mins);
  }
  return l10n.profileDurationHoursMinutes(hours, mins);
}

class LocalizedAchievementMeta {
  const LocalizedAchievementMeta({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
}

/// Maps backend achievement codes (`first_course`, `streak_7`, etc.) to
/// localized titles, descriptions, icons, and theme-derived colors.
LocalizedAchievementMeta localizeAchievement(
  BuildContext context,
  AchievementEntity item,
) {
  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);
  final colors = context.microstepColors;

  return switch (item.code) {
    'first_course' => LocalizedAchievementMeta(
        title: l10n.achFirstCourseTitle,
        description: l10n.achFirstCourseDesc,
        icon: Icons.menu_book_rounded,
        accentColor: theme.colorScheme.primary,
      ),
    'streak_7' => LocalizedAchievementMeta(
        title: l10n.achStreak7Title,
        description: l10n.achStreak7Desc,
        icon: Icons.local_fire_department_rounded,
        accentColor: colors.warningAmber,
      ),
    'courses_5' => LocalizedAchievementMeta(
        title: l10n.achCourses5Title,
        description: l10n.achCourses5Desc,
        icon: Icons.track_changes_rounded,
        accentColor: theme.colorScheme.primary,
      ),
    'lessons_50' => LocalizedAchievementMeta(
        title: l10n.achLessons50Title,
        description: l10n.achLessons50Desc,
        icon: Icons.bolt_rounded,
        accentColor: colors.success,
      ),
    'words_1000' => LocalizedAchievementMeta(
        title: l10n.achWords1000Title,
        description: l10n.achWords1000Desc,
        icon: Icons.workspace_premium_rounded,
        accentColor: colors.warningAmber,
      ),
    'mistakes_fixer' => LocalizedAchievementMeta(
        title: l10n.achMistakesFixerTitle,
        description: l10n.achMistakesFixerDesc,
        icon: Icons.verified_rounded,
        accentColor: colors.success,
      ),
    _ => LocalizedAchievementMeta(
        title: item.title,
        description: item.description,
        icon: Icons.emoji_events_rounded,
        accentColor: theme.colorScheme.primary,
      ),
  };
}

/// Reusable v11 capsule bar chart for 7-day mini activity on Profile and
/// full period breakdowns on Activity Stats.
class ActivityBarChartWidget extends StatelessWidget {
  const ActivityBarChartWidget({
    super.key,
    required this.bars,
    this.compact = false,
    this.selectedIndex,
    this.onBarTap,
  });

  final List<StatsBarEntity> bars;
  final bool compact;
  final int? selectedIndex;
  final ValueChanged<int>? onBarTap;

  int _barMetric(StatsBarEntity bar) {
    if (bar.minutesSpent > 0) return bar.minutesSpent;
    if (bar.lessonsCompleted > 0) return bar.lessonsCompleted * 5;
    if (bar.cardsReviewed > 0) return (bar.cardsReviewed / 3).ceil();
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);
    final weekdayFallback = [
      l10n.activityWeekdayMon,
      l10n.activityWeekdayTue,
      l10n.activityWeekdayWed,
      l10n.activityWeekdayThu,
      l10n.activityWeekdayFri,
      l10n.activityWeekdaySat,
      l10n.activityWeekdaySun,
    ];
    final items = bars.isEmpty
        ? List<StatsBarEntity>.generate(
            7,
            (i) => StatsBarEntity(
              dateKey: 'day_$i',
              label: weekdayFallback[i],
            ),
          )
        : (compact && bars.length > 7
            ? bars.sublist(bars.length - 7)
            : bars);

    final maxMetric = items.fold<int>(
      1,
      (best, b) {
        final v = _barMetric(b);
        return v > best ? v : best;
      },
    );

    final hasAnyData = items.any((b) => _barMetric(b) > 0);
    final barMaxHeight = compact ? (hasAnyData ? 54.0 : 16.0) : 108.0;
    final barWidth = compact
        ? 12.0
        : (items.length > 14 ? 8.0 : 16.0);
    final showEveryNthLabel = items.length > 14 ? 5 : 1;

    return SizedBox(
      height: barMaxHeight + (compact ? 22 : 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(items.length, (i) {
          final bar = items[i];
          final metric = _barMetric(bar);
          final ratio = maxMetric <= 0 ? 0.0 : (metric / maxMetric).clamp(0.0, 1.0);
          final height = metric == 0
              ? 6.0
              : (10.0 + ratio * (barMaxHeight - 10.0));
          final isSelected = selectedIndex == i;
          final showLabel = i % showEveryNthLabel == 0 || i == items.length - 1;

          final barColor = metric == 0
              ? colors.cardBorder
              : isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.primary.withValues(
                      alpha: 0.45 + 0.55 * ratio,
                    );

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onBarTap == null ? null : () => onBarTap!(i),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedScale(
                    scale: isSelected ? 1.12 : 1.0,
                    duration: AppMotion.resolve(context, AppMotion.fast),
                    curve: AppMotion.curve,
                    alignment: Alignment.bottomCenter,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 6.0, end: height),
                      duration: AppMotion.resolve(
                        context,
                        Duration(milliseconds: 420 + (i * 35).clamp(0, 350)),
                      ),
                      curve: AppMotion.curve,
                      builder: (context, animatedHeight, _) {
                        return AnimatedContainer(
                          duration:
                              AppMotion.resolve(context, AppMotion.standard),
                          curve: AppMotion.curve,
                          width: barWidth,
                          height: animatedHeight,
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(barWidth),
                            border: isSelected
                                ? Border.all(
                                    color: theme.colorScheme.onSurface,
                                    width: 1.4,
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 14,
                    child: showLabel
                        ? FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              bar.label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: compact ? 10 : 11,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface
                                        .withValues(alpha: 0.62),
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Horizontal v11 achievement strip matching the light profile mockup.
class AchievementsStripWidget extends StatelessWidget {
  const AchievementsStripWidget({
    super.key,
    required this.achievements,
    required this.onSeeAllTap,
  });

  final List<AchievementEntity> achievements;
  final VoidCallback onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeaderRow(
          title: l10n.profileAchievementsTitle,
          actionLabel: l10n.profileAllAchievementsAction,
          onActionTap: onSeeAllTap,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: achievements.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, idx) {
              final item = achievements[idx];
              final meta = localizeAchievement(context, item);

              return SizedBox(
                width: 112,
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: onSeeAllTap,
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Opacity(
                                opacity: item.isUnlocked ? 1.0 : 0.65,
                                child: Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: meta.accentColor
                                        .withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    meta.icon,
                                    size: 24,
                                    color: meta.accentColor,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                meta.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              if (!item.isUnlocked)
                                AnimatedProgressBar(
                                  value: item.progressRatio,
                                  height: 4,
                                )
                              else
                                Text(
                                  '${item.progress}/${item.target}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.success,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (item.isUnlocked)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: colors.success,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                size: 12,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Modal bottom sheet displaying all 6 achievements with detailed progress.
Future<void> showAllAchievementsSheet(
  BuildContext context,
  List<AchievementEntity> achievements,
) {
  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);
  final colors = context.microstepColors;
  final unlockedCount = achievements.where((a) => a.isUnlocked).length;

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetCtx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (_, scrollCtrl) => ListView(
        controller: scrollCtrl,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.profileAchievementsTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.profileAchievementsProgress(
                    unlockedCount,
                    achievements.length,
                  ),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...achievements.map((item) {
            final meta = localizeAchievement(sheetCtx, item);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        meta.icon,
                        color: meta.accentColor,
                        size: 26,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    meta.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${item.progress} / ${item.target}',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: item.isUnlocked
                                        ? colors.success
                                        : theme.colorScheme.onSurface
                                            .withValues(alpha: 0.65),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              meta.description,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: item.progressRatio,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(4),
                              color: item.isUnlocked
                                  ? colors.success
                                  : theme.colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                      if (item.isUnlocked) ...[
                        const SizedBox(width: 10),
                        Icon(
                          Icons.check_circle_rounded,
                          color: colors.success,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    ),
  );
}

/// Shared logout confirmation dialog that clears the session & resets navigation.
Future<void> showLogoutConfirmationDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogCtx) => AlertDialog(
      title: Text(l10n.logoutConfirmTitle),
      content: Text(l10n.logoutConfirmMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogCtx).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          onPressed: () => Navigator.of(dialogCtx).pop(true),
          child: Text(l10n.logoutConfirmButton),
        ),
      ],
    ),
  );

  if (confirmed == true && context.mounted) {
    context.read<NavigationCubit>().selectTab(MainNavTab.courses);
    context.read<AuthBloc>().add(const AuthLogoutRequested());
    Navigator.of(context).popUntil((r) => r.isFirst);
  }
}

/// Shared dialog for binding an email or upgrading a guest account via
/// `POST /api/v1/auth/bind-email`.
Future<void> showBindOrUpgradeEmailDialog(
  BuildContext context, {
  required bool isGuest,
  String? initialEmail,
  String? initialDisplayName,
}) async {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController(text: initialEmail ?? '');
  final usernameCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final displayNameCtrl =
      TextEditingController(text: initialDisplayName ?? '');
  final usernamePattern = RegExp(r'^[a-zA-Z0-9_.-]{3,64}$');

  await showDialogWithControllers<void>(
    context: context,
    controllers: [emailCtrl, usernameCtrl, passwordCtrl, displayNameCtrl],
    builder: (dialogCtx) => AlertDialog(
      title: Text(
        isGuest ? l10n.settingsGuestUpgradeTitle : l10n.settingsBindEmailButton,
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isGuest) ...[
                Text(
                  l10n.settingsGuestUpgradeSubtitle,
                  style: Theme.of(dialogCtx).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: l10n.authEmailLabel),
                validator: (val) {
                  final cleaned = val?.trim() ?? '';
                  if (cleaned.isEmpty) return l10n.authFieldRequired;
                  if (!cleaned.contains('@') ||
                      !cleaned.split('@').last.contains('.')) {
                    return l10n.authInvalidEmailFormat;
                  }
                  return null;
                },
              ),
              if (isGuest) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: displayNameCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.authDisplayNameLabel,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: usernameCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.authUsernameLabel,
                  ),
                  validator: (val) {
                    final trimmed = val?.trim() ?? '';
                    if (trimmed.isEmpty) return null;
                    if (!usernamePattern.hasMatch(trimmed)) {
                      return l10n.authUsernameInvalidFormat;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.authPasswordLabel,
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return null;
                    if (val.length < 6) return l10n.authPasswordTooShort;
                    return null;
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogCtx).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            if (!(formKey.currentState?.validate() ?? false)) return;
            final email = emailCtrl.text.trim();
            final username = usernameCtrl.text.trim();
            final password = passwordCtrl.text;
            final displayName = displayNameCtrl.text.trim();

            context.read<AuthBloc>().add(
                  AuthBindEmailSubmitted(
                    email,
                    username: username.isEmpty ? null : username,
                    password: password.isEmpty ? null : password,
                    displayName: displayName.isEmpty ? null : displayName,
                  ),
                );
            Navigator.of(dialogCtx).pop();
          },
          child: Text(l10n.commonSave),
        ),
      ],
    ),
  );
}
