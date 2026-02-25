import 'package:hive/hive.dart';
import '../../domain/entities/batch.dart';
import '../../../../core/constants/storage_keys.dart';

part 'batch_model.g.dart';

/// Hive model for Batch
@HiveType(typeId: StorageKeys.batchModelTypeId)
class BatchModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final DateTime createdAt;

  @HiveField(3)
  final String status; // stored as string

  @HiveField(4)
  final int retryCount;

  @HiveField(5)
  final List<String> imageIds;

  BatchModel({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.status,
    required this.retryCount,
    required this.imageIds,
  });

  /// Convert from domain entity
  factory BatchModel.fromEntity(Batch entity) {
    return BatchModel(
      id: entity.id,
      name: entity.name,
      createdAt: entity.createdAt,
      status: _batchStatusToString(entity.status),
      retryCount: entity.retryCount,
      imageIds: entity.imageIds,
    );
  }

  /// Convert to domain entity
  Batch toEntity() {
    return Batch(
      id: id,
      name: name,
      createdAt: createdAt,
      status: _stringToBatchStatus(status),
      retryCount: retryCount,
      imageIds: imageIds,
    );
  }

  /// Convert BatchStatus enum to string
  static String _batchStatusToString(BatchStatus status) {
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

  /// Convert string to BatchStatus enum
  static BatchStatus _stringToBatchStatus(String status) {
    switch (status) {
      case StorageKeys.statusPending:
        return BatchStatus.pending;
      case StorageKeys.statusUploading:
        return BatchStatus.uploading;
      case StorageKeys.statusUploaded:
        return BatchStatus.uploaded;
      case StorageKeys.statusFailed:
        return BatchStatus.failed;
      case StorageKeys.statusPermanentlyFailed:
        return BatchStatus.permanentlyFailed;
      default:
        return BatchStatus.pending;
    }
  }

  /// Create a copy with updated fields
  BatchModel copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    String? status,
    int? retryCount,
    List<String>? imageIds,
  }) {
    return BatchModel(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      imageIds: imageIds ?? this.imageIds,
    );
  }
}
