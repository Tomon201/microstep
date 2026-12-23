import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/profile_entities.dart';
import '../bloc/profile/profile_bloc.dart';
import '../bloc/profile/profile_event.dart';
import '../bloc/profile/profile_state.dart';
import '../widgets/activity_heatmap_widget.dart';
import '../widgets/profile_v11_widgets.dart';

/// Dedicated Activity & Statistics screen styled after the v11 Activity mockup:
/// - Top pill segmented switch: Calendar | Statistics
/// - Calendar tab: interactive monthly calendar with teal intensity circles,
///   current streak banner, API-backed achievements checklist, and GitHub heatmap.
/// - Statistics tab: week/month/year period selector, interactive bar chart,
///   and detailed metrics grid.
class ActivityCalendarPage extends StatelessWidget {
  const ActivityCalendarPage({
    super.key,
    this.profileBloc,
    this.initialTab = 0,
  });

  final ProfileBloc? profileBloc;
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    if (profileBloc != null) {
      return BlocProvider<ProfileBloc>.value(
        value: profileBloc!,
        child: _ActivityCalendarView(initialTab: initialTab),
      );
    }
    return BlocProvider<ProfileBloc>(
      create: (_) => sl<ProfileBloc>()..add(const ProfileDashboardRequested()),
      child: _ActivityCalendarView(initialTab: initialTab),
    );
  }
}

class _ActivityCalendarView extends StatefulWidget {
  const _ActivityCalendarView({required this.initialTab});

  final int initialTab;

  @override
  State<_ActivityCalendarView> createState() => _ActivityCalendarViewState();
}

class _ActivityCalendarViewState extends State<_ActivityCalendarView> {
  late int _selectedTab;
  late DateTime _displayedMonth;
  DateTime? _selectedDate;
  int? _selectedBarIndex;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, 1);
    final now = DateTime.now();
    _displayedMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  String _formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _monthTitle(int month, AppLocalizations l10n) {
    return switch (month) {
      1 => l10n.activityMonthJan,
      2 => l10n.activityMonthFeb,
      3 => l10n.activityMonthMar,
      4 => l10n.activityMonthApr,
      5 => l10n.activityMonthMay,
      6 => l10n.activityMonthJun,
      7 => l10n.activityMonthJul,
      8 => l10n.activityMonthAug,
      9 => l10n.activityMonthSep,
      10 => l10n.activityMonthOct,
      11 => l10n.activityMonthNov,
      _ => l10n.activityMonthDec,
    };
  }

  List<String> _weekdayLabels(AppLocalizations l10n) => [
        l10n.activityWeekdayMon,
        l10n.activityWeekdayTue,
        l10n.activityWeekdayWed,
        l10n.activityWeekdayThu,
        l10n.activityWeekdayFri,
        l10n.activityWeekdaySat,
        l10n.activityWeekdaySun,
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.activityTitle),
        centerTitle: true,
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          final Widget body;
          if (state is ProfileLoading) {
            body = const SingleChildScrollView(
              key: ValueKey<String>('activity_loading'),
              child: AdaptiveContentContainer(
                maxWidth: 820,
                child: SkeletonListView(itemCount: 4),
              ),
            );
          } else if (state is ProfileError) {
            body = ErrorStateView(
              key: const ValueKey<String>('activity_error'),
              message: state.message,
              onRetry: () => context
                  .read<ProfileBloc>()
                  .add(const ProfileDashboardRequested()),
            );
          } else if (state is! ProfileLoaded) {
            body = const SizedBox.shrink(
              key: ValueKey<String>('activity_idle'),
            );
          } else {
            final dashboard = state.dashboard;

            body = SingleChildScrollView(
              key: const ValueKey<String>('activity_loaded'),
              child: AdaptiveContentContainer(
                maxWidth: 820,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top pill switcher: Calendar | Statistics
                    MicrostepSegmentedBar<int>(
                      selectedValue: _selectedTab,
                      options: [
                        MicrostepSegmentOption(
                          value: 0,
                          label: l10n.activityTabCalendar,
                        ),
                        MicrostepSegmentOption(
                          value: 1,
                          label: l10n.activityTabStats,
                        ),
                      ],
                      onChanged: (tab) {
                        setState(() => _selectedTab = tab);
                        if (tab == 1 &&
                            state.detailedStats == null &&
                            !state.isLoadingStats) {
                          context.read<ProfileBloc>().add(
                                ProfileDetailedStatsRequested(
                                  state.selectedPeriod,
                                ),
                              );
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    AppAnimatedSwitch(
                      duration: AppMotion.standard,
                      alignment: Alignment.topCenter,
                      slideBegin: const Offset(0.03, 0),
                      child: KeyedSubtree(
                        key: ValueKey<int>(_selectedTab),
                        child: _selectedTab == 0
                            ? _buildCalendarTab(context, dashboard)
                            : _buildStatsTab(context, state),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return AppAnimatedSwitch(alignment: Alignment.topCenter, child: body);
        },
      ),
    );
  }

  Widget _buildCalendarTab(
    BuildContext context,
    ProfileDashboardEntity dashboard,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    final dayMap = <String, HeatmapDayEntity>{
      for (final d in dashboard.heatmap) d.studyDate: d,
    };

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstOfMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final leadingEmptyDays = firstOfMonth.weekday - 1; // Monday = 0
    final daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final totalGridCells =
        ((leadingEmptyDays + daysInMonth + 6) ~/ 7) * 7;
    final gridStart = firstOfMonth.subtract(Duration(days: leadingEmptyDays));

    final selectedKey =
        _selectedDate != null ? _formatDateKey(_selectedDate!) : null;
    final selectedDayData = selectedKey != null ? dayMap[selectedKey] : null;

    final unlockedAchievements =
        dashboard.achievements.where((a) => a.isUnlocked).length;
    final totalAchievements = dashboard.achievements.length;
    final achievementRatio = totalAchievements == 0
        ? 0.0
        : (unlockedAchievements / totalAchievements).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Monthly Calendar Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _displayedMonth = DateTime(
                            _displayedMonth.year,
                            _displayedMonth.month - 1,
                          );
                        });
                      },
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: AppMotion.resolve(context, AppMotion.fast),
                        child: Text(
                          '${_monthTitle(_displayedMonth.month, l10n)} ${_displayedMonth.year}',
                          key: ValueKey(
                            '${_displayedMonth.year}_${_displayedMonth.month}',
                          ),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _displayedMonth = DateTime(
                            _displayedMonth.year,
                            _displayedMonth.month + 1,
                          );
                        });
                      },
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: _weekdayLabels(l10n)
                      .map(
                        (label) => Expanded(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.55),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: totalGridCells,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 4,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, index) {
                    final date = gridStart.add(Duration(days: index));
                    final isCurrentMonth =
                        date.month == _displayedMonth.month &&
                            date.year == _displayedMonth.year;
                    final dateKey = _formatDateKey(date);
                    final activity = dayMap[dateKey];
                    final isToday = date == today;
                    final isSelected = _selectedDate != null &&
                        date.year == _selectedDate!.year &&
                        date.month == _selectedDate!.month &&
                        date.day == _selectedDate!.day;
                    final hasActivity =
                        activity != null && activity.intensityLevel > 0;

                    Color? bgColor;
                    Color textColor = isCurrentMonth
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurface.withValues(alpha: 0.28);

                    if (isToday) {
                      bgColor = theme.colorScheme.primary;
                      textColor = theme.colorScheme.onPrimary;
                    } else if (hasActivity) {
                      bgColor = colors.heatmapColorForIntensity(
                        activity.intensityLevel,
                      );
                      if (activity.intensityLevel >= 3) {
                        textColor = theme.colorScheme.onPrimary;
                      }
                    }

                    return GestureDetector(
                      onTap: () => setState(() => _selectedDate = date),
                      child: Center(
                        child: AnimatedScale(
                          scale: isSelected ? 1.12 : 1.0,
                          duration: AppMotion.resolve(context, AppMotion.fast),
                          curve: AppMotion.curve,
                          child: AnimatedContainer(
                            duration: AppMotion.resolve(context, AppMotion.fast),
                            curve: AppMotion.curve,
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: bgColor,
                              shape: BoxShape.circle,
                              border: isSelected && !isToday
                                  ? Border.all(
                                      color: theme.colorScheme.primary,
                                      width: 1.8,
                                    )
                                  : null,
                            ),
                            child: Text(
                              '${date.day}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: isToday || hasActivity || isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: textColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                AnimatedSize(
                  duration: AppMotion.resolve(context, AppMotion.standard),
                  curve: AppMotion.curve,
                  alignment: Alignment.topCenter,
                  child: _selectedDate != null
                      ? Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.22),
                              ),
                            ),
                            child: AppAnimatedSwitch(
                              duration: AppMotion.fast,
                              child: Text(
                                selectedDayData != null
                                    ? l10n.activityDaySummary(
                                        selectedDayData.studyDate,
                                        selectedDayData.lessonsCompleted,
                                        selectedDayData.cardsReviewed,
                                        selectedDayData.minutesSpent,
                                        selectedDayData.xpEarned,
                                      )
                                    : '${_formatDateKey(_selectedDate!)} · ${l10n.activityNoActivityOnDay}',
                                key: ValueKey<String>(selectedKey ?? 'none'),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Current streak banner card
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  color: colors.warningAmber,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppAnimatedIntCounter(
                        value: dashboard.currentStreak,
                        duration: AppMotion.count,
                        builder: (_, animatedStreak) => Text(
                          l10n.profileStreakDays(animatedStreak),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Text(
                        l10n.activityCurrentStreakLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: AppAnimatedIntCounter(
                    value: dashboard.longestStreak,
                    duration: AppMotion.count,
                    builder: (_, animatedLongest) => Text(
                      l10n.profileLongestStreak(animatedLongest),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (dashboard.achievements.isNotEmpty) ...[
          const SizedBox(height: 12),
          // Achievements Checklist Card (v11 mockup bottom card, backed by API)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.profileAchievementsTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        l10n.profileAchievementsProgress(
                          unlockedAchievements,
                          totalAchievements,
                        ),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AnimatedProgressBar(
                    value: achievementRatio,
                    height: 7,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  const SizedBox(height: 14),
                  ...dashboard.achievements.map((item) {
                    final meta = localizeAchievement(context, item);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Icon(
                            item.isUnlocked
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 20,
                            color: item.isUnlocked
                                ? colors.success
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.4),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              meta.title,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                decoration: item.isUnlocked
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: item.isUnlocked
                                    ? theme.colorScheme.onSurface
                                        .withValues(alpha: 0.65)
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          Text(
                            '${item.progress}/${item.target}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: item.isUnlocked
                                  ? colors.success
                                  : theme.colorScheme.onSurface
                                      .withValues(alpha: 0.6),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        ActivityHeatmapWidget(days: dashboard.heatmap),
      ],
    );
  }

  Widget _buildStatsTab(BuildContext context, ProfileLoaded state) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final detailed = state.detailedStats;
    final d = state.dashboard;

    final totalMinutes =
        detailed?.totalMinutes ?? d.stats.totalMinutesSpent;
    final totalLessons =
        detailed?.totalLessons ?? d.stats.totalLessonsCompleted;
    final completedCourses =
        detailed?.completedCoursesCount ?? d.stats.completedCoursesCount;
    final masteredWords =
        detailed?.masteredWordsCount ?? d.stats.masteredWordsCount;
    final avgScore =
        detailed?.averageScorePercent ?? d.stats.averageScorePercent;
    final bars = detailed?.bars ?? const <StatsBarEntity>[];

    final selectedBar = (_selectedBarIndex != null &&
            _selectedBarIndex! >= 0 &&
            _selectedBarIndex! < bars.length)
        ? bars[_selectedBarIndex!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Period Selector
        MicrostepSegmentedBar<StatsPeriod>(
          selectedValue: state.selectedPeriod,
          options: [
            MicrostepSegmentOption(
              value: StatsPeriod.week,
              label: l10n.activityPeriodWeek,
            ),
            MicrostepSegmentOption(
              value: StatsPeriod.month,
              label: l10n.activityPeriodMonth,
            ),
            MicrostepSegmentOption(
              value: StatsPeriod.year,
              label: l10n.activityPeriodYear,
            ),
          ],
          onChanged: (period) {
            setState(() => _selectedBarIndex = null);
            context
                .read<ProfileBloc>()
                .add(ProfileDetailedStatsRequested(period));
          },
        ),
        const SizedBox(height: 14),
        // Activity Bar Chart Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.activityChartTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    AppAnimatedSwitch(
                      duration: AppMotion.fast,
                      scaleBegin: 0.8,
                      child: state.isLoadingStats
                          ? const SizedBox(
                              key: ValueKey<bool>(true),
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const SizedBox.shrink(key: ValueKey<bool>(false)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ActivityBarChartWidget(
                  bars: bars,
                  selectedIndex: _selectedBarIndex,
                  onBarTap: (idx) => setState(() => _selectedBarIndex = idx),
                ),
                AnimatedSize(
                  duration: AppMotion.resolve(context, AppMotion.fast),
                  curve: AppMotion.curve,
                  alignment: Alignment.topCenter,
                  child: AppAnimatedSwitch(
                    duration: AppMotion.fast,
                    alignment: Alignment.topCenter,
                    child: selectedBar != null
                        ? Padding(
                            key: ValueKey<int?>(_selectedBarIndex),
                            padding: const EdgeInsets.only(top: 12),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                l10n.activityDaySummary(
                                  selectedBar.label,
                                  selectedBar.lessonsCompleted,
                                  selectedBar.cardsReviewed,
                                  selectedBar.minutesSpent,
                                  selectedBar.xpEarned,
                                ),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(
                            key: ValueKey<int?>(null),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // 2x2 Metrics Grid
        Row(
          children: [
            Expanded(
              child: _StatDetailTile(
                icon: Icons.schedule_rounded,
                accentColor: theme.colorScheme.primary,
                value: formatStudyDuration(totalMinutes, l10n),
                label: l10n.profileStudyTimeLabel,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatDetailTile(
                icon: Icons.check_circle_outline_rounded,
                accentColor: colors.success,
                value: '$totalLessons',
                numericValue: totalLessons,
                label: l10n.profileLessonsCompletedLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatDetailTile(
                icon: Icons.style_outlined,
                accentColor: colors.warningAmber,
                value: '$masteredWords',
                numericValue: masteredWords,
                label: l10n.profileMasteredWordsLabel,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatDetailTile(
                icon: Icons.bar_chart_rounded,
                accentColor: theme.colorScheme.primary,
                value: '${avgScore.round()}%',
                numericValue: avgScore.round(),
                formatter: (v) => '$v%',
                label: l10n.profileStatAvgScore,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  Icons.menu_book_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: Text(l10n.profileCompletedCoursesLabel),
                trailing: AppAnimatedIntCounter(
                  value: completedCourses,
                  duration: AppMotion.count,
                  builder: (_, val) => Text(
                    '$val',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.verified_outlined,
                  color: colors.success,
                ),
                title: Text(l10n.profileStatMistakesFixed),
                trailing: AppAnimatedIntCounter(
                  value: d.stats.totalMistakesFixed,
                  duration: AppMotion.count,
                  builder: (_, val) => Text(
                    '$val',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatDetailTile extends StatelessWidget {
  const _StatDetailTile({
    required this.icon,
    required this.accentColor,
    required this.value,
    required this.label,
    this.numericValue,
    this.formatter,
  });

  final IconData icon;
  final Color accentColor;
  final String value;
  final String label;
  final int? numericValue;
  final String Function(int value)? formatter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: accentColor, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (numericValue != null)
                    AppAnimatedIntCounter(
                      value: numericValue!,
                      duration: AppMotion.count,
                      builder: (_, animated) => Text(
                        formatter != null ? formatter!(animated) : '$animated',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: valueStyle,
                      ),
                    )
                  else
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: valueStyle,
                    ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
