import 'package:hive/hive.dart';
import '../../domain/entities/image_record.dart';
import '../../../../core/constants/storage_keys.dart';

part 'image_record_model.g.dart';

/// Hive model for ImageRecord
@HiveType(typeId: StorageKeys.imageRecordModelTypeId)
class ImageRecordModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String filePath;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final String batchId;

  ImageRecordModel({
    required this.id,
    required this.filePath,
    required this.timestamp,
    required this.batchId,
  });

  /// Convert from domain entity
  factory ImageRecordModel.fromEntity(ImageRecord entity) {
    return ImageRecordModel(
      id: entity.id,
      filePath: entity.filePath,
      timestamp: entity.timestamp,
      batchId: entity.batchId,
    );
  }

  /// Convert to domain entity
  ImageRecord toEntity() {
    return ImageRecord(
      id: id,
      filePath: filePath,
      timestamp: timestamp,
      batchId: batchId,
    );
  }
}
