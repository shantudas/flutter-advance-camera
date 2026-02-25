import 'package:equatable/equatable.dart';
import '../../../domain/entities/batch.dart';

/// States for BatchBloc
abstract class BatchState extends Equatable {
  const BatchState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class BatchInitial extends BatchState {
  const BatchInitial();
}

/// Loading state
class BatchLoading extends BatchState {
  const BatchLoading();
}

/// Batches loaded successfully
class BatchListLoaded extends BatchState {
  final List<Batch> batches;
  final int pendingCount;
  final int uploadedCount;
  final int failedCount;

  const BatchListLoaded({
    required this.batches,
    required this.pendingCount,
    required this.uploadedCount,
    required this.failedCount,
  });

  @override
  List<Object?> get props => [
    batches,
    pendingCount,
    uploadedCount,
    failedCount,
  ];
}

/// Operation in progress (delete, retry)
class BatchOperationInProgress extends BatchState {
  final String message;
  final List<Batch> currentBatches;

  const BatchOperationInProgress({
    required this.message,
    required this.currentBatches,
  });

  @override
  List<Object?> get props => [message, currentBatches];
}

/// Operation completed successfully
class BatchOperationSuccess extends BatchState {
  final String message;

  const BatchOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

/// Error state
class BatchError extends BatchState {
  final String message;

  const BatchError(this.message);

  @override
  List<Object?> get props => [message];
}
