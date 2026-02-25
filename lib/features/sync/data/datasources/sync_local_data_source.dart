import 'package:injectable/injectable.dart';
import '../../../../core/error/exceptions.dart';
import 'batch_local_data_source.dart';

/// Abstract interface for sync data source
abstract class SyncLocalDataSource {
  Future<void> updateBatchStatus(String batchId, String status);
  Future<void> incrementRetryCount(String batchId);
}

/// Implementation of SyncLocalDataSource
@LazySingleton(as: SyncLocalDataSource)
class SyncLocalDataSourceImpl implements SyncLocalDataSource {
  final BatchLocalDataSource batchDataSource;

  SyncLocalDataSourceImpl(this.batchDataSource);

  @override
  Future<void> updateBatchStatus(String batchId, String status) async {
    try {
      await batchDataSource.updateBatchStatus(batchId, status);
    } catch (e) {
      throw CacheException('Failed to update batch status: $e');
    }
  }

  @override
  Future<void> incrementRetryCount(String batchId) async {
    try {
      await batchDataSource.incrementRetryCount(batchId);
    } catch (e) {
      throw CacheException('Failed to increment retry count: $e');
    }
  }
}
