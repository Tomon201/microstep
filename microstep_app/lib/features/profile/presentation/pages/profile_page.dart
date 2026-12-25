import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/navigation_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/guest_auth_guard.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../courses/presentation/pages/course_detail_page.dart';
import '../../domain/entities/profile_entities.dart';
import '../bloc/profile/profile_bloc.dart';
import '../bloc/profile/profile_event.dart';
import '../bloc/profile/profile_state.dart';
import '../widgets/activity_heatmap_widget.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/profile_v11_widgets.dart';
import 'activity_calendar_page.dart';
import 'wallet_page.dart';

/// Profile screen styled after the v11 Light & Dark mockups:
/// - Avatar (with edit sheet), Rank/Level, XP bar.
/// - Streak & Balance quick cards.
/// - Chart-first Learning Statistics + 7-day bar chart (tap opens details).
/// - Interactive GitHub-style Activity Heatmap.
/// - Achievements strip & grouped Course Progress.
/// - Quick Settings (Theme, Language, Reminders) & Logout with confirmation.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  ProfileBloc? _maybeReadProfileBloc(BuildContext context) {
    try {
      return BlocProvider.of<ProfileBloc>(context);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_maybeReadProfileBloc(context) != null) {
      return const _ProfileView();
    }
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
      AppPageRoute(
        builder: (_) => ActivityCalendarPage(
          profileBloc: profileBloc,
          initialTab: initialTab,
        ),
      ),
    );
  }

  Future<void> _openWallet(BuildContext context) async {
    await Navigator.of(context).push(
      AppPageRoute(builder: (_) => const WalletPage()),
    );
    if (context.mounted) {
      context.read<ProfileBloc>().add(
            const ProfileDashboardRequested(silent: true),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isGuest = context.select<AuthBloc, bool>((b) => b.state.isGuest);
    final isWide = AdaptiveBreakpoints.isWide(context);
    final bottomPadding = isWide ? 24.0 : 104.0;

    return MultiBlocListener(
      listeners: [
        BlocListener<NavigationCubit, NavigationState>(
          listenWhen: (prev, curr) =>
              prev.selectedTab != curr.selectedTab &&
              curr.selectedTab == MainNavTab.profile,
          listener: (context, _) {
            if (!context.read<AuthBloc>().state.isGuest) {
              context.read<ProfileBloc>().add(
                    const ProfileDashboardRequested(silent: true),
                  );
            }
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              prev.user?.id != curr.user?.id ||
              prev.user?.coinsBalance != curr.user?.coinsBalance ||
              prev.user?.isGuest != curr.user?.isGuest ||
              prev.user?.email != curr.user?.email ||
              prev.user?.displayName != curr.user?.displayName ||
              prev.user?.username != curr.user?.username ||
              prev.user?.bio != curr.user?.bio ||
              prev.user?.avatarUrl != curr.user?.avatarUrl,
          listener: (context, state) {
            if (state.isAuthenticated && !state.isGuest) {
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
          title: Text(
            l10n.navProfile,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: SettingsHeaderButton(),
            ),
          ],
        ),
        body: isGuest
            ? SingleChildScrollView(
                child: AdaptiveContentContainer(
                  maxWidth: 640,
                  padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
                  child: _GuestProfileCard(
                    onLoginTap: () async {
                      final ok = await openAuthForGuest(context);
                      if (ok && context.mounted) {
                        context
                            .read<ProfileBloc>()
                            .add(const ProfileDashboardRequested(silent: true));
                      }
                    },
                    onRegisterTap: () async {
                      final ok = await openAuthForGuest(
                        context,
                        initialRegisterMode: true,
                      );
                      if (ok && context.mounted) {
                        context
                            .read<ProfileBloc>()
                            .add(const ProfileDashboardRequested(silent: true));
                      }
                    },
                  ),
                ),
              )
            : BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  final Widget body;
                  if (state is ProfileLoading) {
                    body = const SingleChildScrollView(
                      key: ValueKey<String>('profile_loading'),
                      child: AdaptiveContentContainer(
                        maxWidth: 860,
                        child: SkeletonListView(itemCount: 4),
                      ),
                    );
                  } else if (state is ProfileError) {
                    body = ErrorStateView(
                      key: const ValueKey<String>('profile_error'),
                      message: state.message,
                      onRetry: () => context
                          .read<ProfileBloc>()
                          .add(const ProfileDashboardRequested()),
                    );
                  } else if (state is! ProfileLoaded) {
                    body = const SizedBox.shrink(
                      key: ValueKey<String>('profile_idle'),
                    );
                  } else {
                    final d = state.dashboard;
                    final levelInfo = d.levelInfo;
                    final levelRatio =
                        (levelInfo.levelProgressPercent / 100.0).clamp(0.0, 1.0);
                    final bars =
                        state.detailedStats?.bars ?? const <StatsBarEntity>[];

                    body = RefreshIndicator(
                      key: const ValueKey<String>('profile_loaded'),
                      onRefresh: () async => context
                          .read<ProfileBloc>()
                          .add(const ProfileDashboardRequested(silent: true)),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: AdaptiveContentContainer(
                          maxWidth: 860,
                          padding: EdgeInsets.fromLTRB(
                            16,
                            14,
                            16,
                            bottomPadding,
                          ),
                          child: StaggeredColumn(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Hero Profile Card (avatar, bio, amber rank pill, XP bar)
                              _ProfileHeroCard(
                                dashboard: d,
                                levelRatio: levelRatio,
                                isUpdating: state.isUpdating,
                                onEditTap: () =>
                                    showEditProfileSheet(context, d),
                                onWalletTap: () => _openWallet(context),
                              ),
                              const SizedBox(height: 12),
                              // Two metric cards in a row: Streak | Balance ₸ (+)
                              Row(
                                children: [
                                  Expanded(
                                    child: _MetricQuickCard(
                                      icon: Icons.local_fire_department_rounded,
                                      accentColor:
                                          context.microstepColors.warningAmber,
                                      label: l10n.activityCurrentStreakLabel,
                                      value: l10n.profileStreakDays(
                                        d.currentStreak,
                                      ),
                                      onTap: () => _openActivity(
                                        context,
                                        initialTab: 0,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _MetricQuickCard(
                                      icon: Icons.monetization_on_rounded,
                                      accentColor:
                                          context.microstepColors.warningAmber,
                                      label: l10n.profileBalanceTitle,
                                      value: '${d.coinsBalance} ₸',
                                      showPlusButton: true,
                                      onTap: () => _openWallet(context),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              // Activity heatmap + 7-day overview
                              SectionHeaderRow(
                                title: l10n.profileLearningStatsTitle,
                                actionLabel: l10n.profileDetailedStatsAction,
                                onActionTap: () =>
                                    _openActivity(context, initialTab: 1),
                              ),
                              const SizedBox(height: 10),
                              ActivityHeatmapWidget(days: d.heatmap),
                              const SizedBox(height: 14),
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
                                          () => _showAllEnrolled =
                                              !_showAllEnrolled,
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
                                            () => _showAllCreated =
                                                !_showAllCreated,
                                          )
                                      : null,
                                ),
                              ],
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return AppAnimatedSwitch(
                    alignment: Alignment.topCenter,
                    child: body,
                  );
                },
              ),
      ),
    );
  }
}

class _GuestProfileCard extends StatelessWidget {
  const _GuestProfileCard({
    required this.onLoginTap,
    required this.onRegisterTap,
  });

  final VoidCallback onLoginTap;
  final VoidCallback onRegisterTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 38,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.52),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.guestModeTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.guestProfileDescription,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onLoginTap,
                    child: Text(l10n.authLoginButton),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onRegisterTap,
                    child: Text(l10n.authRegisterTab),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricQuickCard extends StatelessWidget {
  const _MetricQuickCard({
    required this.icon,
    required this.accentColor,
    required this.label,
    required this.value,
    required this.onTap,
    this.showPlusButton = false,
  });

  final IconData icon;
  final Color accentColor;
  final String label;
  final String value;
  final VoidCallback onTap;
  final bool showPlusButton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PressableScale(
      pressedScale: 0.96,
      enableHaptics: true,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: accentColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.62),
                        ),
                      ),
                    ],
                  ),
                ),
                if (showPlusButton)
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
              ],
            ),
          ),
        ),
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
    required this.onWalletTap,
  });

  final ProfileDashboardEntity dashboard;
  final double levelRatio;
  final bool isUpdating;
  final VoidCallback onEditTap;
  final VoidCallback onWalletTap;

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

    return PressableScale(
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onEditTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Hero(
                          tag: 'profile_user_avatar',
                          child: CircleAvatar(
                            radius: 32,
                            backgroundColor: theme.colorScheme.primary
                                .withValues(alpha: 0.16),
                            child: hasAvatar
                                ? ClipOval(
                                    child: Image.network(
                                      dashboard.avatarUrl!,
                                      width: 64,
                                      height: 64,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Text(
                                        initial,
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  )
                                : Text(
                                    initial,
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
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
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.warningAmber.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${l10n.profileLevelFull(levelInfo.level)} • ${levelInfo.rankTitle}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.warningAmber,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  AppAnimatedIntCounter(
                    value: levelInfo.currentLevelXp,
                    duration: AppMotion.count,
                    builder: (_, animatedXp) => Text(
                      '$animatedXp / ${levelInfo.nextLevelXp} XP',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AnimatedProgressBar(
                value: levelRatio,
                height: 8,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.profileXpToNextLevel(
                  (levelInfo.nextLevelXp - levelInfo.currentLevelXp)
                      .clamp(0, levelInfo.nextLevelXp),
                  levelInfo.level + 1,
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
                ),
              ),
              const SizedBox(height: 12),
              Divider(
                height: 1,
                color: colors.cardBorder.withValues(alpha: 0.55),
              ),
              const SizedBox(height: 6),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onWalletTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 16,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.55),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.profileBalanceTitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.65),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      AppAnimatedIntCounter(
                        value: dashboard.coinsBalance,
                        duration: AppMotion.count,
                        builder: (_, animatedCoins) => Text(
                          '$animatedCoins ${l10n.commonCoinsShort}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.78),
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.42),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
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
                    numericValue: stats.completedCoursesCount,
                  ),
                  const SizedBox(height: 8),
                  _CompactMetricRow(
                    icon: Icons.style_rounded,
                    label: l10n.profileMasteredWordsLabel,
                    value: '${stats.masteredWordsCount}',
                    numericValue: stats.masteredWordsCount,
                  ),
                  const SizedBox(height: 8),
                  _CompactMetricRow(
                    icon: Icons.check_circle_outline_rounded,
                    label: l10n.profileLessonsCompletedLabel,
                    value: '${stats.totalLessonsCompleted}',
                    numericValue: stats.totalLessonsCompleted,
                  ),
                  const SizedBox(height: 8),
                  _CompactMetricRow(
                    icon: Icons.bar_chart_rounded,
                    label: l10n.profileStatAvgScore,
                    value: '${stats.averageScorePercent.round()}%',
                    numericValue: stats.averageScorePercent.round(),
                    formatter: (v) => '$v%',
                  ),
                ],
              );

              final chart = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.activityPeriodWeek,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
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
    this.numericValue,
    this.formatter,
  });

  final IconData icon;
  final String label;
  final String value;
  final int? numericValue;
  final String Function(int value)? formatter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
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
        if (numericValue != null)
          AppAnimatedIntCounter(
            value: numericValue!,
            duration: AppMotion.count,
            builder: (_, animated) => Text(
              formatter != null ? formatter!(animated) : '$animated',
              style: valueStyle,
            ),
          )
        else
          Text(value, style: valueStyle),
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
          Card(
            child: AnimatedSize(
              duration: AppMotion.resolve(context, AppMotion.standard),
              curve: AppMotion.curve,
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  for (var i = 0; i < visibleCourses.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    InkWell(
                      borderRadius: BorderRadius.vertical(
                        top: i == 0 ? const Radius.circular(18) : Radius.zero,
                        bottom: i == visibleCourses.length - 1
                            ? const Radius.circular(18)
                            : Radius.zero,
                      ),
                      onTap: () => Navigator.of(context).push(
                        AppPageRoute(
                          builder: (_) => CourseDetailPage(
                            courseId: visibleCourses[i].id,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            if (visibleCourses[i].coverUrl != null &&
                                visibleCourses[i].coverUrl!.isNotEmpty)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  visibleCourses[i].coverUrl!,
                                  width: 44,
                                  height: 44,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Icon(
                                    Icons.menu_book_rounded,
                                    size: 26,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              )
                            else
                              Icon(
                                Icons.menu_book_rounded,
                                size: 26,
                                color: theme.colorScheme.primary,
                              ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    visibleCourses[i].title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AnimatedProgressBar(
                                          value: (visibleCourses[i]
                                                      .progressPercent /
                                                  100.0)
                                              .clamp(0.0, 1.0),
                                          height: 6,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      AppAnimatedIntCounter(
                                        value: visibleCourses[i]
                                            .progressPercent
                                            .round(),
                                        duration: AppMotion.count,
                                        builder: (_, animatedPct) => Text(
                                          '$animatedPct%',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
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
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
