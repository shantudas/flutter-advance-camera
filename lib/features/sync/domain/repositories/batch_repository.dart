import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/batch.dart';
import '../entities/image_record.dart';

/// Abstract repository for batch management operations
abstract class BatchRepository {
  /// Get all batches
  Stream<Either<Failure, List<Batch>>> getAllBatches();

  /// Get batch by ID
  Future<Either<Failure, Batch>> getBatchById(String id);

  /// Create a new batch
  Future<Either<Failure, Batch>> createBatch(String name);

  /// Add image to batch
  Future<Either<Failure, Unit>> addImageToBatch(
    String batchId,
    ImageRecord image,
  );

  /// Finalize batch (set status to pending)
  Future<Either<Failure, Unit>> finalizeBatch(String batchId);

  /// Delete batch and its images
  Future<Either<Failure, Unit>> deleteBatch(String batchId);

  /// Get images for a batch
  Future<Either<Failure, List<ImageRecord>>> getImagesForBatch(String batchId);

  /// Update batch status
  Future<Either<Failure, Unit>> updateBatchStatus(
    String batchId,
    BatchStatus status,
  );

  /// Get active batch (if any)
  Future<Either<Failure, Batch?>> getActiveBatch();
}
