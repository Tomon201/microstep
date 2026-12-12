import '../../../../core/errors/failures.dart';
import '../../domain/entities/ai_course_entities.dart';
import '../../domain/repositories/ai_repository.dart';
import '../datasources/ai_remote_data_source.dart';

final class AiRepositoryImpl implements AiRepository {
  const AiRepositoryImpl(this._remote);

  final AiRemoteDataSource _remote;

  @override
  Future<Result<AiGenerationConfigEntity>> getAiConfig() async {
    try {
      final config = await _remote.getAiConfig();
      return Success(config);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }

  @override
  Future<Result<AiCourseGenerateResultEntity>> generateCourse(
    AiCourseGenerateParams params,
  ) async {
    try {
      final res = await _remote.generateCourse(params);
      return Success(res);
    } catch (e) {
      return Err(Failure.fromException(e));
    }
  }
}
