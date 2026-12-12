import 'package:equatable/equatable.dart';

import '../../../courses/domain/entities/course_entities.dart';
import '../../domain/entities/ai_course_entities.dart';

enum AiCourseStatus {
  idle,
  generating,
  saving,
  success,
  error,
}

enum AiCourseErrorKind { none, insufficientCoins, generation, save }

final class AiCourseState extends Equatable {
  const AiCourseState({
    this.status = AiCourseStatus.idle,
    this.config = const AiGenerationConfigEntity(costCoins: 50),
    this.progress = 0,
    this.draft,
    this.category = 'General',
    this.coinsCharged = 0,
    this.remainingCoinsBalance,
    this.createdCourse,
    this.errorKind = AiCourseErrorKind.none,
    this.errorMessage,
  });

  final AiCourseStatus status;
  final AiGenerationConfigEntity config;

  /// 0..1, smoothly simulated while the request is in flight.
  final double progress;
  final AiGeneratedCourseDraftEntity? draft;
  final String category;
  final int coinsCharged;
  final int? remainingCoinsBalance;
  final CourseDetailEntity? createdCourse;
  final AiCourseErrorKind errorKind;
  final String? errorMessage;

  bool get isBusy =>
      status == AiCourseStatus.generating || status == AiCourseStatus.saving;

  /// Index (0..3) of the current checklist step shown on the loading card.
  int get currentStepIndex => (progress * 4).floor().clamp(0, 3);

  AiCourseState copyWith({
    AiCourseStatus? status,
    AiGenerationConfigEntity? config,
    double? progress,
    AiGeneratedCourseDraftEntity? draft,
    String? category,
    int? coinsCharged,
    int? remainingCoinsBalance,
    CourseDetailEntity? createdCourse,
    AiCourseErrorKind? errorKind,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AiCourseState(
      status: status ?? this.status,
      config: config ?? this.config,
      progress: progress ?? this.progress,
      draft: draft ?? this.draft,
      category: category ?? this.category,
      coinsCharged: coinsCharged ?? this.coinsCharged,
      remainingCoinsBalance:
          remainingCoinsBalance ?? this.remainingCoinsBalance,
      createdCourse: createdCourse ?? this.createdCourse,
      errorKind: clearError ? AiCourseErrorKind.none : (errorKind ?? this.errorKind),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        config,
        progress,
        draft,
        category,
        coinsCharged,
        remainingCoinsBalance,
        createdCourse,
        errorKind,
        errorMessage,
      ];
}