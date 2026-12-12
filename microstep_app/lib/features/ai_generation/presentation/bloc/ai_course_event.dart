import 'dart:typed_data';

import 'package:equatable/equatable.dart';

sealed class AiCourseEvent extends Equatable {
  const AiCourseEvent();

  @override
  List<Object?> get props => const [];
}

final class AiCourseConfigRequested extends AiCourseEvent {
  const AiCourseConfigRequested();
}

final class AiCourseGenerationRequested extends AiCourseEvent {
  const AiCourseGenerationRequested({
    required this.topic,
    required this.coinsBalance,
    this.category = 'General',
    this.difficulty = 'beginner',
    this.language = 'ru',
    this.lessonsCount = 5,
    this.learningGoals = const [],
    this.extraPrompt = '',
    this.fileBytes,
    this.fileName,
  });

  final String topic;

  /// Current wallet balance — used to block the request before hitting the
  /// network when the user cannot afford the generation.
  final int coinsBalance;
  final String category;
  final String difficulty;
  final String language;
  final int lessonsCount;
  final List<String> learningGoals;
  final String extraPrompt;
  final Uint8List? fileBytes;
  final String? fileName;

  @override
  List<Object?> get props => [
        topic,
        coinsBalance,
        category,
        difficulty,
        language,
        lessonsCount,
        learningGoals,
        extraPrompt,
        fileBytes,
        fileName,
      ];
}

/// Internal timer tick that advances the fake progress bar while waiting for
/// the LLM response.
final class AiCourseProgressTicked extends AiCourseEvent {
  const AiCourseProgressTicked();
}

/// Retries only the "save generated course" step (coins are already charged).
final class AiCourseSaveRetryRequested extends AiCourseEvent {
  const AiCourseSaveRetryRequested();
}

final class AiCourseErrorDismissed extends AiCourseEvent {
  const AiCourseErrorDismissed();
}