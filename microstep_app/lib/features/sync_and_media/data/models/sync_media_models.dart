import '../../domain/entities/sync_media_entities.dart';

class MediaUploadResultModel extends MediaUploadResultEntity {
  const MediaUploadResultModel({
    required super.url,
    required super.provider,
    required super.folder,
  });

  factory MediaUploadResultModel.fromJson(Map<String, dynamic> json) {
    return MediaUploadResultModel(
      url: (json['url'] as String?) ?? '',
      provider: (json['provider'] as String?) ?? 'cloudinary',
      folder: (json['folder'] as String?) ?? 'course_covers',
    );
  }
}

class OfflineSyncResultModel extends OfflineSyncResultEntity {
  const OfflineSyncResultModel({
    super.syncedLessons,
    super.syncedFavorites,
    super.syncedTermStatuses,
    super.syncedResolvedMistakes,
    super.syncedQuizletSessions,
    super.xpAwarded,
    super.newXpTotal,
    super.level,
    super.coinsAwarded,
    super.newCoinsBalance,
    super.currentStreak,
  });

  factory OfflineSyncResultModel.fromJson(Map<String, dynamic> json) {
    return OfflineSyncResultModel(
      syncedLessons: (json['synced_lessons'] as num?)?.toInt() ?? 0,
      syncedFavorites: (json['synced_favorites'] as num?)?.toInt() ?? 0,
      syncedTermStatuses:
          (json['synced_term_statuses'] as num?)?.toInt() ?? 0,
      syncedResolvedMistakes:
          (json['synced_resolved_mistakes'] as num?)?.toInt() ?? 0,
      syncedQuizletSessions:
          (json['synced_quizlet_sessions'] as num?)?.toInt() ?? 0,
      xpAwarded: (json['xp_awarded'] as num?)?.toInt() ?? 0,
      newXpTotal: (json['new_xp_total'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      coinsAwarded: (json['coins_awarded'] as num?)?.toInt() ?? 0,
      newCoinsBalance: (json['new_coins_balance'] as num?)?.toInt() ?? 0,
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
    );
  }
}
