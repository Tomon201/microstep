import '../../domain/entities/profile_entities.dart';

class LevelProgressModel extends LevelProgressEntity {
  const LevelProgressModel({
    required super.xpTotal,
    required super.level,
    required super.currentLevelXp,
    required super.nextLevelXp,
    required super.levelProgressPercent,
    required super.rankCode,
    required super.rankTitle,
  });

  factory LevelProgressModel.fromJson(Map<String, dynamic> json) {
    return LevelProgressModel(
      xpTotal: (json['xp_total'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      currentLevelXp: (json['current_level_xp'] as num?)?.toInt() ?? 0,
      nextLevelXp: (json['next_level_xp'] as num?)?.toInt() ?? 100,
      levelProgressPercent:
          (json['level_progress_percent'] as num?)?.toDouble() ?? 0.0,
      rankCode: (json['rank_code'] as String?) ?? 'novice',
      rankTitle: (json['rank_title'] as String?) ?? 'Новичок',
    );
  }
}

class HeatmapDayModel extends HeatmapDayEntity {
  const HeatmapDayModel({
    required super.studyDate,
    required super.lessonsCompleted,
    required super.cardsReviewed,
    super.mistakesFixed,
    required super.minutesSpent,
    super.xpEarned,
    required super.coinsEarned,
    required super.activityUnits,
    required super.intensityLevel,
  });

  factory HeatmapDayModel.fromJson(Map<String, dynamic> json) {
    return HeatmapDayModel(
      studyDate: (json['study_date']?.toString()) ?? '',
      lessonsCompleted: (json['lessons_completed'] as num?)?.toInt() ?? 0,
      cardsReviewed: (json['cards_reviewed'] as num?)?.toInt() ?? 0,
      mistakesFixed: (json['mistakes_fixed'] as num?)?.toInt() ?? 0,
      minutesSpent: (json['minutes_spent'] as num?)?.toInt() ?? 0,
      xpEarned: (json['xp_earned'] as num?)?.toInt() ?? 0,
      coinsEarned: (json['coins_earned'] as num?)?.toInt() ?? 0,
      activityUnits: (json['activity_units'] as num?)?.toInt() ?? 0,
      intensityLevel:
          ((json['intensity_level'] as num?)?.toInt() ?? 0).clamp(0, 4),
    );
  }
}

class AchievementModel extends AchievementEntity {
  const AchievementModel({
    required super.code,
    required super.title,
    required super.description,
    required super.icon,
    required super.progress,
    required super.target,
    required super.isUnlocked,
    super.unlockedAt,
  });

  factory AchievementModel.fromJson(Map<String, dynamic> json) {
    return AchievementModel(
      code: (json['code'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      icon: (json['icon'] as String?) ?? 'emoji_events',
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      target: (json['target'] as num?)?.toInt() ?? 1,
      isUnlocked: (json['is_unlocked'] as bool?) ?? false,
      unlockedAt: json['unlocked_at'] != null
          ? DateTime.tryParse(json['unlocked_at'].toString())
          : null,
    );
  }
}

class ProfileStatsModel extends ProfileStatsEntity {
  const ProfileStatsModel({
    super.totalStudyDays,
    super.totalLessonsCompleted,
    super.totalCardsReviewed,
    super.totalMistakesFixed,
    super.totalMinutesSpent,
    super.createdCoursesCount,
    super.enrolledCoursesCount,
    super.completedCoursesCount,
    super.averageScorePercent,
    super.bookmarkedCoursesCount,
    super.masteredWordsCount,
    super.createdFoldersCount,
    super.createdModulesCount,
  });

  factory ProfileStatsModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProfileStatsModel();
    return ProfileStatsModel(
      totalStudyDays: (json['total_study_days'] as num?)?.toInt() ?? 0,
      totalLessonsCompleted:
          (json['total_lessons_completed'] as num?)?.toInt() ?? 0,
      totalCardsReviewed:
          (json['total_cards_reviewed'] as num?)?.toInt() ?? 0,
      totalMistakesFixed:
          (json['total_mistakes_fixed'] as num?)?.toInt() ?? 0,
      totalMinutesSpent: (json['total_minutes_spent'] as num?)?.toInt() ?? 0,
      createdCoursesCount:
          (json['created_courses_count'] as num?)?.toInt() ?? 0,
      enrolledCoursesCount:
          (json['enrolled_courses_count'] as num?)?.toInt() ?? 0,
      completedCoursesCount:
          (json['completed_courses_count'] as num?)?.toInt() ?? 0,
      averageScorePercent:
          (json['average_score_percent'] as num?)?.toDouble() ?? 0.0,
      bookmarkedCoursesCount:
          (json['bookmarked_courses_count'] as num?)?.toInt() ?? 0,
      masteredWordsCount:
          (json['mastered_words_count'] as num?)?.toInt() ?? 0,
      createdFoldersCount:
          (json['created_folders_count'] as num?)?.toInt() ?? 0,
      createdModulesCount:
          (json['created_modules_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class StatsBarModel extends StatsBarEntity {
  const StatsBarModel({
    required super.label,
    required super.dateKey,
    super.minutesSpent,
    super.lessonsCompleted,
    super.cardsReviewed,
    super.xpEarned,
  });

  factory StatsBarModel.fromJson(Map<String, dynamic> json) {
    return StatsBarModel(
      label: (json['label'] as String?) ?? '',
      dateKey: (json['date_key'] as String?) ?? '',
      minutesSpent: (json['minutes_spent'] as num?)?.toInt() ?? 0,
      lessonsCompleted: (json['lessons_completed'] as num?)?.toInt() ?? 0,
      cardsReviewed: (json['cards_reviewed'] as num?)?.toInt() ?? 0,
      xpEarned: (json['xp_earned'] as num?)?.toInt() ?? 0,
    );
  }
}

class ProfileDetailedStatsModel extends ProfileDetailedStatsEntity {
  const ProfileDetailedStatsModel({
    required super.period,
    super.totalMinutes,
    super.totalLessons,
    super.completedCoursesCount,
    super.masteredWordsCount,
    super.averageScorePercent,
    super.currentStreak,
    super.longestStreak,
    super.bars,
    super.heatmap,
  });

  factory ProfileDetailedStatsModel.fromJson(Map<String, dynamic> json) {
    return ProfileDetailedStatsModel(
      period: StatsPeriod.fromApiValue((json['period'] as String?) ?? 'week'),
      totalMinutes: (json['total_minutes'] as num?)?.toInt() ?? 0,
      totalLessons: (json['total_lessons'] as num?)?.toInt() ?? 0,
      completedCoursesCount:
          (json['completed_courses_count'] as num?)?.toInt() ?? 0,
      masteredWordsCount:
          (json['mastered_words_count'] as num?)?.toInt() ?? 0,
      averageScorePercent:
          (json['average_score_percent'] as num?)?.toDouble() ?? 0.0,
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
      bars: (json['bars'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((b) => StatsBarModel.fromJson(Map<String, dynamic>.from(b)))
          .toList(),
      heatmap: (json['heatmap'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((h) => HeatmapDayModel.fromJson(Map<String, dynamic>.from(h)))
          .toList(),
    );
  }
}

class ProfileCourseItemModel extends ProfileCourseItemEntity {
  const ProfileCourseItemModel({
    required super.id,
    required super.title,
    super.coverUrl,
    required super.averageRating,
    required super.reviewsCount,
    required super.lessonsCount,
    required super.priceCoins,
    required super.isPublic,
    required super.isAiGenerated,
    super.progressPercent,
  });

  factory ProfileCourseItemModel.fromJson(Map<String, dynamic> json) {
    return ProfileCourseItemModel(
      id: json['id'] as String,
      title: (json['title'] as String?) ?? '',
      coverUrl: json['cover_url'] as String?,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      lessonsCount: (json['lessons_count'] as num?)?.toInt() ?? 0,
      priceCoins: (json['price_coins'] as num?)?.toInt() ?? 0,
      isPublic: (json['is_public'] as bool?) ?? true,
      isAiGenerated: (json['is_ai_generated'] as bool?) ?? false,
      progressPercent: (json['progress_percent'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ProfileDashboardModel extends ProfileDashboardEntity {
  const ProfileDashboardModel({
    required super.id,
    required super.username,
    required super.displayName,
    super.email,
    required super.bio,
    super.avatarUrl,
    super.isGuest,
    required super.coinsBalance,
    required super.levelInfo,
    required super.currentStreak,
    required super.longestStreak,
    super.lastStudyDate,
    super.pendingMistakesCount,
    required super.preferredLang,
    required super.reminderEnabled,
    required super.reminderTime,
    required super.stats,
    super.achievements,
    super.heatmap,
    super.createdCourses,
    super.enrolledCourses,
  });

  factory ProfileDashboardModel.fromJson(Map<String, dynamic> json) {
    final levelMap = json['level_info'];
    final statsMap = json['stats'];
    return ProfileDashboardModel(
      id: json['id'] as String,
      username: (json['username'] as String?) ?? '',
      displayName: (json['display_name'] as String?) ?? 'Пользователь',
      email: json['email'] as String?,
      bio: (json['bio'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
      isGuest: (json['is_guest'] as bool?) ?? false,
      coinsBalance: (json['coins_balance'] as num?)?.toInt() ?? 0,
      levelInfo: LevelProgressModel.fromJson(
        levelMap is Map ? Map<String, dynamic>.from(levelMap) : const {},
      ),
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
      lastStudyDate: json['last_study_date']?.toString(),
      pendingMistakesCount:
          (json['pending_mistakes_count'] as num?)?.toInt() ?? 0,
      preferredLang: (json['preferred_lang'] as String?) ?? 'ru',
      reminderEnabled: (json['reminder_enabled'] as bool?) ?? true,
      reminderTime: (json['reminder_time'] as String?) ?? '20:00',
      stats: ProfileStatsModel.fromJson(
        statsMap is Map ? Map<String, dynamic>.from(statsMap) : null,
      ),
      achievements: (json['achievements'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((a) => AchievementModel.fromJson(Map<String, dynamic>.from(a)))
          .toList(),
      heatmap: (json['heatmap'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((h) => HeatmapDayModel.fromJson(Map<String, dynamic>.from(h)))
          .toList(),
      createdCourses: (json['created_courses'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (c) =>
                ProfileCourseItemModel.fromJson(Map<String, dynamic>.from(c)),
          )
          .toList(),
      enrolledCourses: (json['enrolled_courses'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map(
            (c) =>
                ProfileCourseItemModel.fromJson(Map<String, dynamic>.from(c)),
          )
          .toList(),
    );
  }
}

class CoinPackModel extends CoinPackEntity {
  const CoinPackModel({
    required super.packId,
    required super.coins,
    required super.priceKzt,
    required super.subtitle,
    super.bonusBadge,
    super.isPopular,
  });

  factory CoinPackModel.fromJson(Map<String, dynamic> json) {
    return CoinPackModel(
      packId: (json['pack_id'] as String?) ?? 'pack_100',
      coins: (json['coins'] as num?)?.toInt() ?? 100,
      priceKzt: (json['price_kzt'] as num?)?.toInt() ?? 0,
      subtitle: (json['subtitle'] as String?) ?? '',
      bonusBadge: json['bonus_badge'] as String?,
      isPopular: (json['is_popular'] as bool?) ?? false,
    );
  }
}

class CoinTransactionModel extends CoinTransactionEntity {
  const CoinTransactionModel({
    required super.id,
    required super.amount,
    required super.txType,
    required super.description,
    required super.createdAt,
  });

  factory CoinTransactionModel.fromJson(Map<String, dynamic> json) {
    return CoinTransactionModel(
      id: json['id'] as String,
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      txType: (json['tx_type'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}

class WalletModel extends WalletEntity {
  const WalletModel({
    required super.coinsBalance,
    super.addedCoins,
    required super.aiCourseCostCoins,
    super.disclaimer,
    super.packs,
    super.recentTransactions,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      coinsBalance: (json['coins_balance'] as num?)?.toInt() ?? 0,
      addedCoins: (json['added_coins'] as num?)?.toInt() ?? 0,
      aiCourseCostCoins:
          (json['ai_course_cost_coins'] as num?)?.toInt() ?? 50,
      disclaimer: (json['disclaimer'] as String?) ?? '',
      packs: (json['packs'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((p) => CoinPackModel.fromJson(Map<String, dynamic>.from(p)))
          .toList(),
      recentTransactions:
          (json['recent_transactions'] as List<dynamic>? ?? const [])
              .whereType<Map>()
              .map(
                (t) =>
                    CoinTransactionModel.fromJson(Map<String, dynamic>.from(t)),
              )
              .toList(),
    );
  }
}
