import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/batch.dart';

/// Abstract repository for sync operations
abstract class SyncRepository {
  /// Trigger sync for all pending batches
  Future<Either<Failure, Unit>> triggerSync();

  /// Retry sync for a specific batch
  Future<Either<Failure, Unit>> retryBatch(String batchId);

  /// Get pending batches
  Future<Either<Failure, List<Batch>>> getPendingBatches();

  /// Upload a batch
  Future<Either<Failure, Unit>> uploadBatch(Batch batch);

  /// Check if network is available
  Future<Either<Failure, bool>> checkNetworkAvailability();

  /// Listen to connectivity changes
  Stream<bool> get connectivityStream;
}
