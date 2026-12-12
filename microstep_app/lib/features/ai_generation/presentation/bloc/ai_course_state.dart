import 'package:equatable/equatable.dart';

import '../../../courses/domain/entities/course_entities.dart';
import '../../domain/entities/ai_course_entities.dart';

enum AiCourseStatus {
  idle,
  generating, // Stepwise indicator: «Составляем план…» → «Пишем уроки 1–5…» → «Готово»
  previewReady, // Preview & edit before saving (Plan v9)
  publishing,
  published,
  error,
}

final class AiCourseState extends Equatable {
  const AiCourseState({
    this.status = AiCourseStatus.idle,
    this.config = const AiGenerationConfigEntity(costCoins: 50),
    this.currentStepIndex = 0,
    this.draft,
    this.isPublic = false,
    this.coinsCharged = 0,
    this.remainingCoinsBalance,
    this.publishedCourse,
    this.errorMessage,
  });

  final AiCourseStatus status;
  final AiGenerationConfigEntity config;
  final int currentStepIndex;
  final AiGeneratedCourseDraftEntity? draft;
  final bool isPublic;
  final int coinsCharged;
  final int? remainingCoinsBalance;
  final CourseDetailEntity? publishedCourse;
  final String? errorMessage;

  String get currentStepLabel {
    if (config.statusSteps.isEmpty) return 'Составляем план…';
    final idx = currentStepIndex.clamp(0, config.statusSteps.length - 1);
    return config.statusSteps[idx];
  }

  AiCourseState copyWith({
    AiCourseStatus? status,
    AiGenerationConfigEntity? config,
    int? currentStepIndex,
    AiGeneratedCourseDraftEntity? draft,
    bool? isPublic,
    int? coinsCharged,
    int? remainingCoinsBalance,
    CourseDetailEntity? publishedCourse,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AiCourseState(
      status: status ?? this.status,
      config: config ?? this.config,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      draft: draft ?? this.draft,
      isPublic: isPublic ?? this.isPublic,
      coinsCharged: coinsCharged ?? this.coinsCharged,
      remainingCoinsBalance:
          remainingCoinsBalance ?? this.remainingCoinsBalance,
      publishedCourse: publishedCourse ?? this.publishedCourse,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        config,
        currentStepIndex,
        draft,
        isPublic,
        coinsCharged,
        remainingCoinsBalance,
        publishedCourse,
        errorMessage,
      ];
}
