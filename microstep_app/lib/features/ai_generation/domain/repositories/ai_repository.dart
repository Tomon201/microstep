import '../../../../core/errors/failures.dart';
import '../entities/ai_course_entities.dart';

abstract interface class AiRepository {
  Future<Result<AiGenerationConfigEntity>> getAiConfig();

  Future<Result<AiCourseGenerateResultEntity>> generateCourse(
    AiCourseGenerateParams params,
  );
}
