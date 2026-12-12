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

class ProfileStatsEntity extends Equatable {
  const ProfileStatsEntity({
    this.totalStudyDays = 0,
    this.totalLessonsCompleted = 0,
    this.totalCardsReviewed = 0,
    this.totalMistakesFixed = 0,
    this.totalMinutesSpent = 0,
    this.createdCoursesCount = 0,
    this.enrolledCoursesCount = 0,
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
        createdFoldersCount,
        createdModulesCount,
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
  final List<HeatmapDayEntity> heatmap;
  final List<ProfileCourseItemEntity> createdCourses;
  final List<ProfileCourseItemEntity> enrolledCourses;

  ProfileDashboardEntity copyWith({
    String? displayName,
    String? bio,
    String? avatarUrl,
    int? coinsBalance,
  }) {
    return ProfileDashboardEntity(
      id: id,
      username: username,
      displayName: displayName ?? this.displayName,
      email: email,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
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
        heatmap,
        createdCourses,
        enrolledCourses,
      ];
}

enum CoinPackId {
  small100('small_100'),
  medium300('medium_300'),
  large1000('large_1000'),
  custom('custom');

  const CoinPackId(this.apiValue);
  final String apiValue;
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
    this.recentTransactions = const [],
  });

  final int coinsBalance;
  final int addedCoins;
  final int aiCourseCostCoins;
  final List<CoinTransactionEntity> recentTransactions;

  @override
  List<Object?> get props => [
        coinsBalance,
        addedCoins,
        aiCourseCostCoins,
        recentTransactions,
      ];
}
