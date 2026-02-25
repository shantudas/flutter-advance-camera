/// Hive box names and storage keys
class StorageKeys {
  StorageKeys._();

  // Hive box names
  static const String batchesBox = 'batches';
  static const String imageRecordsBox = 'image_records';

  // Hive type adapter IDs
  static const int batchModelTypeId = 0;
  static const int imageRecordModelTypeId = 1;

  // Batch status values
  static const String statusPending = 'pending';
  static const String statusUploading = 'uploading';
  static const String statusUploaded = 'uploaded';
  static const String statusFailed = 'failed';
  static const String statusPermanentlyFailed = 'permanentlyFailed';

  // Shared preferences keys
  static const String lastSyncTimestamp = 'last_sync_timestamp';
  static const String activeBatchId = 'active_batch_id';
}
