import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../courses/presentation/pages/course_detail_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../domain/entities/profile_entities.dart';
import '../bloc/profile/profile_bloc.dart';
import '../bloc/profile/profile_event.dart';
import '../bloc/profile/profile_state.dart';
import '../widgets/activity_heatmap_widget.dart';
import 'wallet_page.dart';

/// Profile screen styled after Photos 7, 8 & 12:
/// - Avatar + Rank/Level + XP progress hero card.
/// - 2-column Streak & Balance row with `+` top-up button.
/// - GitHub-style Activity Heatmap card.
/// - 3-column Statistics cards & Course Progress cards.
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

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  Future<void> _showEditProfileDialog(
    BuildContext context,
    ProfileDashboardEntity dashboard,
  ) async {
    final l10n = AppLocalizations.of(context);
    final nameCtrl = TextEditingController(text: dashboard.displayName);
    final bioCtrl = TextEditingController(text: dashboard.bio);
    final avatarCtrl = TextEditingController(text: dashboard.avatarUrl ?? '');

    await showDialogWithControllers<void>(
      context: context,
      controllers: [nameCtrl, bioCtrl, avatarCtrl],
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.profileEditTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: l10n.profileDisplayNameLabel,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bioCtrl,
                maxLines: 3,
                decoration: InputDecoration(labelText: l10n.profileBioLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: avatarCtrl,
                decoration: InputDecoration(
                  labelText: l10n.profileAvatarUrlLabel,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              final avatar = avatarCtrl.text.trim();
              context.read<ProfileBloc>().add(
                    ProfileInfoUpdated(
                      displayName: nameCtrl.text.trim(),
                      bio: bioCtrl.text.trim(),
                      avatarUrl: avatar.isEmpty ? null : avatar,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navProfile),
        actions: [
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

          return RefreshIndicator(
            onRefresh: () async => context
                .read<ProfileBloc>()
                .add(const ProfileDashboardRequested()),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: AdaptiveContentContainer(
                maxWidth: 860,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Profile Hero Card with XP progress bar (Photos 7 & 12)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: theme.colorScheme.primary
                                      .withValues(alpha: 0.16),
                                  backgroundImage: (d.avatarUrl != null &&
                                          d.avatarUrl!.isNotEmpty)
                                      ? NetworkImage(d.avatarUrl!)
                                      : null,
                                  child: (d.avatarUrl == null ||
                                          d.avatarUrl!.isEmpty)
                                      ? Text(
                                          d.displayName.isNotEmpty
                                              ? d.displayName[0].toUpperCase()
                                              : '?',
                                          style: theme.textTheme.headlineSmall
                                              ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        d.displayName,
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        '${levelInfo.rankTitle} · @${d.username}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.65),
                                        ),
                                      ),
                                      if (d.bio.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          d.bio,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: l10n.commonEdit,
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () =>
                                      _showEditProfileDialog(context, d),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Text(
                                  l10n.commonLevelShort(levelInfo.level),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${levelInfo.currentLevelXp} / ${levelInfo.nextLevelXp} XP',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.7),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: levelRatio,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // 2-Column Streak & Balance Cards (Photos 7 & 12)
                    Row(
                      children: [
                        Expanded(
                          child: Card(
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
                                          l10n.profileLongestStreak(
                                            d.longestStreak,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const WalletPage(),
                                  ),
                                );
                                if (context.mounted) {
                                  context.read<ProfileBloc>().add(
                                        const ProfileDashboardRequested(),
                                      );
                                }
                              },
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
                                            style: theme.textTheme.bodySmall,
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
                    const SizedBox(height: 14),
                    // GitHub-style Activity Heatmap (Plan v9)
                    ActivityHeatmapWidget(days: d.heatmap),
                    const SizedBox(height: 18),
                    SectionHeaderRow(title: l10n.profileStatsTitle),
                    const SizedBox(height: 10),
                    // 3-Column Statistics Cards (Photo 7)
                    Row(
                      children: [
                        Expanded(
                          child: _StatBoxCard(
                            icon: Icons.menu_book_outlined,
                            value: '${d.stats.totalLessonsCompleted}',
                            label: l10n.profileStatLessons,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatBoxCard(
                            icon: Icons.style_outlined,
                            value: '${d.stats.totalCardsReviewed}',
                            label: l10n.profileStatCards,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatBoxCard(
                            icon: Icons.schedule_outlined,
                            value: '${d.stats.totalMinutesSpent}',
                            label: l10n.profileStatMinutes,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _ProfileCoursesSection(
                      title: l10n.profileEnrolledCoursesTitle,
                      courses: d.enrolledCourses,
                    ),
                    const SizedBox(height: 16),
                    _ProfileCoursesSection(
                      title: l10n.profileCreatedCoursesTitle,
                      courses: d.createdCourses,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatBoxCard extends StatelessWidget {
  const _StatBoxCard({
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
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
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
    );
  }
}

class _ProfileCoursesSection extends StatelessWidget {
  const _ProfileCoursesSection({
    required this.title,
    required this.courses,
  });

  final String title;
  final List<ProfileCourseItemEntity> courses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeaderRow(title: title),
        const SizedBox(height: 10),
        if (courses.isEmpty)
          Text(
            l10n.profileNoCoursesYet,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          )
        else
          ...courses.map(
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
                                      borderRadius: BorderRadius.circular(3),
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
