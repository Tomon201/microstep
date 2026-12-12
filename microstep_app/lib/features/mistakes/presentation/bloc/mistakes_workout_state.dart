import 'package:equatable/equatable.dart';

import '../../domain/entities/mistake_entities.dart';

/// Explicit Loading / Empty («Ошибок нет, отличная работа!») / Error / Active / Completed states.
sealed class MistakesWorkoutState extends Equatable {
  const MistakesWorkoutState();

  @override
  List<Object?> get props => const [];
}

final class MistakesWorkoutLoading extends MistakesWorkoutState {
  const MistakesWorkoutLoading();
}

final class MistakesWorkoutEmpty extends MistakesWorkoutState {
  const MistakesWorkoutEmpty();
}

final class MistakesWorkoutError extends MistakesWorkoutState {
  const MistakesWorkoutError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class MistakesWorkoutActive extends MistakesWorkoutState {
  const MistakesWorkoutActive({
    required this.queue,
    this.currentIndex = 0,
    this.isAnswerChecked = false,
    this.isLastCorrect,
    this.resolvedIds = const [],
    this.stillWrongIds = const [],
    this.isSubmitting = false,
  });

  final MistakesWorkoutQueueEntity queue;
  final int currentIndex;
  final bool isAnswerChecked;
  final bool? isLastCorrect;
  final List<String> resolvedIds;
  final List<String> stillWrongIds;
  final bool isSubmitting;

  MistakeItemEntity? get currentMistake =>
      (currentIndex >= 0 && currentIndex < queue.items.length)
          ? queue.items[currentIndex]
          : null;

  bool get isLastItem => currentIndex >= queue.items.length - 1;

  MistakesWorkoutActive copyWith({
    int? currentIndex,
    bool? isAnswerChecked,
    bool? isLastCorrect,
    bool clearFeedback = false,
    List<String>? resolvedIds,
    List<String>? stillWrongIds,
    bool? isSubmitting,
  }) {
    return MistakesWorkoutActive(
      queue: queue,
      currentIndex: currentIndex ?? this.currentIndex,
      isAnswerChecked: isAnswerChecked ?? this.isAnswerChecked,
      isLastCorrect:
          clearFeedback ? null : (isLastCorrect ?? this.isLastCorrect),
      resolvedIds: resolvedIds ?? this.resolvedIds,
      stillWrongIds: stillWrongIds ?? this.stillWrongIds,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
        queue,
        currentIndex,
        isAnswerChecked,
        isLastCorrect,
        resolvedIds,
        stillWrongIds,
        isSubmitting,
      ];
}

final class MistakesWorkoutCompleted extends MistakesWorkoutState {
  const MistakesWorkoutCompleted(this.result);
  final MistakesSessionCompleteResultEntity result;

  @override
  List<Object?> get props => [result];
}
