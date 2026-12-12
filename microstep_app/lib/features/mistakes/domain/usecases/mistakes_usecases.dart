import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/mistake_entities.dart';
import '../repositories/mistakes_repository.dart';

class GetMistakesQueueUseCase
    implements UseCase<MistakesWorkoutQueueEntity, int> {
  const GetMistakesQueueUseCase(this._repository);
  final MistakesRepository _repository;

  @override
  Future<Result<MistakesWorkoutQueueEntity>> call(int limit) =>
      _repository.getMistakesQueue(limit: limit);
}

final class CompleteMistakesSessionParams extends Equatable {
  const CompleteMistakesSessionParams({
    required this.resolvedMistakeIds,
    required this.stillWrongMistakeIds,
    required this.durationSeconds,
  });

  final List<String> resolvedMistakeIds;
  final List<String> stillWrongMistakeIds;
  final int durationSeconds;

  @override
  List<Object?> get props => [
        resolvedMistakeIds,
        stillWrongMistakeIds,
        durationSeconds,
      ];
}

class CompleteMistakesSessionUseCase
    implements
        UseCase<
          MistakesSessionCompleteResultEntity,
          CompleteMistakesSessionParams
        > {
  const CompleteMistakesSessionUseCase(this._repository);
  final MistakesRepository _repository;

  @override
  Future<Result<MistakesSessionCompleteResultEntity>> call(
    CompleteMistakesSessionParams params,
  ) =>
      _repository.completeMistakesSession(
        resolvedMistakeIds: params.resolvedMistakeIds,
        stillWrongMistakeIds: params.stillWrongMistakeIds,
        durationSeconds: params.durationSeconds,
      );
}
