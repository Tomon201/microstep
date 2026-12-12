import 'dart:typed_data';

import 'package:equatable/equatable.dart';

enum MediaUploadFolder {
  avatars('avatars'),
  courseCovers('course_covers'),
  lessonImages('lesson_images'),
  quizImages('quiz_images'),
  flashcards('flashcards'),
  general('general');

  const MediaUploadFolder(this.apiValue);
  final String apiValue;
}

class MediaUploadResultEntity extends Equatable {
  const MediaUploadResultEntity({
    required this.url,
    required this.provider,
    required this.folder,
  });

  final String url;
  final String provider;
  final String folder;

  @override
  List<Object?> get props => [url, provider, folder];
}

final class UploadMediaParams extends Equatable {
  const UploadMediaParams({
    required this.fileBytes,
    required this.fileName,
    this.folder = MediaUploadFolder.courseCovers,
  });

  final Uint8List fileBytes;
  final String fileName;
  final MediaUploadFolder folder;

  @override
  List<Object?> get props => [fileBytes, fileName, folder];
}

class OfflineSyncResultEntity extends Equatable {
  const OfflineSyncResultEntity({
    this.syncedLessons = 0,
    this.syncedFavorites = 0,
    this.syncedTermStatuses = 0,
    this.syncedResolvedMistakes = 0,
    this.syncedQuizletSessions = 0,
    this.xpAwarded = 0,
    this.newXpTotal = 0,
    this.level = 1,
    this.coinsAwarded = 0,
    this.newCoinsBalance = 0,
    this.currentStreak = 0,
  });

  final int syncedLessons;
  final int syncedFavorites;
  final int syncedTermStatuses;
  final int syncedResolvedMistakes;
  final int syncedQuizletSessions;
  final int xpAwarded;
  final int newXpTotal;
  final int level;
  final int coinsAwarded;
  final int newCoinsBalance;
  final int currentStreak;

  int get totalSyncedOperations =>
      syncedLessons +
      syncedFavorites +
      syncedTermStatuses +
      syncedResolvedMistakes +
      syncedQuizletSessions;

  @override
  List<Object?> get props => [
        syncedLessons,
        syncedFavorites,
        syncedTermStatuses,
        syncedResolvedMistakes,
        syncedQuizletSessions,
        xpAwarded,
        newXpTotal,
        level,
        coinsAwarded,
        newCoinsBalance,
        currentStreak,
      ];
}
