import 'package:dio/dio.dart';

import 'dart:convert';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/ai_course_entities.dart';
import '../models/ai_course_models.dart';

abstract interface class AiRemoteDataSource {
  Future<AiGenerationConfigModel> getAiConfig();

  Future<AiCourseGenerateResultModel> generateCourse(
    AiCourseGenerateParams params,
  );
}

final class AiRemoteDataSourceImpl implements AiRemoteDataSource {
  const AiRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  static final Options _aiOptions = Options(
    sendTimeout: AppConfig.aiGenerationTimeout,
    receiveTimeout: AppConfig.aiGenerationTimeout,
  );

  @override
  Future<AiGenerationConfigModel> getAiConfig() async {
    final json = await _dioClient.get<Map<String, dynamic>>(
      ApiEndpoints.aiConfig,
    );
    return AiGenerationConfigModel.fromJson(json);
  }

  @override
  Future<AiCourseGenerateResultModel> generateCourse(
    AiCourseGenerateParams params,
  ) async {
    if (params.hasAttachedFile) {
      final formData = FormData.fromMap({
        'topic': params.topic.trim(),
        'difficulty': params.difficulty,
        'language': params.language,
        'lessons_count': params.lessonsCount,
        'learning_goals': jsonEncode(params.learningGoals),
        'extra_prompt': params.extraPrompt.trim(),
        'save_immediately': params.saveImmediately,
        'is_public': params.isPublic,
        'file': MultipartFile.fromBytes(
          params.fileBytes!,
          filename: params.fileName,
        ),
      });
      final json = await _dioClient.post<Map<String, dynamic>>(
        ApiEndpoints.aiGenerateCourseFromFile,
        data: formData,
        options: _aiOptions,
      );
      return AiCourseGenerateResultModel.fromJson(json);
    }

    final json = await _dioClient.post<Map<String, dynamic>>(
      ApiEndpoints.aiGenerateCourse,
      data: {
        'topic': params.topic.trim(),
        'difficulty': params.difficulty,
        'language': params.language,
        'lessons_count': params.lessonsCount,
        'learning_goals': params.learningGoals,
        'extra_prompt': params.extraPrompt.trim(),
        'source_notes': params.sourceNotes.trim(),
        'save_immediately': params.saveImmediately,
        'is_public': params.isPublic,
      },
      options: _aiOptions,
    );
    return AiCourseGenerateResultModel.fromJson(json);
  }
}
