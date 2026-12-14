import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/navigation_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../courses/presentation/pages/course_detail_page.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../settings/presentation/bloc/settings_event.dart';
import '../../../settings/presentation/bloc/settings_state.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../domain/entities/profile_entities.dart';
import '../bloc/profile/profile_bloc.dart';
import '../bloc/profile/profile_event.dart';
import '../bloc/profile/profile_state.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/profile_v11_widgets.dart';
import 'activity_calendar_page.dart';
import 'wallet_page.dart';

/// Profile screen styled after the v11 Light & Dark mockups:
/// - Avatar (with edit sheet), Rank/Level, XP bar.
/// - Streak & Balance / Activity Calendar quick cards.
/// - Learning Statistics (courses count, study time, avg score) + 7-day bar chart.
/// - Achievements strip & Course Progress cards.
/// - Quick Settings (Theme, Language, Reminders) & Logout with confirmation.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileBloc>(
      create: (_) => sl<ProfileBloc>()..add(const ProfileDashboardRequested()),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  bool _showAllEnrolled = false;
  bool _showAllCreated = false;

  void _openActivity(BuildContext context, {int initialTab = 0}) {
    final profileBloc = context.read<ProfileBloc>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActivityCalendarPage(
          profileBloc: profileBloc,
          initialTab: initialTab,
        ),
      ),
    );
  }

  Future<void> _openWallet(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const WalletPage()),
    );
    if (context.mounted) {
      context.read<ProfileBloc>().add(
            const ProfileDashboardRequested(silent: true),
          );
    }
  }

  Future<void> _showLanguagePicker(
    BuildContext context,
    String currentLocale,
  ) async {
    final l10n = AppLocalizations.of(context);
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.settingsLanguageSection,
                style: Theme.of(sheetCtx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              for (final entry in const [
                ('ru', 'Русский'),
                ('kk', 'Қазақша'),
                ('en', 'English'),
              ])
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  title: Text(entry.$2),
                  trailing: currentLocale == entry.$1
                      ? Icon(
                          Icons.check_circle_rounded,
                          color: Theme.of(sheetCtx).colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.of(sheetCtx).pop(entry.$1),
                ),
            ],
          ),
        ),
      ),
    );

    if (selected != null && context.mounted) {
      context.read<SettingsBloc>().add(SettingsLocaleChanged(selected));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return MultiBlocListener(
      listeners: [
        BlocListener<NavigationCubit, NavigationState>(
          listenWhen: (prev, curr) =>
              prev.selectedTab != curr.selectedTab &&
              curr.selectedTab == MainNavTab.profile,
          listener: (context, _) {
            context.read<ProfileBloc>().add(
                  const ProfileDashboardRequested(silent: true),
                );
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              prev.user?.coinsBalance != curr.user?.coinsBalance ||
              prev.user?.isGuest != curr.user?.isGuest ||
              prev.user?.email != curr.user?.email,
          listener: (context, state) {
            if (state.isAuthenticated) {
              context.read<ProfileBloc>().add(
                    const ProfileDashboardRequested(silent: true),
                  );
            }
          },
        ),
        BlocListener<ProfileBloc, ProfileState>(
          listenWhen: (prev, curr) {
            if (curr is! ProfileLoaded) return false;
            if (prev is! ProfileLoaded) return false;
            return prev.updateRevision != curr.updateRevision ||
                (curr.actionError != null &&
                    curr.actionError != prev.actionError);
          },
          listener: (context, state) {
            if (state is! ProfileLoaded) return;
            if (state.actionError != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.actionError!)),
              );
              return;
            }
            if (state.lastUpdatedUser != null) {
              context.read<AuthBloc>().add(
                    AuthUserSnapshotUpdated(user: state.lastUpdatedUser),
                  );
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.profileUpdatedSuccess)),
            );
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navProfile),
          actions: [
            BlocBuilder<SettingsBloc, SettingsState>(
              buildWhen: (p, c) =>
                  p.settings.reminderEnabled != c.settings.reminderEnabled,
              builder: (context, settingsState) {
                final enabled = settingsState.settings.reminderEnabled;
                return IconButton(
                  tooltip: l10n.homeNotificationsTooltip,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  ),
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        enabled
                            ? Icons.notifications_none_rounded
                            : Icons.notifications_off_outlined,
                      ),
                      if (enabled)
                        Positioned(
                          top: 1,
                          right: 1,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            IconButton(
              tooltip: l10n.settingsTitle,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              ),
            ),
          ],
        ),
        body: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const SingleChildScrollView(
                child: AdaptiveContentContainer(
                  maxWidth: 860,
                  child: SkeletonListView(itemCount: 4),
                ),
              );
            }
            if (state is ProfileError) {
              return ErrorStateView(
                message: state.message,
                onRetry: () => context
                    .read<ProfileBloc>()
                    .add(const ProfileDashboardRequested()),
              );
            }
            if (state is! ProfileLoaded) return const SizedBox.shrink();

            final d = state.dashboard;
            final levelInfo = d.levelInfo;
            final levelRatio =
                (levelInfo.levelProgressPercent / 100.0).clamp(0.0, 1.0);
            final bars = state.detailedStats?.bars ?? const <StatsBarEntity>[];

            return RefreshIndicator(
              onRefresh: () async => context
                  .read<ProfileBloc>()
                  .add(const ProfileDashboardRequested(silent: true)),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: AdaptiveContentContainer(
                  maxWidth: 860,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (d.isGuest) ...[
                        _GuestUpgradeBanner(
                          onTap: () => showBindOrUpgradeEmailDialog(
                            context,
                            isGuest: true,
                            initialEmail: d.email,
                            initialDisplayName: d.displayName,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      // Hero Profile Card (v11 Light & Dark)
                      _ProfileHeroCard(
                        dashboard: d,
                        levelRatio: levelRatio,
                        isUpdating: state.isUpdating,
                        onEditTap: () => showEditProfileSheet(context, d),
                      ),
                      const SizedBox(height: 12),
                      // Streak + Balance Row (2-column)
                      Row(
                        children: [
                          Expanded(
                            child: Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () =>
                                    _openActivity(context, initialTab: 0),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      TintedIconBadge(
                                        icon: Icons.local_fire_department_rounded,
                                        color: colors.warningAmber,
                                        size: 42,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              l10n.profileStreakDays(
                                                d.currentStreak,
                                              ),
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            Text(
                                              l10n.profileStreakSubtitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: theme
                                                    .colorScheme.onSurface
                                                    .withValues(alpha: 0.65),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => _openWallet(context),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      TintedIconBadge(
                                        icon: Icons.monetization_on_rounded,
                                        color: colors.warningAmber,
                                        size: 42,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${d.coinsBalance}',
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            Text(
                                              l10n.profileBalanceTitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: theme
                                                    .colorScheme.onSurface
                                                    .withValues(alpha: 0.65),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      TintedIconBadge(
                                        icon: Icons.add,
                                        size: 32,
                                        iconSize: 18,
                                        borderRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Full-width Activity Calendar & Stats Shortcut
                      Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => _openActivity(context, initialTab: 0),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                TintedIconBadge(
                                  icon: Icons.calendar_month_rounded,
                                  color: theme.colorScheme.primary,
                                  size: 42,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.profileActivityCalendarTitle,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        '${l10n.profileActivityCalendarSubtitle} · ${l10n.profileLongestStreak(d.longestStreak)}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.65),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      // Learning Statistics Section
                      SectionHeaderRow(
                        title: l10n.profileLearningStatsTitle,
                        actionLabel: l10n.profileDetailedStatsAction,
                        onActionTap: () =>
                            _openActivity(context, initialTab: 1),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _StatKpiBox(
                              icon: Icons.menu_book_outlined,
                              value: '${d.stats.enrolledCoursesCount}',
                              label: l10n.profileStatCourses,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatKpiBox(
                              icon: Icons.schedule_outlined,
                              value: formatStudyDuration(
                                d.stats.totalMinutesSpent,
                                l10n,
                              ),
                              label: l10n.profileStatStudyTime,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatKpiBox(
                              icon: Icons.bar_chart_rounded,
                              value: '${d.stats.averageScorePercent.round()}%',
                              label: l10n.profileStatAvgScore,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _LearningOverviewCard(
                        dashboard: d,
                        bars: bars,
                        onOpenStats: () =>
                            _openActivity(context, initialTab: 1),
                      ),
                      if (d.achievements.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        AchievementsStripWidget(
                          achievements: d.achievements,
                          onSeeAllTap: () => showAllAchievementsSheet(
                            context,
                            d.achievements,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      // Course Progress Section (Enrolled courses)
                      _ProfileCoursesSection(
                        title: l10n.profileCourseProgressTitle,
                        courses: d.enrolledCourses,
                        showAll: _showAllEnrolled,
                        onToggleShowAll: d.enrolledCourses.length > 3
                            ? () => setState(
                                  () => _showAllEnrolled = !_showAllEnrolled,
                                )
                            : null,
                      ),
                      if (d.createdCourses.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _ProfileCoursesSection(
                          title: l10n.profileCreatedCoursesTitle,
                          courses: d.createdCourses,
                          showAll: _showAllCreated,
                          onToggleShowAll: d.createdCourses.length > 3
                              ? () => setState(
                                    () => _showAllCreated = !_showAllCreated,
                                  )
                              : null,
                        ),
                      ],
                      const SizedBox(height: 18),
                      // Quick Settings & Account Card (matches light mockup)
                      _QuickSettingsCard(
                        onOpenSettings: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SettingsPage(),
                          ),
                        ),
                        onPickLanguage: (code) =>
                            _showLanguagePicker(context, code),
                        onLogout: () => showLogoutConfirmationDialog(context),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GuestUpgradeBanner extends StatelessWidget {
  const _GuestUpgradeBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.warningAmber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.warningAmber.withValues(alpha: 0.32),
        ),
      ),
      child: Row(
        children: [
          TintedIconBadge(
            icon: Icons.person_pin_outlined,
            color: colors.warningAmber,
            size: 40,
            iconSize: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.profileGuestBannerTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  l10n.profileGuestBannerSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            onPressed: onTap,
            child: Text(l10n.profileGuestUpgradeAction),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeroCard extends StatelessWidget {
  const _ProfileHeroCard({
    required this.dashboard,
    required this.levelRatio,
    required this.isUpdating,
    required this.onEditTap,
  });

  final ProfileDashboardEntity dashboard;
  final double levelRatio;
  final bool isUpdating;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final levelInfo = dashboard.levelInfo;
    final hasAvatar =
        dashboard.avatarUrl != null && dashboard.avatarUrl!.isNotEmpty;
    final initial = dashboard.displayName.isNotEmpty
        ? dashboard.displayName[0].toUpperCase()
        : '?';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onEditTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.surface,
                theme.colorScheme.primary.withValues(alpha: 0.06),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor:
                            theme.colorScheme.primary.withValues(alpha: 0.16),
                        child: hasAvatar
                            ? ClipOval(
                                child: Image.network(
                                  dashboard.avatarUrl!,
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Text(
                                    initial,
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              )
                            : Text(
                                initial,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.cardBorder),
                          ),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 13,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                dashboard.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (dashboard.isGuest) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.warningAmber
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  l10n.authGuestBadge,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.warningAmber,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${levelInfo.rankTitle} · @${dashboard.username}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                          ),
                        ),
                        if (dashboard.bio.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            dashboard.bio,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isUpdating)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    l10n.profileLevelFull(levelInfo.level),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${levelInfo.currentLevelXp} / ${levelInfo.nextLevelXp} XP',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: levelRatio,
                minHeight: 8,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatKpiBox extends StatelessWidget {
  const _StatKpiBox({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 22),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LearningOverviewCard extends StatelessWidget {
  const _LearningOverviewCard({
    required this.dashboard,
    required this.bars,
    required this.onOpenStats,
  });

  final ProfileDashboardEntity dashboard;
  final List<StatsBarEntity> bars;
  final VoidCallback onOpenStats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stats = dashboard.stats;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onOpenStats,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final metrics = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CompactMetricRow(
                    icon: Icons.schedule_rounded,
                    label: l10n.profileStudyTimeLabel,
                    value: formatStudyDuration(stats.totalMinutesSpent, l10n),
                  ),
                  const SizedBox(height: 8),
                  _CompactMetricRow(
                    icon: Icons.menu_book_rounded,
                    label: l10n.profileCompletedCoursesLabel,
                    value: '${stats.completedCoursesCount}',
                  ),
                  const SizedBox(height: 8),
                  _CompactMetricRow(
                    icon: Icons.style_rounded,
                    label: l10n.profileMasteredWordsLabel,
                    value: '${stats.masteredWordsCount}',
                  ),
                  const SizedBox(height: 8),
                  _CompactMetricRow(
                    icon: Icons.check_circle_outline_rounded,
                    label: l10n.profileLessonsCompletedLabel,
                    value: '${stats.totalLessonsCompleted}',
                  ),
                ],
              );

              final chart = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.profileHeatmapTitle,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ActivityBarChartWidget(bars: bars, compact: true),
                ],
              );

              if (constraints.maxWidth < 360) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    metrics,
                    const SizedBox(height: 14),
                    chart,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 6, child: metrics),
                  const SizedBox(width: 14),
                  Expanded(flex: 5, child: chart),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CompactMetricRow extends StatelessWidget {
  const _CompactMetricRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          value,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _ProfileCoursesSection extends StatelessWidget {
  const _ProfileCoursesSection({
    required this.title,
    required this.courses,
    required this.showAll,
    this.onToggleShowAll,
  });

  final String title;
  final List<ProfileCourseItemEntity> courses;
  final bool showAll;
  final VoidCallback? onToggleShowAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final visibleCourses =
        showAll || courses.length <= 3 ? courses : courses.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeaderRow(
          title: title,
          actionLabel: onToggleShowAll == null
              ? null
              : (showAll ? l10n.profileShowLessAction : l10n.profileSeeAllAction),
          onActionTap: onToggleShowAll,
        ),
        const SizedBox(height: 10),
        if (courses.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.profileNoCoursesYet,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ),
          )
        else
          ...visibleCourses.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CourseDetailPage(courseId: c.id),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        if (c.coverUrl != null && c.coverUrl!.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              c.coverUrl!,
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const TintedIconBadge(
                                icon: Icons.menu_book_rounded,
                                size: 44,
                              ),
                            ),
                          )
                        else
                          const TintedIconBadge(
                            icon: Icons.menu_book_rounded,
                            size: 44,
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: LinearProgressIndicator(
                                      value: (c.progressPercent / 100.0)
                                          .clamp(0.0, 1.0),
                                      minHeight: 6,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${c.progressPercent.round()}%',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickSettingsCard extends StatelessWidget {
  const _QuickSettingsCard({
    required this.onOpenSettings,
    required this.onPickLanguage,
    required this.onLogout,
  });

  final VoidCallback onOpenSettings;
  final ValueChanged<String> onPickLanguage;
  final VoidCallback onLogout;

  String _languageName(String code) {
    return switch (code) {
      'kk' => 'Қазақша',
      'en' => 'English',
      _ => 'Русский',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        final settings = settingsState.settings;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeaderRow(
              title: l10n.settingsTitle,
              actionLabel: l10n.profileAllSettingsAction,
              onActionTap: onOpenSettings,
            ),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.dark_mode_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.settingsAppearanceSection,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          style: SegmentedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text(l10n.settingsThemeLight),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text(l10n.settingsThemeDark),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text(l10n.settingsThemeSystem),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (sel) =>
                              context.read<SettingsBloc>().add(
                                    SettingsThemeChanged(sel.first),
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.language_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.settingsLanguageSection),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _languageName(settings.localeCode),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                    onTap: () => onPickLanguage(settings.localeCode),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: Icon(
                      Icons.notifications_none_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.settingsRemindersToggle),
                    value: settings.reminderEnabled,
                    onChanged: (enabled) => context.read<SettingsBloc>().add(
                          SettingsReminderUpdated(
                            enabled: enabled,
                            reminderTime: settings.reminderTime,
                          ),
                        ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.tune_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(l10n.profileAllSettingsAction),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: onOpenSettings,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.logout_rounded,
                      color: theme.colorScheme.error,
                    ),
                    title: Text(
                      l10n.settingsLogoutButton,
                      style: TextStyle(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: onLogout,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
