import '../../../../core/errors/failures.dart';
import '../entities/mistake_entities.dart';

abstract interface class MistakesRepository {
  Stream<int> get pendingMistakesCountStream;

  Future<Result<MistakesWorkoutQueueEntity>> getMistakesQueue({int limit = 15});

  Future<Result<MistakesSessionCompleteResultEntity>> completeMistakesSession({
    required List<String> resolvedMistakeIds,
    required List<String> stillWrongMistakeIds,
    required int durationSeconds,
  });
}
