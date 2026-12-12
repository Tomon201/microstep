import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/ai_course_entities.dart';
import '../repositories/ai_repository.dart';

class GetAiConfigUseCase
    implements UseCase<AiGenerationConfigEntity, NoParams> {
  const GetAiConfigUseCase(this._repository);
  final AiRepository _repository;

  @override
  Future<Result<AiGenerationConfigEntity>> call(NoParams params) =>
      _repository.getAiConfig();
}

class GenerateAiCourseUseCase
    implements UseCase<AiCourseGenerateResultEntity, AiCourseGenerateParams> {
  const GenerateAiCourseUseCase(this._repository);
  final AiRepository _repository;

  @override
  Future<Result<AiCourseGenerateResultEntity>> call(
    AiCourseGenerateParams params,
  ) =>
      _repository.generateCourse(params);
}
