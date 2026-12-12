import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/quizlet_entities.dart';
import '../repositories/quizlet_repository.dart';

final class GetFoldersQuery extends Equatable {
  const GetFoldersQuery({this.tab = 'my', this.query});

  final String tab;
  final String? query;

  @override
  List<Object?> get props => [tab, query];
}

class GetFoldersUseCase
    implements UseCase<List<FolderEntity>, GetFoldersQuery> {
  const GetFoldersUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<List<FolderEntity>>> call(GetFoldersQuery params) =>
      _repository.getFolders(tab: params.tab, query: params.query);
}

class GetModuleDetailUseCase implements UseCase<ModuleDetailEntity, String> {
  const GetModuleDetailUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<ModuleDetailEntity>> call(String moduleId) =>
      _repository.getModuleDetail(moduleId);
}

class SubmitQuizletSessionUseCase
    implements UseCase<QuizletSessionResultEntity, QuizletSessionSubmitParams> {
  const SubmitQuizletSessionUseCase(this._repository);
  final QuizletRepository _repository;

  @override
  Future<Result<QuizletSessionResultEntity>> call(
    QuizletSessionSubmitParams params,
  ) =>
      _repository.submitStudySession(params);
}
