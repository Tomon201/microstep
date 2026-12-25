import 'package:equatable/equatable.dart';

/// Pure Domain Entity representing the signed-in Microstep user (`UserSummaryResponse`).
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.username,
    required this.displayName,
    this.email,
    this.bio = '',
    this.avatarUrl,
    this.isGuest = false,
    this.xpTotal = 0,
    required this.coinsBalance,
    required this.currentStreak,
    required this.longestStreak,
    this.lastStudyDate,
    this.lastActiveType,
    this.lastActiveId,
    required this.preferredLang,
    required this.reminderEnabled,
    required this.reminderTime,
    required this.createdAt,
  });

  final String id;
  final String username;
  final String displayName;
  final String? email;
  final String bio;
  final String? avatarUrl;
  final bool isGuest;
  final int xpTotal;
  final int coinsBalance;
  final int currentStreak;
  final int longestStreak;
  final String? lastStudyDate;
  final String? lastActiveType;
  final String? lastActiveId;
  final String preferredLang;
  final bool reminderEnabled;
  final String reminderTime;
  final DateTime createdAt;

  UserEntity copyWith({
    String? username,
    String? displayName,
    String? email,
    String? bio,
    String? avatarUrl,
    bool? isGuest,
    int? xpTotal,
    int? coinsBalance,
    int? currentStreak,
    int? longestStreak,
    String? lastStudyDate,
    String? lastActiveType,
    String? lastActiveId,
    String? preferredLang,
    bool? reminderEnabled,
    String? reminderTime,
  }) {
    return UserEntity(
      id: id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isGuest: isGuest ?? this.isGuest,
      xpTotal: xpTotal ?? this.xpTotal,
      coinsBalance: coinsBalance ?? this.coinsBalance,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      lastActiveType: lastActiveType ?? this.lastActiveType,
      lastActiveId: lastActiveId ?? this.lastActiveId,
      preferredLang: preferredLang ?? this.preferredLang,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt,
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
        xpTotal,
        coinsBalance,
        currentStreak,
        longestStreak,
        lastStudyDate,
        lastActiveType,
        lastActiveId,
        preferredLang,
        reminderEnabled,
        reminderTime,
        createdAt,
      ];
}
