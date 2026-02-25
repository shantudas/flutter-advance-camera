import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../domain/entities/batch.dart';
import '../../domain/entities/image_record.dart';
import '../../domain/repositories/batch_repository.dart';
import '../datasources/batch_local_data_source.dart';
import '../models/image_record_model.dart';

/// Implementation of BatchRepository
@LazySingleton(as: BatchRepository)
class BatchRepositoryImpl implements BatchRepository {
  final BatchLocalDataSource dataSource;
  final Uuid uuid;

  BatchRepositoryImpl(this.dataSource, this.uuid);

  @override
  Stream<Either<Failure, List<Batch>>> getAllBatches() {
    try {
      return dataSource
          .getAllBatches()
          .map((batchModels) {
            final batches = batchModels
                .map((model) => model.toEntity())
                .toList();
            return Right<Failure, List<Batch>>(batches);
          })
          .handleError((error) {
            return Left<Failure, List<Batch>>(
              CacheFailure('Failed to get batches: $error'),
            );
          });
    } catch (e) {
      return Stream.value(Left(CacheFailure('Failed to get batches: $e')));
    }
  }

  @override
  Future<Either<Failure, Batch>> getBatchById(String id) async {
    try {
      final batchModel = await dataSource.getBatchById(id);
      return Right(batchModel.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get batch: $e'));
    }
  }

  @override
  Future<Either<Failure, Batch>> createBatch(String name) async {
    try {
      final id = uuid.v4();
      final batchModel = await dataSource.createBatch(name, id);
      return Right(batchModel.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to create batch: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> addImageToBatch(
    String batchId,
    ImageRecord image,
  ) async {
    try {
      final imageModel = ImageRecordModel.fromEntity(image);
      await dataSource.addImageToBatch(batchId, imageModel);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to add image to batch: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> finalizeBatch(String batchId) async {
    try {
      await dataSource.updateBatchStatus(batchId, StorageKeys.statusPending);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to finalize batch: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteBatch(String batchId) async {
    try {
      await dataSource.deleteBatch(batchId);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to delete batch: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ImageRecord>>> getImagesForBatch(
    String batchId,
  ) async {
    try {
      final imageModels = await dataSource.getImagesForBatch(batchId);
      final images = imageModels.map((model) => model.toEntity()).toList();
      return Right(images);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get images: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateBatchStatus(
    String batchId,
    BatchStatus status,
  ) async {
    try {
      final statusString = _batchStatusToString(status);
      await dataSource.updateBatchStatus(batchId, statusString);
      return const Right(unit);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to update batch status: $e'));
    }
  }

  @override
  Future<Either<Failure, Batch?>> getActiveBatch() async {
    try {
      // Get all batches and find the first one with pending status
      final batchesStream = dataSource.getAllBatches();
      final batches = await batchesStream.first;

      final activeBatch = batches.firstWhere(
        (batch) =>
            batch.status == StorageKeys.statusPending && batch.imageIds.isEmpty,
        orElse: () => batches.first, // This will throw if no batches exist
      );

      return Right(activeBatch.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      // No active batch found
      return const Right(null);
    }
  }

  String _batchStatusToString(BatchStatus status) {
    switch (status) {
      case BatchStatus.pending:
        return StorageKeys.statusPending;
      case BatchStatus.uploading:
        return StorageKeys.statusUploading;
      case BatchStatus.uploaded:
        return StorageKeys.statusUploaded;
      case BatchStatus.failed:
        return StorageKeys.statusFailed;
      case BatchStatus.permanentlyFailed:
        return StorageKeys.statusPermanentlyFailed;
    }
  }
}
