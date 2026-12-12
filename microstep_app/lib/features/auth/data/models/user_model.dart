import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.username,
    required super.displayName,
    super.email,
    super.bio,
    super.avatarUrl,
    super.isGuest,
    super.xpTotal,
    required super.coinsBalance,
    required super.currentStreak,
    required super.longestStreak,
    super.lastStudyDate,
    super.lastActiveType,
    super.lastActiveId,
    required super.preferredLang,
    required super.reminderEnabled,
    required super.reminderTime,
    required super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      username: json['username'] as String,
      displayName: (json['display_name'] as String?) ??
          (json['username'] as String? ?? 'User'),
      email: json['email'] as String?,
      bio: (json['bio'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
      isGuest: (json['is_guest'] as bool?) ?? false,
      xpTotal: (json['xp_total'] as num?)?.toInt() ?? 0,
      coinsBalance: (json['coins_balance'] as num?)?.toInt() ?? 0,
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
      lastStudyDate: json['last_study_date'] as String?,
      lastActiveType: json['last_active_type'] as String?,
      lastActiveId: json['last_active_id'] as String?,
      preferredLang: (json['preferred_lang'] as String?) ?? 'ru',
      reminderEnabled: (json['reminder_enabled'] as bool?) ?? true,
      reminderTime: (json['reminder_time'] as String?) ?? '20:00',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'display_name': displayName,
      'email': email,
      'bio': bio,
      'avatar_url': avatarUrl,
      'is_guest': isGuest,
      'xp_total': xpTotal,
      'coins_balance': coinsBalance,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'last_study_date': lastStudyDate,
      'last_active_type': lastActiveType,
      'last_active_id': lastActiveId,
      'preferred_lang': preferredLang,
      'reminder_enabled': reminderEnabled,
      'reminder_time': reminderTime,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
