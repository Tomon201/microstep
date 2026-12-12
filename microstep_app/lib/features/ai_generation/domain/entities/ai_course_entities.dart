import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../courses/domain/entities/lesson_entities.dart';

class AiGenerationConfigEntity extends Equatable {
  const AiGenerationConfigEntity({
    required this.costCoins,
    this.defaultLessonsCount = 5,
    this.supportedDifficulties = const ['beginner', 'intermediate', 'advanced'],
    this.supportedLanguages = const ['ru', 'kk', 'en'],
    this.learningGoals = const [
      'understand_topic',
      'practice',
      'exam_prep',
      'vocabulary',
    ],
    this.minLessonsCount = 3,
    this.maxLessonsCount = 10,
  });

  final int costCoins;
  final int defaultLessonsCount;
  final List<String> supportedDifficulties;
  final List<String> supportedLanguages;
  final List<String> learningGoals;
  final int minLessonsCount;
  final int maxLessonsCount;

  @override
  List<Object?> get props => [
        costCoins,
        defaultLessonsCount,
        supportedDifficulties,
        supportedLanguages,
        learningGoals,
        minLessonsCount,
        maxLessonsCount,
      ];
}

class AiGeneratedCourseDraftEntity extends Equatable {
  const AiGeneratedCourseDraftEntity({
    required this.title,
    required this.description,
    this.category = 'AI Course',
    this.tags = const [],
    this.difficulty = 'beginner',
    required this.lessons,
  });

  final String title;
  final String description;
  final String category;
  final List<String> tags;
  final String difficulty;
  final List<LessonDraftInput> lessons;

  AiGeneratedCourseDraftEntity copyWith({
    String? title,
    String? description,
    String? category,
    List<String>? tags,
    String? difficulty,
    List<LessonDraftInput>? lessons,
  }) {
    return AiGeneratedCourseDraftEntity(
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      difficulty: difficulty ?? this.difficulty,
      lessons: lessons ?? this.lessons,
    );
  }

  @override
  List<Object?> get props => [
        title,
        description,
        category,
        tags,
        difficulty,
        lessons,
      ];
}

class AiCourseGenerateResultEntity extends Equatable {
  const AiCourseGenerateResultEntity({
    required this.draft,
    this.savedCourseId,
    required this.coinsCharged,
    required this.remainingCoinsBalance,
    this.generationSteps = const [],
    this.usedFallback = false,
  });

  final AiGeneratedCourseDraftEntity draft;
  final String? savedCourseId;
  final int coinsCharged;
  final int remainingCoinsBalance;
  final List<String> generationSteps;
  final bool usedFallback;

  @override
  List<Object?> get props => [
        draft,
        savedCourseId,
        coinsCharged,
        remainingCoinsBalance,
        generationSteps,
        usedFallback,
      ];
}

final class AiCourseGenerateParams extends Equatable {
  const AiCourseGenerateParams({
    required this.topic,
    this.difficulty = 'beginner',
    this.language = 'ru',
    this.lessonsCount = 5,
    this.learningGoals = const [],
    this.extraPrompt = '',
    this.sourceNotes = '',
    this.fileBytes,
    this.fileName,
    this.saveImmediately = false,
    this.isPublic = false,
  });

  final String topic;
  final String difficulty;
  final String language;
  final int lessonsCount;
  final List<String> learningGoals;
  final String extraPrompt;
  final String sourceNotes;
  final Uint8List? fileBytes;
  final String? fileName;
  final bool saveImmediately;
  final bool isPublic;

  bool get hasAttachedFile =>
      fileBytes != null && fileBytes!.isNotEmpty && fileName != null;

  @override
  List<Object?> get props => [
        topic,
        difficulty,
        language,
        lessonsCount,
        learningGoals,
        extraPrompt,
        sourceNotes,
        fileBytes,
        fileName,
        saveImmediately,
        isPublic,
      ];
}
