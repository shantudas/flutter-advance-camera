import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/batch_repository.dart';

/// Parameters for DeleteBatch use case
class DeleteBatchParams extends Equatable {
  final String batchId;

  const DeleteBatchParams(this.batchId);

  @override
  List<Object> get props => [batchId];
}

/// Use case for deleting a batch
@lazySingleton
class DeleteBatch implements UseCase<Unit, DeleteBatchParams> {
  final BatchRepository repository;

  DeleteBatch(this.repository);

  @override
  Future<Either<Failure, Unit>> call(DeleteBatchParams params) async {
    return await repository.deleteBatch(params.batchId);
  }
}
