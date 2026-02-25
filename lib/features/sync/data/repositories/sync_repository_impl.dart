import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/batch.dart';
import '../../domain/repositories/sync_repository.dart';
import '../datasources/batch_local_data_source.dart';
import '../datasources/upload_data_source.dart';

/// Implementation of SyncRepository
@LazySingleton(as: SyncRepository)
class SyncRepositoryImpl implements SyncRepository {
  final BatchLocalDataSource batchDataSource;
  final UploadDataSource uploadDataSource;
  final NetworkInfo networkInfo;

  SyncRepositoryImpl(
    this.batchDataSource,
    this.uploadDataSource,
    this.networkInfo,
  );

  @override
  Future<Either<Failure, Unit>> triggerSync() async {
    try {
      // Check network availability
      final isConnected = await networkInfo.isConnected;
      if (!isConnected) {
        return const Left(NetworkFailure('No network connection'));
      }

      // Get pending batches
      final batchesResult = await getPendingBatches();

      return batchesResult.fold((failure) => Left(failure), (batches) async {
        // Process each batch sequentially
        for (final batch in batches) {
          await _uploadBatchWithRetry(batch);
        }
        return const Right(unit);
      });
    } catch (e) {
      return Left(SyncFailure('Sync failed: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> retryBatch(String batchId) async {
    try {
      // Check network availability
      final isConnected = await networkInfo.isConnected;
      if (!isConnected) {
        return const Left(NetworkFailure('No network connection'));
      }

      // Get batch
      final batchModel = await batchDataSource.getBatchById(batchId);
      final batch = batchModel.toEntity();

      // Upload batch
      return await _uploadBatchWithRetry(batch);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(SyncFailure('Retry failed: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Batch>>> getPendingBatches() async {
    try {
      final batchesStream = batchDataSource.getAllBatches();
      final batches = await batchesStream.first;

      // Filter for pending/failed batches
      final pending = batches
          .where(
            (batch) =>
                batch.status == StorageKeys.statusPending ||
                batch.status == StorageKeys.statusFailed,
          )
          .map((model) => model.toEntity())
          .toList();

      return Right(pending);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(SyncFailure('Failed to get pending batches: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> uploadBatch(Batch batch) async {
    try {
      // Update status to uploading
      await batchDataSource.updateBatchStatus(
        batch.id,
        StorageKeys.statusUploading,
      );

      // Upload using stubbed API
      final result = await uploadDataSource.uploadBatch(batch);

      return result.fold(
        (failure) async {
          // Mark as failed and increment retry count
          await batchDataSource.updateBatchStatus(
            batch.id,
            StorageKeys.statusFailed,
          );
          await batchDataSource.incrementRetryCount(batch.id);

          // Check if max retries exceeded
          if (batch.retryCount + 1 >= AppConstants.maxRetryCount) {
            await batchDataSource.updateBatchStatus(
              batch.id,
              StorageKeys.statusPermanentlyFailed,
            );
          }

          return Left(failure);
        },
        (_) async {
          // Mark as uploaded
          await batchDataSource.updateBatchStatus(
            batch.id,
            StorageKeys.statusUploaded,
          );
          return const Right(unit);
        },
      );
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(SyncFailure('Upload failed: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> checkNetworkAvailability() async {
    try {
      final isConnected = await networkInfo.isConnected;
      return Right(isConnected);
    } catch (e) {
      return Left(NetworkFailure('Failed to check network: $e'));
    }
  }

  @override
  Stream<bool> get connectivityStream => networkInfo.onConnectivityChanged;

  /// Upload batch with exponential backoff retry strategy
  ///
  /// Implements exponential backoff: 2s, 4s, 8s, 16s, 32s (for maxRetryCount = 5)
  /// If all retries fail, batch is marked as permanentlyFailed
  Future<Either<Failure, Unit>> _uploadBatchWithRetry(Batch batch) async {
    // Check if batch is already permanently failed
    if (batch.status == BatchStatus.permanentlyFailed) {
      return const Left(SyncFailure('Batch is permanently failed'));
    }

    // Check if batch has exceeded retry count
    if (batch.retryCount >= AppConstants.maxRetryCount) {
      await batchDataSource.updateBatchStatus(
        batch.id,
        StorageKeys.statusPermanentlyFailed,
      );
      return const Left(
        SyncFailure('Max retry count exceeded, batch permanently failed'),
      );
    }

    int sessionAttempt = 0;
    Duration delay = AppConstants.initialBackoffDuration;

    // Calculate remaining attempts based on current retry count
    final maxSessionAttempts = AppConstants.maxRetryCount - batch.retryCount;

    while (sessionAttempt < maxSessionAttempts) {
      final result = await uploadBatch(batch);

      if (result.isRight()) {
        // Success - return immediately
        return result;
      }

      sessionAttempt++;

      // Check if we've exceeded max retries (batch retry count was incremented in uploadBatch)
      final currentBatch = await batchDataSource.getBatchById(batch.id);
      if (currentBatch.retryCount >= AppConstants.maxRetryCount) {
        await batchDataSource.updateBatchStatus(
          batch.id,
          StorageKeys.statusPermanentlyFailed,
        );
        return const Left(
          SyncFailure('Max retry count exceeded, batch permanently failed'),
        );
      }

      if (sessionAttempt < maxSessionAttempts) {
        // Wait with exponential backoff before next attempt
        await Future.delayed(delay);
        delay *= AppConstants.backoffMultiplier;
      }
    }

    return const Left(SyncFailure('All retry attempts failed in this session'));
  }
}
