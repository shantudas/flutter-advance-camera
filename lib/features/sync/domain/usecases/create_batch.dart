import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/batch_repository.dart';
import '../entities/batch.dart';

/// Parameters for CreateBatch use case
class CreateBatchParams extends Equatable {
  final String name;

  const CreateBatchParams(this.name);

  @override
  List<Object> get props => [name];
}

/// Use case for creating a new batch
@lazySingleton
class CreateBatch implements UseCase<Batch, CreateBatchParams> {
  final BatchRepository repository;

  CreateBatch(this.repository);

  @override
  Future<Either<Failure, Batch>> call(CreateBatchParams params) async {
    return await repository.createBatch(params.name);
  }
}
