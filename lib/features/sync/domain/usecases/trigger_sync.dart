import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/sync_repository.dart';

/// Use case for triggering sync of all pending batches
@lazySingleton
class TriggerSync implements UseCase<Unit, NoParams> {
  final SyncRepository repository;

  TriggerSync(this.repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    return await repository.triggerSync();
  }
}
