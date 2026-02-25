import 'package:equatable/equatable.dart';

/// Batch status enumeration
enum BatchStatus { pending, uploading, uploaded, failed, permanentlyFailed }

/// Domain entity representing a batch of images
class Batch extends Equatable {
  final String id;
  final String name;
  final DateTime createdAt;
  final BatchStatus status;
  final int retryCount;
  final List<String> imageIds;

  const Batch({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.status,
    required this.retryCount,
    required this.imageIds,
  });

  /// Create a copy of the batch with updated fields
  Batch copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    BatchStatus? status,
    int? retryCount,
    List<String>? imageIds,
  }) {
    return Batch(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      imageIds: imageIds ?? this.imageIds,
    );
  }

  @override
  List<Object> get props => [id, name, createdAt, status, retryCount, imageIds];
}
