import 'package:equatable/equatable.dart';

class LevelProgressEntity extends Equatable {
  const LevelProgressEntity({
    required this.xpTotal,
    required this.level,
    required this.currentLevelXp,
    required this.nextLevelXp,
    required this.levelProgressPercent,
    required this.rankCode,
    required this.rankTitle,
  });

  final int xpTotal;
  final int level;
  final int currentLevelXp;
  final int nextLevelXp;
  final double levelProgressPercent;
  final String rankCode;
  final String rankTitle;

  @override
  List<Object?> get props => [
        xpTotal,
        level,
        currentLevelXp,
        nextLevelXp,
        levelProgressPercent,
        rankCode,
        rankTitle,
      ];
}

/// GitHub-style teal activity heatmap cell (`intensityLevel` in `0..4`).
class HeatmapDayEntity extends Equatable {
  const HeatmapDayEntity({
    required this.studyDate,
    required this.lessonsCompleted,
    required this.cardsReviewed,
    this.mistakesFixed = 0,
    required this.minutesSpent,
    this.xpEarned = 0,
    required this.coinsEarned,
    required this.activityUnits,
    required this.intensityLevel,
  });

  final String studyDate; // YYYY-MM-DD
  final int lessonsCompleted;
  final int cardsReviewed;
  final int mistakesFixed;
  final int minutesSpent;
  final int xpEarned;
  final int coinsEarned;
  final int activityUnits;
  final int intensityLevel; // 0..4

  @override
  List<Object?> get props => [
        studyDate,
        lessonsCompleted,
        cardsReviewed,
        mistakesFixed,
        minutesSpent,
        xpEarned,
        coinsEarned,
        activityUnits,
        intensityLevel,
      ];
}

class AchievementEntity extends Equatable {
  const AchievementEntity({
    required this.code,
    required this.title,
    required this.description,
    required this.icon,
    required this.progress,
    required this.target,
    required this.isUnlocked,
    this.unlockedAt,
  });

  final String code;
  final String title;
  final String description;
  final String icon;
  final int progress;
  final int target;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  double get progressRatio => target <= 0
      ? (isUnlocked ? 1.0 : 0.0)
      : (progress / target).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [
        code,
        title,
        description,
        icon,
        progress,
        target,
        isUnlocked,
        unlockedAt,
      ];
}

class ProfileStatsEntity extends Equatable {
  const ProfileStatsEntity({
    this.totalStudyDays = 0,
    this.totalLessonsCompleted = 0,
    this.totalCardsReviewed = 0,
    this.totalMistakesFixed = 0,
    this.totalMinutesSpent = 0,
    this.createdCoursesCount = 0,
    this.enrolledCoursesCount = 0,
    this.completedCoursesCount = 0,
    this.averageScorePercent = 0.0,
    this.bookmarkedCoursesCount = 0,
    this.masteredWordsCount = 0,
    this.createdFoldersCount = 0,
    this.createdModulesCount = 0,
  });

  final int totalStudyDays;
  final int totalLessonsCompleted;
  final int totalCardsReviewed;
  final int totalMistakesFixed;
  final int totalMinutesSpent;
  final int createdCoursesCount;
  final int enrolledCoursesCount;
  final int completedCoursesCount;
  final double averageScorePercent;
  final int bookmarkedCoursesCount;
  final int masteredWordsCount;
  final int createdFoldersCount;
  final int createdModulesCount;

  @override
  List<Object?> get props => [
        totalStudyDays,
        totalLessonsCompleted,
        totalCardsReviewed,
        totalMistakesFixed,
        totalMinutesSpent,
        createdCoursesCount,
        enrolledCoursesCount,
        completedCoursesCount,
        averageScorePercent,
        bookmarkedCoursesCount,
        masteredWordsCount,
        createdFoldersCount,
        createdModulesCount,
      ];
}

enum StatsPeriod {
  week('week'),
  month('month'),
  year('year');

  const StatsPeriod(this.apiValue);
  final String apiValue;

  static StatsPeriod fromApiValue(String value) {
    return switch (value) {
      'month' => StatsPeriod.month,
      'year' => StatsPeriod.year,
      _ => StatsPeriod.week,
    };
  }
}

class StatsBarEntity extends Equatable {
  const StatsBarEntity({
    required this.label,
    required this.dateKey,
    this.minutesSpent = 0,
    this.lessonsCompleted = 0,
    this.cardsReviewed = 0,
    this.xpEarned = 0,
  });

  final String label;
  final String dateKey;
  final int minutesSpent;
  final int lessonsCompleted;
  final int cardsReviewed;
  final int xpEarned;

  @override
  List<Object?> get props => [
        label,
        dateKey,
        minutesSpent,
        lessonsCompleted,
        cardsReviewed,
        xpEarned,
      ];
}

class ProfileDetailedStatsEntity extends Equatable {
  const ProfileDetailedStatsEntity({
    required this.period,
    this.totalMinutes = 0,
    this.totalLessons = 0,
    this.completedCoursesCount = 0,
    this.masteredWordsCount = 0,
    this.averageScorePercent = 0.0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.bars = const [],
    this.heatmap = const [],
  });

  final StatsPeriod period;
  final int totalMinutes;
  final int totalLessons;
  final int completedCoursesCount;
  final int masteredWordsCount;
  final double averageScorePercent;
  final int currentStreak;
  final int longestStreak;
  final List<StatsBarEntity> bars;
  final List<HeatmapDayEntity> heatmap;

  @override
  List<Object?> get props => [
        period,
        totalMinutes,
        totalLessons,
        completedCoursesCount,
        masteredWordsCount,
        averageScorePercent,
        currentStreak,
        longestStreak,
        bars,
        heatmap,
      ];
}

class ProfileCourseItemEntity extends Equatable {
  const ProfileCourseItemEntity({
    required this.id,
    required this.title,
    this.coverUrl,
    required this.averageRating,
    required this.reviewsCount,
    required this.lessonsCount,
    required this.priceCoins,
    required this.isPublic,
    required this.isAiGenerated,
    this.progressPercent = 0.0,
  });

  final String id;
  final String title;
  final String? coverUrl;
  final double averageRating;
  final int reviewsCount;
  final int lessonsCount;
  final int priceCoins;
  final bool isPublic;
  final bool isAiGenerated;
  final double progressPercent;

  @override
  List<Object?> get props => [
        id,
        title,
        coverUrl,
        averageRating,
        reviewsCount,
        lessonsCount,
        priceCoins,
        isPublic,
        isAiGenerated,
        progressPercent,
      ];
}

class ProfileDashboardEntity extends Equatable {
  const ProfileDashboardEntity({
    required this.id,
    required this.username,
    required this.displayName,
    this.email,
    required this.bio,
    this.avatarUrl,
    this.isGuest = false,
    required this.coinsBalance,
    required this.levelInfo,
    required this.currentStreak,
    required this.longestStreak,
    this.lastStudyDate,
    this.pendingMistakesCount = 0,
    required this.preferredLang,
    required this.reminderEnabled,
    required this.reminderTime,
    required this.stats,
    this.achievements = const [],
    this.heatmap = const [],
    this.createdCourses = const [],
    this.enrolledCourses = const [],
  });

  final String id;
  final String username;
  final String displayName;
  final String? email;
  final String bio;
  final String? avatarUrl;
  final bool isGuest;
  final int coinsBalance;
  final LevelProgressEntity levelInfo;
  final int currentStreak;
  final int longestStreak;
  final String? lastStudyDate;
  final int pendingMistakesCount;
  final String preferredLang;
  final bool reminderEnabled;
  final String reminderTime;
  final ProfileStatsEntity stats;
  final List<AchievementEntity> achievements;
  final List<HeatmapDayEntity> heatmap;
  final List<ProfileCourseItemEntity> createdCourses;
  final List<ProfileCourseItemEntity> enrolledCourses;

  ProfileDashboardEntity copyWith({
    String? username,
    String? displayName,
    String? bio,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    int? coinsBalance,
    String? email,
    bool clearEmail = false,
    bool? isGuest,
  }) {
    return ProfileDashboardEntity(
      id: id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      email: clearEmail ? null : (email ?? this.email),
      bio: bio ?? this.bio,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      isGuest: isGuest ?? this.isGuest,
      coinsBalance: coinsBalance ?? this.coinsBalance,
      levelInfo: levelInfo,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastStudyDate: lastStudyDate,
      pendingMistakesCount: pendingMistakesCount,
      preferredLang: preferredLang,
      reminderEnabled: reminderEnabled,
      reminderTime: reminderTime,
      stats: stats,
      achievements: achievements,
      heatmap: heatmap,
      createdCourses: createdCourses,
      enrolledCourses: enrolledCourses,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        displayName,
        email,
        bio,
        avatarUrl,
        isGuest,
        coinsBalance,
        levelInfo,
        currentStreak,
        longestStreak,
        lastStudyDate,
        pendingMistakesCount,
        preferredLang,
        reminderEnabled,
        reminderTime,
        stats,
        achievements,
        heatmap,
        createdCourses,
        enrolledCourses,
      ];
}

enum CoinPackId {
  pack100('pack_100'),
  pack300('pack_300'),
  pack600('pack_600'),
  pack1200('pack_1200'),
  pack2500('pack_2500'),
  small100('small_100'),
  medium300('medium_300'),
  large1000('large_1000'),
  custom('custom');

  const CoinPackId(this.apiValue);
  final String apiValue;

  static CoinPackId fromApiValue(String value) {
    for (final pack in CoinPackId.values) {
      if (pack.apiValue == value) return pack;
    }
    return CoinPackId.pack100;
  }
}

class CoinPackEntity extends Equatable {
  const CoinPackEntity({
    required this.packId,
    required this.coins,
    required this.priceKzt,
    required this.subtitle,
    this.bonusBadge,
    this.isPopular = false,
  });

  final String packId;
  final int coins;
  final int priceKzt;
  final String subtitle;
  final String? bonusBadge;
  final bool isPopular;

  @override
  List<Object?> get props => [
        packId,
        coins,
        priceKzt,
        subtitle,
        bonusBadge,
        isPopular,
      ];
}

class CoinTransactionEntity extends Equatable {
  const CoinTransactionEntity({
    required this.id,
    required this.amount,
    required this.txType,
    required this.description,
    required this.createdAt,
  });

  final String id;
  final int amount;
  final String txType;
  final String description;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, amount, txType, description, createdAt];
}

class WalletEntity extends Equatable {
  const WalletEntity({
    required this.coinsBalance,
    this.addedCoins = 0,
    required this.aiCourseCostCoins,
    this.disclaimer = '',
    this.packs = const [],
    this.recentTransactions = const [],
  });

  final int coinsBalance;
  final int addedCoins;
  final int aiCourseCostCoins;
  final String disclaimer;
  final List<CoinPackEntity> packs;
  final List<CoinTransactionEntity> recentTransactions;

  @override
  List<Object?> get props => [
        coinsBalance,
        addedCoins,
        aiCourseCostCoins,
        disclaimer,
        packs,
        recentTransactions,
      ];
}
