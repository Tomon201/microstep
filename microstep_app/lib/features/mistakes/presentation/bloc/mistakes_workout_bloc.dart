import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/mistakes_usecases.dart';
import 'mistakes_workout_event.dart';
import 'mistakes_workout_state.dart';

class MistakesWorkoutBloc
    extends Bloc<MistakesWorkoutEvent, MistakesWorkoutState> {
  MistakesWorkoutBloc({
    required GetMistakesQueueUseCase getMistakesQueue,
    required CompleteMistakesSessionUseCase completeSession,
  })  : _getQueue = getMistakesQueue,
        _completeSession = completeSession,
        super(const MistakesWorkoutLoading()) {
    on<MistakesWorkoutRequested>(_onRequested);
    on<MistakeAnswerSubmitted>(_onAnswerSubmitted);
    on<MistakeSelfEvaluated>(_onSelfEvaluated);
    on<MistakeNextItemPressed>(_onNextPressed);
  }

  final GetMistakesQueueUseCase _getQueue;
  final CompleteMistakesSessionUseCase _completeSession;
  DateTime _startedAt = DateTime.now();

  Future<void> _onRequested(
    MistakesWorkoutRequested event,
    Emitter<MistakesWorkoutState> emit,
  ) async {
    emit(const MistakesWorkoutLoading());
    final res = await _getQueue(event.limit);
    res.fold(
      onFailure: (failure) => emit(MistakesWorkoutError(failure.message)),
      onSuccess: (queue) {
        if (queue.items.isEmpty) {
          emit(const MistakesWorkoutEmpty());
        } else {
          _startedAt = DateTime.now();
          emit(MistakesWorkoutActive(queue: queue));
        }
      },
    );
  }

  void _onAnswerSubmitted(
    MistakeAnswerSubmitted event,
    Emitter<MistakesWorkoutState> emit,
  ) {
    final current = state;
    if (current is! MistakesWorkoutActive || current.isAnswerChecked) return;
    final item = current.currentMistake;
    if (item == null) return;

    final isCorrect = item.checkAnswer(event.answer);
    emit(
      current.copyWith(
        isAnswerChecked: true,
        isLastCorrect: isCorrect,
        resolvedIds:
            isCorrect ? [...current.resolvedIds, item.id] : current.resolvedIds,
        stillWrongIds: isCorrect
            ? current.stillWrongIds
            : [...current.stillWrongIds, item.id],
      ),
    );
  }

  void _onSelfEvaluated(
    MistakeSelfEvaluated event,
    Emitter<MistakesWorkoutState> emit,
  ) {
    final current = state;
    if (current is! MistakesWorkoutActive || current.isAnswerChecked) return;
    final item = current.currentMistake;
    if (item == null) return;

    emit(
      current.copyWith(
        isAnswerChecked: true,
        isLastCorrect: event.isCorrect,
        resolvedIds: event.isCorrect
            ? [...current.resolvedIds, item.id]
            : current.resolvedIds,
        stillWrongIds: event.isCorrect
            ? current.stillWrongIds
            : [...current.stillWrongIds, item.id],
      ),
    );
  }

  Future<void> _onNextPressed(
    MistakeNextItemPressed event,
    Emitter<MistakesWorkoutState> emit,
  ) async {
    final current = state;
    if (current is! MistakesWorkoutActive || current.isSubmitting) return;

    if (!current.isLastItem) {
      emit(
        current.copyWith(
          currentIndex: current.currentIndex + 1,
          isAnswerChecked: false,
          clearFeedback: true,
        ),
      );
      return;
    }

    emit(current.copyWith(isSubmitting: true));
    final duration = DateTime.now()
        .difference(_startedAt)
        .inSeconds
        .clamp(1, 3600);

    final res = await _completeSession(
      CompleteMistakesSessionParams(
        resolvedMistakeIds: current.resolvedIds,
        stillWrongMistakeIds: current.stillWrongIds,
        durationSeconds: duration,
      ),
    );

    res.fold(
      onFailure: (failure) => emit(MistakesWorkoutError(failure.message)),
      onSuccess: (summary) => emit(MistakesWorkoutCompleted(summary)),
    );
  }
}
