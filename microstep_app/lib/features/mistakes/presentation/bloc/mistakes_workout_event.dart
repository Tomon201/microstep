import 'package:equatable/equatable.dart';

sealed class MistakesWorkoutEvent extends Equatable {
  const MistakesWorkoutEvent();

  @override
  List<Object?> get props => const [];
}

final class MistakesWorkoutRequested extends MistakesWorkoutEvent {
  const MistakesWorkoutRequested({this.limit = 15});
  final int limit;

  @override
  List<Object?> get props => [limit];
}

final class MistakeAnswerSubmitted extends MistakesWorkoutEvent {
  const MistakeAnswerSubmitted(this.answer);
  final String answer;

  @override
  List<Object?> get props => [answer];
}

final class MistakeSelfEvaluated extends MistakesWorkoutEvent {
  const MistakeSelfEvaluated({
    required this.isCorrect,
    this.userAnswer = '',
  });

  final bool isCorrect;
  final String userAnswer;

  @override
  List<Object?> get props => [isCorrect, userAnswer];
}

final class MistakeNextItemPressed extends MistakesWorkoutEvent {
  const MistakeNextItemPressed();
}
