import 'package:equatable/equatable.dart';

/// Events for BatchBloc
abstract class BatchEvent extends Equatable {
  const BatchEvent();

  @override
  List<Object?> get props => [];
}

/// Load all batches from Hive
class LoadBatches extends BatchEvent {
  const LoadBatches();
}

/// Delete a batch and its associated images
class DeleteBatchEvent extends BatchEvent {
  final String batchId;

  const DeleteBatchEvent(this.batchId);

  @override
  List<Object?> get props => [batchId];
}

/// Retry uploading a failed batch
class RetryBatchEvent extends BatchEvent {
  final String batchId;

  const RetryBatchEvent(this.batchId);

  @override
  List<Object?> get props => [batchId];
}

/// Finalize an active batch
class FinalizeBatchEvent extends BatchEvent {
  final String batchId;

  const FinalizeBatchEvent(this.batchId);

  @override
  List<Object?> get props => [batchId];
}
