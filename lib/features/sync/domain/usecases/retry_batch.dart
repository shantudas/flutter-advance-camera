import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/sync_repository.dart';

/// Parameters for RetryBatch use case
class RetryBatchParams extends Equatable {
  final String batchId;

  const RetryBatchParams(this.batchId);

  @override
  List<Object> get props => [batchId];
}

/// Use case for manually retrying a batch upload
@lazySingleton
class RetryBatch implements UseCase<Unit, RetryBatchParams> {
  final SyncRepository repository;

  RetryBatch(this.repository);

  @override
  Future<Either<Failure, Unit>> call(RetryBatchParams params) async {
    return await repository.retryBatch(params.batchId);
  }
}
