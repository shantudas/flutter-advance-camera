import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/batch_repository.dart';
import '../entities/batch.dart';

/// Use case for getting all batches (returns all batches, not filtered)
@lazySingleton
class GetPendingBatches implements UseCase<List<Batch>, NoParams> {
  final BatchRepository repository;

  GetPendingBatches(this.repository);

  @override
  Future<Either<Failure, List<Batch>>> call(NoParams params) async {
    // Listen to the stream and return the first emission
    return repository.getAllBatches().first.then((either) {
      return either; // Return all batches
    });
  }
}
