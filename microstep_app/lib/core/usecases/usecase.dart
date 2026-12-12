import 'package:equatable/equatable.dart';

import '../errors/failures.dart';

/// Base contract for Clean Architecture Domain UseCases.
abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

/// Parameter placeholder for UseCases that take no input arguments.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => const [];
}
