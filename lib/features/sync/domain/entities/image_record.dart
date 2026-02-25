import 'package:equatable/equatable.dart';

/// Domain entity representing a single captured image
class ImageRecord extends Equatable {
  final String id;
  final String filePath;
  final DateTime timestamp;
  final String batchId;

  const ImageRecord({
    required this.id,
    required this.filePath,
    required this.timestamp,
    required this.batchId,
  });

  @override
  List<Object> get props => [id, filePath, timestamp, batchId];
}
