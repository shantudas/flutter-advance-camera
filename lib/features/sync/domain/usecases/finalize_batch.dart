import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/batch_repository.dart';

/// Parameters for FinalizeBatch use case
class FinalizeBatchParams extends Equatable {
  final String batchId;

  const FinalizeBatchParams(this.batchId);

  @override
  List<Object> get props => [batchId];
}

/// Use case for finalizing a batch
@lazySingleton
class FinalizeBatch implements UseCase<Unit, FinalizeBatchParams> {
  final BatchRepository repository;

  FinalizeBatch(this.repository);

  @override
  Future<Either<Failure, Unit>> call(FinalizeBatchParams params) async {
    return await repository.finalizeBatch(params.batchId);
  }
}
