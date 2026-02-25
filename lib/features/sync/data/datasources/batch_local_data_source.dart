import 'dart:io';
import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../models/batch_model.dart';
import '../models/image_record_model.dart';

/// Abstract interface for batch data source
abstract class BatchLocalDataSource {
  Stream<List<BatchModel>> getAllBatches();
  Future<BatchModel> getBatchById(String id);
  Future<BatchModel> createBatch(String name, String id);
  Future<void> addImageToBatch(String batchId, ImageRecordModel image);
  Future<void> updateBatchStatus(String batchId, String status);
  Future<void> incrementRetryCount(String batchId);
  Future<void> deleteBatch(String batchId);
  Future<List<ImageRecordModel>> getImagesForBatch(String batchId);
}

/// Implementation of BatchLocalDataSource using Hive
@LazySingleton(as: BatchLocalDataSource)
class BatchLocalDataSourceImpl implements BatchLocalDataSource {
  late Box<BatchModel> _batchBox;
  late Box<ImageRecordModel> _imageBox;

  BatchLocalDataSourceImpl() {
    _batchBox = Hive.box<BatchModel>(StorageKeys.batchesBox);
    _imageBox = Hive.box<ImageRecordModel>(StorageKeys.imageRecordsBox);
  }

  @override
  Stream<List<BatchModel>> getAllBatches() {
    try {
      // Create a stream controller that emits current values immediately
      // then listens to changes
      return Stream<List<BatchModel>>.multi((controller) async {
        // CRITICAL: Compact to force reload from disk
        // This ensures changes from WorkManager background isolate are visible
        await _batchBox.compact();

        // Emit current values immediately
        controller.add(_batchBox.values.toList());

        // Listen to changes
        final subscription = _batchBox.watch().listen((_) {
          controller.add(_batchBox.values.toList());
        });

        controller.onCancel = () {
          subscription.cancel();
        };
      });
    } catch (e) {
      throw CacheException('Failed to get batches: $e');
    }
  }

  @override
  Future<BatchModel> getBatchById(String id) async {
    try {
      final batch = _batchBox.get(id);
      if (batch == null) {
        throw CacheException('Batch not found: $id');
      }
      return batch;
    } catch (e) {
      throw CacheException('Failed to get batch: $e');
    }
  }

  @override
  Future<BatchModel> createBatch(String name, String id) async {
    try {
      final batch = BatchModel(
        id: id,
        name: name,
        createdAt: DateTime.now(),
        status: StorageKeys.statusPending,
        retryCount: 0,
        imageIds: [],
      );

      await _batchBox.put(id, batch);
      return batch;
    } catch (e) {
      throw CacheException('Failed to create batch: $e');
    }
  }

  @override
  Future<void> addImageToBatch(String batchId, ImageRecordModel image) async {
    try {
      // Save image record
      await _imageBox.put(image.id, image);

      // Update batch
      final batch = await getBatchById(batchId);
      final updatedImageIds = List<String>.from(batch.imageIds)..add(image.id);
      final updatedBatch = batch.copyWith(imageIds: updatedImageIds);
      await _batchBox.put(batchId, updatedBatch);
    } catch (e) {
      throw CacheException('Failed to add image to batch: $e');
    }
  }

  @override
  Future<void> updateBatchStatus(String batchId, String status) async {
    try {
      final batch = await getBatchById(batchId);
      final updatedBatch = batch.copyWith(status: status);
      await _batchBox.put(batchId, updatedBatch);
    } catch (e) {
      throw CacheException('Failed to update batch status: $e');
    }
  }

  @override
  Future<void> incrementRetryCount(String batchId) async {
    try {
      final batch = await getBatchById(batchId);
      final updatedBatch = batch.copyWith(retryCount: batch.retryCount + 1);
      await _batchBox.put(batchId, updatedBatch);
    } catch (e) {
      throw CacheException('Failed to increment retry count: $e');
    }
  }

  @override
  Future<void> deleteBatch(String batchId) async {
    try {
      final batch = await getBatchById(batchId);

      // Delete all associated images and files
      for (final imageId in batch.imageIds) {
        final image = _imageBox.get(imageId);
        if (image != null) {
          // Delete file
          try {
            final file = File(image.filePath);
            if (await file.exists()) {
              await file.delete();
            }
          } catch (_) {
            // Ignore file deletion errors
          }
          // Delete from box
          await _imageBox.delete(imageId);
        }
      }

      // Delete batch
      await _batchBox.delete(batchId);
    } catch (e) {
      throw CacheException('Failed to delete batch: $e');
    }
  }

  @override
  Future<List<ImageRecordModel>> getImagesForBatch(String batchId) async {
    try {
      final batch = await getBatchById(batchId);
      final images = <ImageRecordModel>[];

      for (final imageId in batch.imageIds) {
        final image = _imageBox.get(imageId);
        if (image != null) {
          images.add(image);
        }
      }

      return images;
    } catch (e) {
      throw CacheException('Failed to get images for batch: $e');
    }
  }
}
